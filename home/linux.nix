{
  config,
  lib,
  pkgs,
  ...
}:

{
  # Sets XDG_DATA_DIRS and friends on a distro that is not NixOS. Nix-built GUI
  # apps also need `sudo non-nixos-gpu-setup` once; the first switch prints the path.
  targets.genericLinux.enable = true;

  home.packages = with pkgs; [
    # Raycast replacement: enable the Applications, Calculator (Qalculate) and
    # Clipboard plugins and set the hotkey to Meta+Space in its settings
    albert
    # macOS gets Ghostty as a cask
    ghostty
    # tmux copy-command
    xclip
  ];

  xdg.configFile."autostart/albert.desktop".source = "${pkgs.albert}/share/applications/albert.desktop";

  # Free Super+Space (Cmd+Space on a Mac keyboard) for Albert; the keyboard key
  # still switches the input source
  dconf.settings = {
    "org/cinnamon/desktop/keybindings/wm" = {
      switch-input-source = [ "XF86Keyboard" ];
      switch-input-source-backward = [ "<Shift>XF86Keyboard" ];
      # Cmd+Tab and Cmd+` as on macOS, next to the Alt defaults
      switch-windows = [ "<Alt>Tab" "<Super>Tab" ];
      switch-windows-backward = [ "<Shift><Alt>Tab" "<Shift><Super>Tab" ];
      switch-group = [ "<Alt>Above_Tab" "<Super>Above_Tab" ];
      switch-group-backward = [ "<Shift><Alt>Above_Tab" "<Shift><Super>Above_Tab" ];
    };
    "org/gnome/desktop/wm/keybindings" = {
      switch-input-source = [ "XF86Keyboard" ];
      switch-input-source-backward = [ "<Shift>XF86Keyboard" ];
    };
    "desktop/ibus/general/hotkey".triggers =
      lib.hm.gvariant.mkEmptyArray lib.hm.gvariant.type.string;
  };

  # The Cinnamon menu opens on a bare Super press, and on X11 it grabs the keyboard
  # while Super is down, which swallows the first Space of Super+Space. Clear its
  # shortcut; the menu still opens from the panel. Cinnamon writes this file, so
  # edit the value in place instead of linking it. Cinnamon creates it on the first
  # login, so on a fresh install run the switch again after logging in.
  home.activation.cinnamonMenuHotkey = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    menu="$HOME/.config/cinnamon/spices/menu@cinnamon.org/0.json"
    if [ -f "$menu" ] && [ "$(${pkgs.jq}/bin/jq -r '."overlay-key".value' "$menu")" != "::" ]; then
      updated=$(${pkgs.jq}/bin/jq --indent 4 '."overlay-key".value = "::"' "$menu")
      if [ -z "''${DRY_RUN:-}" ]; then
        printf '%s\n' "$updated" > "$menu"
        /usr/bin/dbus-send --session --dest=org.Cinnamon /org/Cinnamon \
          org.Cinnamon.ReloadXlet string:'menu@cinnamon.org' string:'APPLET' || true
      fi
    fi
  '';

  # Apps that run fine sandboxed come from Flathub; dev tools that need the Nix
  # environment (VS Code, Ghostty) come from Nix
  services.flatpak = {
    enable = true;
    packages = [
      "com.bitwarden.desktop"
      "com.brave.Browser"
      "com.google.Chrome"
      # WhatsApp Web wrapper; WhatsApp has no Linux app
      "com.rtosta.zapzap"
      "com.slack.Slack"
      "md.obsidian.Obsidian"
      "org.telegram.desktop"
      "us.zoom.Zoom"
    ];
    # This MacBook drives the screen with the GT 750M on nouveau, which stays at
    # its boot clocks. Brave renders on the Intel Iris Pro instead and feels faster
    overrides.settings."com.brave.Browser".Environment.DRI_PRIME = "1";
    update.auto = {
      enable = true;
      onCalendar = "weekly";
    };
  };

  systemd.user.services.send-news-summary = {
    Unit.Description = "Send the news summary to Telegram";
    Service = {
      Type = "oneshot";
      ExecStart = "${pkgs.bash}/bin/bash ${config.home.homeDirectory}/.local/bin/send_news_summary.sh";
    };
  };

  systemd.user.timers.send-news-summary = {
    Unit.Description = "Send the news summary to Telegram on weekend mornings";
    Timer = {
      OnCalendar = "Sat,Sun 09:00";
      Persistent = true;
    };
    Install.WantedBy = [ "timers.target" ];
  };
}
