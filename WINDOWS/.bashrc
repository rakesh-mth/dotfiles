if [[ $TERM == vtpcon ]]; then
    export TERM=cygwin
fi

# Set up ssh-agent
SSH_ENV="$HOME/.ssh/environment"

function start_agent {
    echo "Initializing new SSH agent..."
    touch $SSH_ENV
    chmod 600 "${SSH_ENV}"
    /usr/bin/ssh-agent | sed 's/^echo/#echo/' >> "${SSH_ENV}"
    . "${SSH_ENV}" > /dev/null
    /usr/bin/ssh-add
    /usr/bin/ssh-add ~/.ssh/id_rsa
    /usr/bin/ssh-add ~/.ssh/id_rsa_github
}

# Source SSH settings, if applicable
if [ -f "${SSH_ENV}" ]; then
    . "${SSH_ENV}" > /dev/null
    kill -0 $SSH_AGENT_PID 2>/dev/null || {
        start_agent
    }
else
    start_agent
fi

[ -f ~/.fzf.bash ] && source ~/.fzf.bash

# fzf directory list: fd skips .git and git-ignored folders; the preview shows the folder contents.
if command -v fd &> /dev/null; then
    export FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'
fi
export FZF_ALT_C_OPTS="--preview 'ls -A --color=always {} | head -50'"

# fzf key bindings: Ctrl-T pastes a file path, Ctrl-R searches history, Alt-C cds into a directory.
if command -v fzf &> /dev/null; then
    eval "$(fzf --bash)"
fi

# fcd [root] [depth]: pick a directory under root (default: here) with fzf and cd into it.
fcd() {
    local root="${1:-.}"
    local depth="${2:-}"
    local dir
    dir=$(fd --type d --hidden --exclude .git ${depth:+--max-depth "$depth"} . "$root" |
        fzf --preview 'ls -A --color=always {} | head -50')
    if [ -n "$dir" ]; then
        cd "$dir" || return
    fi
}

command -v zoxide &> /dev/null && eval "$(zoxide init bash)"

# Alt+Z runs zi (pick a recent folder with fzf). Ctrl-X Ctrl-Z is a helper key the macro uses;
# the macro sets aside the typed line, cds, redraws the prompt, then puts the line back.
if [[ $- == *i* ]] && command -v zoxide &> /dev/null; then
    bind -m emacs-standard -x '"\C-x\C-z": zi'
    bind -m emacs-standard '"\ez": "\C-e \C-a\C-k\C-x\C-z\C-m\C-y\C-h"'
fi

