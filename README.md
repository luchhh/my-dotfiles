# My Dotfiles

Personal dotfiles managed with [Nix](https://nixos.org/) and [home-manager](https://github.com/nix-community/home-manager).
One flake describes the packages and config files of every machine; today that is `gg`, a laptop running Linux Mint.

## Layout

| Path | Content |
|---|---|
| `flake.nix` | Inputs and one `homeConfigurations` entry per machine |
| `home/common.nix` | Everything shared: CLI packages, zsh, git, tmux, nvim, Claude Code |
| `home/linux.nix` | Linux only: Flatpak GUI apps, systemd timer, `xclip` |
| `home/darwin.nix` | macOS only, not used yet: launchd agent |
| `home/darwin-casks.nix` | Homebrew casks for a future Mac |
| `hosts/<name>.nix` | User name and home directory of one machine |
| `config/` | The config files themselves, in their usual format |

## Bootstrap (new Linux machine)

1. Install Nix:
   ```sh
   curl -fsSL https://install.determinate.systems/nix | sh -s -- install
   ```
2. Clone the repo to `~/Dev/my-dotfiles`.
   The nvim config links straight to this checkout, so the path matters.
   ```sh
   nix shell nixpkgs#git -c git clone https://github.com/luchhh/my-dotfiles.git ~/Dev/my-dotfiles
   ```
3. Apply it.
   `-b hm-backup` renames files that are in the way instead of failing.
   ```sh
   nix run home-manager/master -- switch --flake ~/Dev/my-dotfiles#luchhh@gg -b hm-backup
   ```
4. Make zsh the login shell (needs `sudo`, once per machine):
   ```sh
   sudo apt install zsh
   chsh -s /usr/bin/zsh
   ```
5. Add secrets to `~/.config/secrets.sh`, which is not in the repo.
   Each switch lists the ones that are missing.

For a new machine, copy `hosts/gg.nix`, adjust it, and add an entry to `flake.nix`.

## Daily use

Edit files in `~/Dev/my-dotfiles`, then run `hms` (alias for `home-manager switch --flake ~/Dev/my-dotfiles`).
Changes under `config/nvim` apply right away, without `hms`.

## What's included

### zsh
- **Custom prompt**: shows current directory and git branch with dirty indicator
- **Aliases**:
  - Navigation: `..`, `...`
  - Git shortcuts: `ga`, `gs`, `gc`, `gco`, `gd`, `gl`, `gpu`, etc.
  - `gitdive`: repo statistics when joining a new project
- **Colors**: ANSI color variables for scripting
- **Optional**: fzf integration if installed

### tmux
- **Prefix**: `Ctrl+a` (instead of default `Ctrl-b`)
- **Mouse**: enabled
- **Vi mode**: copy mode uses vim keybindings and copies to the system clipboard (`pbcopy` on macOS, `xclip` on Linux)
- **Pane splitting**: `prefix + v` (horizontal), `prefix + i` (vertical)
- **Pane navigation**: `Ctrl-h/j/k/l`
- **Theme**: Catppuccin color scheme
- **Plugins**: tmux-resurrect and tmux-continuum, from nixpkgs
- **Other bindings**:
  - `prefix + Space`: zoom pane
  - `prefix + t`: choose session tree
  - `prefix + r`: reload config
  - `prefix + b`: break pane to new window

### inputrc
- Vi editing mode for readline-based applications
- `Ctrl-l` clears screen in both command and insert modes

### Ghostty
- `macos-option-as-alt = left`: on macOS, left Option produces `Alt` sequences, right Option produces special characters
- Shift+Enter sends a distinct key sequence that passes through tmux

### Claude Code
- Commands: `/commit`, `/describe`, `/ship`
- Global rules in `~/.claude/CLAUDE.md`
- `settings.json` is generated from `home/common.nix` on each switch, keeping Claude Code's own `autoMode` block
- Onshape MCP server: run `install-onshape-mcp` once, then add the API keys it asks for

### News summary
`send_news_summary.sh` sends `~/Documents/Claude/news_summary.txt` to Telegram on Saturday and Sunday at 9:00.
A systemd user timer runs it on Linux, a launchd agent on macOS.
