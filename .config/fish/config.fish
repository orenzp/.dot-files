# Set up Homebrew first without spawning `brew shellenv` on every startup
if test -x /opt/homebrew/bin/brew
  set -gx HOMEBREW_PREFIX /opt/homebrew
  set -gx HOMEBREW_CELLAR /opt/homebrew/Cellar
  set -gx HOMEBREW_REPOSITORY /opt/homebrew
  fish_add_path -gmP /opt/homebrew/bin /opt/homebrew/sbin
else if test -x /usr/local/bin/brew
  set -gx HOMEBREW_PREFIX /usr/local
  set -gx HOMEBREW_CELLAR /usr/local/Cellar
  set -gx HOMEBREW_REPOSITORY /usr/local/Homebrew
  fish_add_path -gmP /usr/local/bin /usr/local/sbin
end

# User local binaries, krew, LM Studio, and Python 3.10 (fish_add_path skips missing dirs)
fish_add_path -gP "$HOME/.local/bin" "$HOME/.krew/bin" "$HOME/.lmstudio/bin" "/Library/Frameworks/Python.framework/Versions/3.10/bin"

# Default FZF options
set -gx FZF_DEFAULT_OPTS "--height 40% --layout=reverse --border"

if test -S "$HOME/Library/Containers/com.bitwarden.desktop/Data/.bitwarden-ssh-agent.sock"
  set -gx SSH_AUTH_SOCK "$HOME/Library/Containers/com.bitwarden.desktop/Data/.bitwarden-ssh-agent.sock"
end

# ASDF tool to manage runtime version for cli like kubectl
if test -f /opt/homebrew/opt/asdf/libexec/asdf.fish
  source /opt/homebrew/opt/asdf/libexec/asdf.fish
else if test -f $HOME/.asdf/asdf.fish
  source $HOME/.asdf/asdf.fish
end

if status is-interactive
  function fish_greeting
    if type -q fortune
      echo
      if test -d ~/.fortunes
        fortune -s 50% ~/.fortunes riddles humorists computers definitions
      else
        fortune -s riddles humorists computers definitions
      end
      echo
    end
  end

  set -l current_tty (tty 2>/dev/null); and set -gx GPG_TTY $current_tty # For Yadm Encrypt command to work.

  if not set -q CMUX_WORKSPACE_ID; and test "$PWD" = "$HOME"; and test -d ~/repos
    cd ~/repos
  end

  if functions -q fzf_configure_bindings
    fzf_configure_bindings --variables=\e\e --processes=\eP
  end

  # nvm.fish configuration
  if not functions -q nvm
    if not functions -q fisher
      curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher install jorgebucaran/fisher
    end
    # fisher install jorgebucaran/nvm.fish
  end
end


# Let cmux's claude wrapper win, so sessions resume after quitting
if set -q CMUX_CLAUDE_WRAPPER_SHIM_ROOT
    fish_add_path -gmP $CMUX_CLAUDE_WRAPPER_SHIM_ROOT
end

# Route agy (Antigravity) through cmux's wrapper so its sessions resume too
if set -q CMUX_BUNDLED_CLI_PATH
    function agy --wraps agy
        set -l cmux_agy (path dirname $CMUX_BUNDLED_CLI_PATH)/agy
        $cmux_agy $argv
    end
end
