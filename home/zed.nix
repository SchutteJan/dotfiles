# Zed can still change its own settings: these are merged into settings.json and
# keymap.json on every activation, and win over what is there.
{
  programs.zed-editor = {
    enable = true;

    userSettings = {
      # Editor
      base_keymap = "VSCode";
      autosave = "on_focus_change";
      cli_default_open_behavior = "new_window";
      gutter = {
        folds = true;
        runnables = false;
        breakpoints = false;
      };
      telemetry.metrics = false;

      # Appearance
      theme = {
        mode = "system";
        light = "GitHub Light";
        dark = "One Dark";
      };
      ui_font_family = "Berkeley Mono";
      ui_font_size = 16;
      ui_font_features.calt = 0;
      buffer_font_family = "Berkeley Mono";
      buffer_font_size = 16;
      buffer_font_weight = 400;
      terminal.font_family = "Noto Sans Mono";
      "experimental.theme_overrides" = {
        "terminal.foreground" = "#fff";
        "terminal.background" = "#1e1e1e";
      };

      # Panels
      project_panel.dock = "left";
      outline_panel.dock = "left";
      collaboration_panel.dock = "left";
      git_panel = {
        dock = "left";
        tree_view = false;
      };

      # AI
      show_edit_predictions = true;
      edit_predictions.allow_data_collection = "no";
      languages = {
        "MDX".show_edit_predictions = false;
        "Markdown".show_edit_predictions = false;
        "Plain Text".show_edit_predictions = false;
      };
      agent_servers.claude-acp.type = "registry";
      agent = {
        dock = "right";
        default_profile = "ask";
        default_model = {
          provider = "openai";
          model = "gpt-5.6-luna";
          effort = "medium";
          enable_thinking = true;
        };
        inline_assistant_model = {
          provider = "anthropic";
          model = "claude-sonnet-5";
        };
      };
    };

    userKeymaps = [
      {
        context = "Workspace";
        bindings = {
          # TODO: find better keys for these?
          "ctrl-k ctrl-left" = "workspace::ActivatePaneLeft";
          "ctrl-k ctrl-right" = "workspace::ActivatePaneRight";
          "ctrl-k ctrl-up" = "workspace::ActivatePaneUp";
          "ctrl-k ctrl-down" = "workspace::ActivatePaneDown";
        };
      }
      {
        context = "Editor";
        bindings = {
          "ctrl-{" = "pane::GoBack";
          "ctrl-}" = "pane::GoForward";
          # Same as default, but hard to find :S
          "ctrl-i" = "editor::ShowSignatureHelp";
        };
      }
    ];
  };
}
