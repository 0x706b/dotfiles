final: prev:
let
  version = "0.54.1";
  releases = {
    x86_64-linux = {
      platform = "linux-amd64";
      hash = "sha256-mOvzfvrI3vYyQ5rlSpCoy3a9YC7EcOg5d5SHgohXrq4=";
    };
    aarch64-linux = {
      platform = "linux-arm64";
      hash = "sha256-m35HiKjvgwSiv1x4GtsKpbZULG+dYxilO9R24eCZi/I=";
    };
  };
  system = final.stdenv.hostPlatform.system;
  release = releases.${system} or (throw "Unsupported docker-sbx platform: ${system}");
  releaseUrl = "https://github.com/docker/sbx-releases/releases";
in
{
  # Keep nixpkgs' packaging, but use the newer Docker Sandboxes release.
  docker-sbx = prev.docker-sbx.overrideAttrs (previousAttrs: {
    inherit version;
    src = final.fetchurl {
      url = "${releaseUrl}/download/v${version}/DockerSandboxes-${release.platform}.tar.gz";
      inherit (release) hash;
    };
    meta = previousAttrs.meta // {
      changelog = "${releaseUrl}/tag/v${version}";
      platforms = builtins.attrNames releases;
    };
  });
}
