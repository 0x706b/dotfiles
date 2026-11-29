{ user, ... }:
{
  home-manager.users.${user} =
    { pkgs, ... }:
    {
      imports = [
        ../modules/kitty
        ../modules/warp
        ../modules/wezterm
      ];

      home.stateVersion = "22.05";

      home.packages = with pkgs; [
        llvmPackages.libcxxStdenv
        git-lfs
        _1password-cli
      ];

      programs.zsh = {
        shellAliases = {
          "rebuild." = "pushd ~/dotfiles; sudo darwin-rebuild switch --flake .; popd";
        };
        initContent = ''
          export PATH="$PATH:$HOME/.krew/bin:/opt/homebrew/bin:$HOME/go/bin"

          printf '\eP$f{"hook": "SourcedRcFileForWarp", "value": { "shell": "zsh" }}\x9c'

          export NVM_DIR="$HOME/.nvm"
          [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
          [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

          typeset -g ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=15"
        '';
      };
    };
}
