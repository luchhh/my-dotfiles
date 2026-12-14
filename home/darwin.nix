# Not used by any host yet. For the next Mac: add a nix-darwin host in flake.nix,
# import this module through home-manager, and give nix-darwin's
# `homebrew.casks` the list in ./darwin-casks.nix.
{ config, ... }:

{
  launchd.agents.send-news-summary = {
    enable = true;
    config = {
      ProgramArguments = [
        "/bin/bash"
        "${config.home.homeDirectory}/.local/bin/send_news_summary.sh"
      ];
      StartCalendarInterval = [
        {
          Weekday = 6;
          Hour = 9;
          Minute = 0;
        }
        {
          Weekday = 0;
          Hour = 9;
          Minute = 0;
        }
      ];
      StandardOutPath = "/tmp/send_news_summary.log";
      StandardErrorPath = "/tmp/send_news_summary.error.log";
    };
  };
}
