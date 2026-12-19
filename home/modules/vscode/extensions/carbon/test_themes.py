import json
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).parent
HEX = re.compile(r"#[0-9a-f]{6}(?:[0-9a-f]{2})?", re.IGNORECASE)
BACKGROUNDS = {
    "Carbon White": "#ffffff",
    "Carbon Gray 10": "#f4f4f4",
    "Carbon Gray 90": "#262626",
    "Carbon Gray 100": "#161616",
}


def unique_keys(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError(f"Duplicate JSON key: {key}")
        result[key] = value
    return result


def load(path):
    return json.loads(path.read_text(), object_pairs_hook=unique_keys)


def contrast(foreground, background):
    def luminance(value):
        channels = [int(value[i : i + 2], 16) / 255 for i in (1, 3, 5)]
        linear = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in channels]
        return sum(c * weight for c, weight in zip(linear, (0.2126, 0.7152, 0.0722)))

    light, dark = sorted((luminance(foreground), luminance(background)), reverse=True)
    return (light + 0.05) / (dark + 0.05)


class ThemeTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.manifest = load(ROOT / "package.json")
        cls.entries = cls.manifest["contributes"]["themes"]
        cls.themes = [(entry, load(ROOT / entry["path"])) for entry in cls.entries]

    def test_manifest_and_palettes(self):
        self.assertEqual({e["label"] for e in self.entries}, set(BACKGROUNDS))
        self.assertEqual(len(self.entries), 4)
        color_keys = set(self.themes[0][1]["colors"])
        for entry, theme in self.themes:
            with self.subTest(theme=entry["label"]):
                self.assertEqual(theme["name"], entry["label"])
                self.assertEqual(entry["uiTheme"], "vs-dark" if theme["type"] == "dark" else "vs")
                self.assertEqual(theme["colors"]["editor.background"], BACKGROUNDS[entry["label"]])
                self.assertEqual(set(theme["colors"]), color_keys)
                self.assertTrue(theme["semanticHighlighting"])
                ansi = [v for k, v in theme["colors"].items() if k.startswith("terminal.ansi")]
                self.assertEqual(len(ansi), 16)
                self.assertEqual(len(set(ansi)), 16)

    def test_color_values(self):
        for entry, theme in self.themes:
            values = list(theme["colors"].values())
            values.extend(rule["settings"]["foreground"] for rule in theme["tokenColors"])
            values.extend(v if isinstance(v, str) else v["foreground"]
                          for v in theme["semanticTokenColors"].values()
                          if isinstance(v, str) or "foreground" in v)
            for value in values:
                with self.subTest(theme=entry["label"], color=value):
                    self.assertIsNotNone(HEX.fullmatch(value))

    def test_text_contrast(self):
        for entry, theme in self.themes:
            colors = theme["colors"]
            pairs = [(rule["name"], rule["settings"]["foreground"], colors["editor.background"])
                     for rule in theme["tokenColors"]]
            pairs.extend((token, value, colors["editor.background"])
                         for token, value in theme["semanticTokenColors"].items()
                         if isinstance(value, str))
            for prefix in ["editor.", "sideBar.", "input.", "button.", "button.secondary",
                           "list.activeSelection", "statusBar.", "statusBar.debugging", "terminal."]:
                suffix = "foreground" if prefix.endswith(".") else "Foreground"
                background_suffix = "background" if prefix.endswith(".") else "Background"
                pairs.append((prefix, colors[prefix + suffix], colors[prefix + background_suffix]))
            for name, foreground, background in pairs:
                with self.subTest(theme=entry["label"], text=name):
                    self.assertEqual(len(foreground), 7)
                    self.assertEqual(len(background), 7)
                    self.assertGreaterEqual(contrast(foreground, background), 4.5)

    def test_diagnostic_contrast(self):
        for entry, theme in self.themes:
            colors = theme["colors"]
            for severity in ["error", "warning", "info"]:
                title = severity.title()
                pairs = [
                    (f"editor{title}.foreground", "editor.background"),
                    (f"editorOverviewRuler.{severity}Foreground", "editor.background"),
                    (f"notifications{title}Icon.foreground", "notifications.background"),
                    (f"problems{title}Icon.foreground", "panel.background"),
                    (f"inputValidation.{severity}Border", f"inputValidation.{severity}Background"),
                ]
                for foreground, background in pairs:
                    with self.subTest(theme=entry["label"], indicator=foreground):
                        self.assertGreaterEqual(contrast(colors[foreground], colors[background]), 3)


if __name__ == "__main__":
    unittest.main()
