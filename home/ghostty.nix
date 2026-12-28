{
  programs.ghostty = {
    enable = true;
    settings = {
      font-family = "Berkeley Mono";
      copy-on-select = true;
      background-opacity = 0.9;
      background-blur = true;
      window-padding-x = 8;
      window-padding-y = 8;
      window-decoration = "auto";
      gtk-titlebar = false;
      keybind = [ "shift+enter=text:\\n" ];
    };
  };
}
