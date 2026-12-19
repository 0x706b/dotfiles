{ pkgs, ... }:
let
  localTheme =
    name: version: src:
    pkgs.runCommand "vscode-extension-peter-${name}-${version}"
      {
        inherit version;
        passthru = {
          vscodeExtPublisher = "peter";
          vscodeExtName = name;
          vscodeExtUniqueId = "peter.${name}";
        };
      }
      ''
        mkdir -p "$out/share/vscode/extensions/peter.${name}"
        cp -r ${src}/. "$out/share/vscode/extensions/peter.${name}/"
      '';
in
{
  programs.vscode = {
    enable = true;
    package = pkgs.vscode.fhs;
    mutableExtensionsDir = true;
    profiles.default = {
      userSettings = builtins.fromJSON (builtins.readFile ./settings.json);
      extensions =
        (with pkgs.nix-vscode-extensions.vscode-marketplace; [
          bbenoist.nix
          emmetthintz.kanagawa-vague
          enkia.tokyo-night
          sveggiani.vscode-field-lights
          alex-pex.theme-darkula
          izcream.darkula
          aleksandrzorin.webstorm-darcula-dark-theme
          michaelzhou.fleet-theme
          qufiwefefwoyn.kanagawa
          ms-azuretools.vscode-docker
          catppuccin.catppuccin-vsc-icons
          vscodevim.vim
          ms-vsliveshare.vsliveshare
          esbenp.prettier-vscode
          file-icons.file-icons
          tamasfe.even-better-toml
          catppuccin.catppuccin-vsc
          mvllow.rose-pine
          metaphore.kanagawa-vscode-color-theme
          geforcelegend.vscode-glsl
          ms-azuretools.vscode-containers
          viktorparaj.vague-theme
          ms-vscode-remote.remote-wsl
          pkief.material-icon-theme
          github.codespaces
          monokai.theme-monokai-pro-vscode
          openai.codex-audio
          ms-vscode-remote.remote-containers
          openai.chatgpt
        ])
        ++ [
          (localTheme "cendre-theme" "0.1.3" ./extensions/cendre)
          (localTheme "mellifluous-theme" "0.1.0" ./extensions/mellifluous)
          (localTheme "carbon-theme" "0.1.0" ./extensions/carbon)
        ];
    };
  };
}
