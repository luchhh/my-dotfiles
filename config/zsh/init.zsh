# Completion
autoload -Uz compinit && compinit

# ls colors
export CLICOLOR=1

# Default editor
export EDITOR=nvim
export VISUAL=nvim

# Source all alias files
for alias_file in ~/.config/zsh/aliases/*.zsh; do
  source "$alias_file"
done

# Source core configurations
source ~/.config/zsh/lib/colors.zsh
source ~/.config/zsh/lib/prompt.zsh

# asdf shims
export PATH="${ASDF_DATA_DIR:-$HOME/.asdf}/shims:$PATH"

# Optional tools
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# direnv hook (silent — set log_format in ~/.config/direnv/direnv.toml, empty string to see output)
command -v direnv &>/dev/null && eval "$(direnv hook zsh)"

# Nix daemon, for shells that the system profile did not set up
[ -f /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ] && source /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh

# Local secrets (not tracked by chezmoi)
[ -f ~/.config/secrets.sh ] && source ~/.config/secrets.sh
