{
  programs.git = {
    enable = true;
    lfs.enable = true;

    settings.user = {
      name = "Jan Schutte";
      email = "4732389+SchutteJan@users.noreply.github.com";
    };

    settings.init.defaultBranch = "main";
    # `git push` on a new branch sets its upstream, no --set-upstream needed.
    settings.push.autoSetupRemote = true;

    # Rules for git-secrets. They apply in repos where the hooks are installed
    # (`git secrets --install`), and to manual scans (`git secrets --scan-history`).
    settings.secrets = {
      # Reads keys from ~/.aws/credentials, if it exists.
      providers = "git secrets --aws-provider";

      patterns = [
        # AWS (the same rules as `git secrets --register-aws`)
        "(A3T[A-Z0-9]|AKIA|AGPA|AIDA|AROA|AIPA|ANPA|ANVA|ASIA)[A-Z0-9]{16}"
        ''("|')?(AWS|aws|Aws)?_?(SECRET|secret|Secret)?_?(ACCESS|access|Access)?_?(KEY|key|Key)("|')?\s*(:|=>|=)\s*("|')?[A-Za-z0-9/\+=]{40}("|')?''
        ''("|')?(AWS|aws|Aws)?_?(ACCOUNT|account|Account)_?(ID|id|Id)?("|')?\s*(:|=>|=)\s*("|')?[0-9]{4}-?[0-9]{4}-?[0-9]{4}("|')?''

        # API keys and tokens
        "sk-ant-[A-Za-z0-9_-]{20,}" # Anthropic
        "sk-(proj-)?[A-Za-z0-9_-]{32,}" # OpenAI
        "AIza[0-9A-Za-z_-]{35}" # Google
        "(ghp|gho|ghu|ghs|ghr)_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{60,}" # GitHub
        "xox[baprs]-[A-Za-z0-9-]{10,}" # Slack

        # Private keys (SSH, TLS, ...). Use \s, not spaces: --scan-history
        # splits patterns on whitespace.
        ''-----BEGIN(\s[A-Z]+)?\sPRIVATE\sKEY-----''
      ];

      # AWS's example keys from their documentation.
      allowed = [
        "AKIAIOSFODNN7EXAMPLE"
        "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY"
      ];
    };
  };

  # Used as the pager for git diff, log and show.
  programs.delta = {
    enable = true;
    enableGitIntegration = true;
  };
}
