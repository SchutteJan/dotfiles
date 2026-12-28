{ config, ... }:

{
  programs.fish = {
    enable = true;

    shellAliases = {
      ls = "lsd";
      ll = "lsd -la";
      gs = "git status";
      gap = "git add -p";
      unstage = "git restore --staged";
      dc = "docker compose";
      gittree = "tree --gitignore";
      gca = "git commit --amend";
      scrpts = "cat package.json | jq '.scripts'";
      brwsr = "~/pro/adw-browser/target/release/adw-browser";
    };

    functions = {
      fish_greeting = ""; # no welcome message

      gpnb = "git push --set-upstream origin $(git branch --show-current)";

      take = "mkdir $argv && cd $argv";

      csview = {
        description = "View csv files";
        body = "cat $argv | sed -e 's/,,/, ,/g' | column -s, -t | less -#5 -N -S";
      };

      p = {
        description = "Run package manager commands (auto-detected)";
        body = ''
          set -l pm (detect-node-package-manager)
          if test $status -eq 0
              command $pm $argv
          else
              echo "Failed to detect package manager" >&2
              return 1
          end
        '';
      };

      # Secrets are managed through gnome-keyring. To add one:
      #   secret-tool store --label=NAME service fish-env name NAME
      load_api_keys = {
        description = "Export API keys from gnome-keyring";
        body = ''
          for name in OPENAI_API_KEY ANTHROPIC_API_KEY GOOGLE_API_KEY CEREBRAS_API_KEY
              if set -l value (secret-tool lookup service fish-env name $name)
                  set -gx $name $value
              else
                  echo "load_api_keys: $name not found in keyring" >&2
              end
          end
        '';
      };
    };
  };

  # Ctrl+R (history), Ctrl+T (files) and Alt+C (change directory)
  programs.fzf.enable = true;

  # Per-project dev environments: put `use flake` in a project's .envrc to load
  # its devShell (compilers, libraries) on cd.
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.bat = {
    enable = true;
    config = {
      pager = "cat";
      style = "changes,grid,header-filename,snip";
    };
  };

  home.sessionVariables = {
    PNPM_HOME = "${config.xdg.dataHome}/pnpm";
    VIRTUAL_ENV_DISABLE_PROMPT = "true"; # starship shows the virtual env
  };

  home.sessionPath = [
    "${config.xdg.dataHome}/pnpm/bin"
    "$HOME/.local/bin"
    "$HOME/.cargo/bin"
    "$HOME/go/bin"
  ];
}
