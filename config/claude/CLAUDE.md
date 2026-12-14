# Global Claude Rules

## Dotfiles

Files under `~/.claude/`, `~/.config/` and the other dotfiles come from the home-manager flake in `~/Dev/my-dotfiles`.
Edit them there, never in place: most of them are read-only links into the Nix store.
Then run `hms` (alias for `home-manager switch --flake ~/Dev/my-dotfiles`) to apply the change, and commit and push with plain `git` in `~/Dev/my-dotfiles`.

To install a package, add it to `home.packages` in `home/common.nix` (or `home/linux.nix` for Linux-only tools, `services.flatpak.packages` there for GUI apps) and run `hms`.

`~/.claude/settings.json` is the exception: each switch rewrites it from `home/common.nix` and keeps only Claude Code's own `autoMode` block, so change permissions and plugins in `home/common.nix`.

## Git worktrees

Create every git worktree under `~/Dev/worktrees/`.
