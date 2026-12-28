{
  programs.git = {
    enable = true;
    lfs.enable = true;

    settings.user = {
      name = "Jan Schutte";
      email = "4732389+SchutteJan@users.noreply.github.com";
    };
  };

  # Used as the pager for git diff, log and show.
  programs.delta = {
    enable = true;
    enableGitIntegration = true;
  };
}
