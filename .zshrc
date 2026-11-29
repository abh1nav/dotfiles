# Environment
export TERM=xterm-256color
export GPG_TTY=$(tty)
export EDITOR='nvim'
export STARSHIP_CONFIG="$HOME/.config/starship.toml"
export GOPATH="$HOME/go"
export GOPRIVATE="github.com/twitsprout,github.com/abh1nav"
export NVM_DIR="$HOME/.nvm"

# History
HISTFILE=$HOME/.zsh_history
HISTSIZE=50000
SAVEHIST=10000
setopt append_history
setopt extended_history
setopt share_history
setopt hist_expire_dups_first

# Homebrew (must come before anything that calls a brew-installed tool)
if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# Tool init
# nvm: load without the slow `nvm use`, then add the default Node directly
if [[ -s "$NVM_DIR/nvm.sh" ]]; then
    . "$NVM_DIR/nvm.sh" --no-use
    () {
        local dirs=($NVM_DIR/versions/node/v$(<$NVM_DIR/alias/default)*/bin(N/nOn))
        (( $#dirs )) && path=($dirs[1] $path)
    }

    # Switch Node on cd, only when the target directory itself has an .nvmrc
    load-nvmrc() {
        [[ -f .nvmrc ]] || return 0
        local wanted="$(nvm version "$(<.nvmrc)")"
        if [[ "$wanted" == "N/A" ]]; then
            echo "Node $(<.nvmrc) from .nvmrc is not installed"
        elif [[ "$wanted" != "$(nvm version)" ]]; then
            nvm use
        fi
    }
    autoload -U add-zsh-hook
    add-zsh-hook chpwd load-nvmrc
    load-nvmrc
fi
# fzf: key bindings (Ctrl-R, Ctrl-T, Alt-C) and fuzzy completion
source <(fzf --zsh)
# starship: prompt
eval "$(starship init zsh)"

# PATH
if [[ -f "$HOME/.local/bin/env" ]]; then
    source "$HOME/.local/bin/env"
fi

# Drop duplicate entries, keeping the first occurrence
typeset -U path PATH
path=(
    $path
    $GOPATH/bin
    $HOME/tools/bin
)

# Zsh builtin modification
alias history='fc -l 1'

# Editor aliases
alias vi='nvim'
alias vim='nvim'

# Tmux aliases
# Create new tmux session with the provided name
alias tm='tmux new -s' # Example: tm api-server
# Attach to an existing tmux session with the given name
alias tma='tmux attach -d -t' # Example: tma api-server
# Create new tmux session with the name of the current folder
alias tmg='tmux new -s $(basename $(pwd))'

# Git aliases
alias lg="git log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr)%Creset' --abbrev-commit --date=relative"

# Navigation aliases
alias ls='eza -h'
alias ll='eza -lh'
alias la='eza -lha'
alias cr="cd $HOME/src"
alias cg="cd $HOME/go/src/github.com/twitsprout"
alias f="fd --type f --hidden --follow --max-results 1000 --exclude .git --exclude .cache --exclude node_modules --exclude vendor | fzf-tmux -p --reverse | xargs nvim"

# Other aliases
alias kc='kubectl'

# lowercase the uuidgen output in MacOS
alias uuidgen='uuidgen | tr "[:upper:]" "[:lower:]"'

# Local customizations (keep last so they can override anything above)
if [[ -f "$HOME/.localzshrc" ]]; then
    source $HOME/.localzshrc
fi
