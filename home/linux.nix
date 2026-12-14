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
    };
    "org/gnome/desktop/wm/keybindings" = {
      switch-input-source = [ "XF86Keyboard" ];
      switch-input-source-backward = [ "<Shift>XF86Keyboard" ];
    };
    "org/freedesktop/ibus/general/hotkey".triggers =
      lib.hm.gvariant.mkEmptyArray lib.hm.gvariant.type.string;
  };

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
