{ config, pkgs, ... }:

{
  # Sets XDG_DATA_DIRS and friends on a distro that is not NixOS
  targets.genericLinux.enable = true;

  home.packages = with pkgs; [
    # macOS gets Ghostty as a cask
    ghostty
    # tmux copy-command
    xclip
  ];

  # GUI apps come from Flathub: Nix-built GUI apps need nixGL outside NixOS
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
