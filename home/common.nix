{
  config,
  lib,
  pkgs,
  ...
}:

let
  # The repo must be checked out here on every machine. Out-of-store links point
  # at the checkout instead of the read-only store, for tools that write into
  # their own config directory (lazy.nvim writes lazy-lock.json).
  dotfiles = "${config.home.homeDirectory}/Dev/my-dotfiles";
  link = path: config.lib.file.mkOutOfStoreSymlink "${dotfiles}/${path}";

  claudeSettings = pkgs.writeText "claude-settings.json" (
    builtins.toJSON {
      permissions = {
        allow = map (tool: "mcp__onshape__${tool}") [
          "list_documents"
          "search_documents"
          "get_document"
          "get_document_summary"
          "find_part_studios"
          "get_elements"
          "get_parts"
          "get_features"
          "get_variables"
          "get_assembly"
          "get_assembly_features"
          "get_assembly_positions"
          "get_body_details"
          "get_face_coordinate_system"
          "get_bounding_box"
          "check_assembly_interference"
          "eval_featurescript"
          "export_part_studio"
          "export_assembly"
          "capture_part_studio_screenshot"
          "capture_assembly_screenshot"
        ];
        ask = map (tool: "mcp__onshape__${tool}") [
          "create_part_studio"
          "create_assembly"
          "add_assembly_instance"
          "create_sketch_rectangle"
          "create_sketch_circle"
          "create_sketch_line"
          "create_sketch_arc"
          "create_extrude"
          "create_revolve"
          "create_thicken"
          "create_fillet"
          "create_chamfer"
          "create_linear_pattern"
          "create_circular_pattern"
          "create_boolean"
          "create_mate_connector"
          "create_fastened_mate"
          "create_slider_mate"
          "create_revolute_mate"
          "create_cylindrical_mate"
          "transform_instance"
          "set_instance_position"
          "align_instance_to_face"
          "set_variable"
          "create_variable_studio"
        ];
        deny = [
          "mcp__onshape__create_document"
          "mcp__onshape__delete_feature"
        ];
      };
      enabledPlugins = {
        "swift-lsp@claude-plugins-official" = true;
        "rust-analyzer-lsp@claude-plugins-official" = true;
        "slack@claude-plugins-official" = true;
      };
      effortLevel = "medium";
      voice = {
        enabled = true;
        mode = "tap";
      };
      skipDangerousModePermissionPrompt = true;
      voiceEnabled = true;
    }
  );
in
{
  home.stateVersion = "25.11";

  programs.home-manager.enable = true;

  home.packages = with pkgs; [
    android-tools
    asdf-vm
    awscli2
    cmake
    direnv
    f3
    gh
    gifsicle
    git
    git-lfs
    httpyac
    neovim
    ninja
    nix-direnv
    poppler-utils
    probe-rs-tools
    # Each project picks its toolchain with rust-toolchain.toml
    rustup
    smartmontools
    ssm-session-manager-plugin
    terraform
    tmux
    tree-sitter
    uv
    wget
  ];

  programs.zsh = {
    enable = true;
    # The XDG default would put .zshrc in ~/.config/zsh, next to the files from config/zsh
    dotDir = config.home.homeDirectory;
    # init.zsh runs compinit itself
    enableCompletion = false;
    initContent = "source ~/.config/zsh/init.zsh";
  };

  # settings.json stays unmanaged: VS Code writes to it itself
  programs.vscode.enable = true;

  xdg.configFile = {
    "nvim".source = link "config/nvim";
    "zsh".source = ../config/zsh;
    "ghostty/config".source = ../config/ghostty/config;
    "direnv/direnv.toml".source = ../config/direnv/direnv.toml;
    # Caches `use flake` shells and keeps them from being garbage collected
    "direnv/lib/nix-direnv.sh".source = "${pkgs.nix-direnv}/share/nix-direnv/direnvrc";
    "git/config".source = ../config/git/config;
    "git/ignore".source = ../config/git/ignore;
  };

  home.file = {
    ".gitconfig".source = ../config/gitconfig;
    ".inputrc".source = ../config/inputrc;
    ".tmux.conf".text = builtins.readFile ../config/tmux.conf + ''
      run-shell ${pkgs.tmuxPlugins.resurrect.rtp}
      run-shell ${pkgs.tmuxPlugins.continuum.rtp}
    '';
    ".claude/CLAUDE.md".source = ../config/claude/CLAUDE.md;
    ".claude/commands".source = ../config/claude/commands;
    ".local/bin/send_news_summary.sh".source = ../config/bin/send_news_summary.sh;
    ".local/bin/install-onshape-mcp".source = ../config/bin/install-onshape-mcp.sh;
  };

  # Claude Code writes its own `autoMode` block into settings.json, so the file
  # cannot be a read-only link. Rewrite it on every switch and keep only that block.
  home.activation.claudeSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    settings="$HOME/.claude/settings.json"
    current='{}'
    if [ -f "$settings" ] && ${pkgs.jq}/bin/jq empty "$settings" 2>/dev/null; then
      current=$(cat "$settings")
    fi
    merged=$(printf '%s' "$current" | ${pkgs.jq}/bin/jq --slurpfile desired ${claudeSettings} \
      '$desired[0] + (if .autoMode then {autoMode: .autoMode} else {} end)')
    run mkdir -p "$HOME/.claude"
    if [ -z "''${DRY_RUN:-}" ]; then
      printf '%s\n' "$merged" > "$settings"
    fi
  '';

  # Add new tokens here to be reminded on the next switch.
  home.activation.checkSecrets = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    for token in TELEGRAM_BOT_TOKEN; do
      if ! grep -q "export $token" "$HOME/.config/secrets.sh" 2>/dev/null; then
        echo "Missing secret in ~/.config/secrets.sh: export $token=\"your_value_here\""
      fi
    done
  '';
}
