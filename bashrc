# ==================================================
# Environment
# ==================================================

export EDITOR=vim
export VISUAL=vim
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.cargo/bin:$PATH"

# Interactive shell only
[[ $- != *i* ]] && return


# ==================================================
# History
# ==================================================

HISTFILE="$HOME/.bash_history"
HISTSIZE=100000
HISTFILESIZE=100000
HISTCONTROL=ignoredups:ignorespace

shopt -s histappend

# Synchronize history across terminals
PROMPT_COMMAND="history -a; history -n${PROMPT_COMMAND:+; $PROMPT_COMMAND}"


# ==================================================
# Completion
# ==================================================

if [ -f /etc/bash_completion ]; then
    source /etc/bash_completion
elif [ -f /usr/share/bash-completion/bash_completion ]; then
    source /usr/share/bash-completion/bash_completion
elif [ -f /opt/homebrew/etc/profile.d/bash_completion.sh ]; then
    source /opt/homebrew/etc/profile.d/bash_completion.sh
elif [ -f /usr/local/etc/profile.d/bash_completion.sh ]; then
    source /usr/local/etc/profile.d/bash_completion.sh
fi


# ==================================================
# Aliases
# ==================================================

# General
alias c='clear'
alias grep='grep --color=auto'
alias pc='proxychains -q'

# Files
if [[ "$(uname -s)" == "Darwin" ]]; then
    alias ls='ls -G'
else
    alias ls='ls --color=auto'
fi

alias ll='ls -l'
alias la='ls -a'
alias l.='ls -d .*'

# History
alias h='history'
alias ha='history'
alias hg='history | grep'

# Ripgrep
alias rgcc='rg -g "*.cpp"'
alias rgh='rg -g "*.h"'
alias rgpb='rg -g "*.proto"'
alias rggo='rg -g "*.go"'


# ==================================================
# FZF
# ==================================================

if command -v fzf >/dev/null 2>&1; then
    export FZF_DEFAULT_OPTS='
        --height=60%
        --layout=reverse
        --border
        --info=inline
    '

    if command -v rg >/dev/null 2>&1; then
        export FZF_DEFAULT_COMMAND='rg --files --hidden -g "!.git"'
        export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    fi

    # Shell integration
    if fzf --bash >/dev/null 2>&1; then
        eval "$(fzf --bash)"
    elif [ -f "$HOME/.fzf.bash" ]; then
        source "$HOME/.fzf.bash"
    elif [ -f /usr/share/doc/fzf/examples/key-bindings.bash ]; then
        source /usr/share/doc/fzf/examples/key-bindings.bash
    fi
fi


# ==================================================
# File Search
# ==================================================

# ff: fuzzy find files
ff() {
    local file
    local preview

    if command -v bat >/dev/null 2>&1; then
        preview='bat --color=always --style=numbers --line-range=:100 -- {}'
    elif command -v batcat >/dev/null 2>&1; then
        preview='batcat --color=always --style=numbers --line-range=:100 -- {}'
    else
        preview='head -100 -- {}'
    fi

    file=$(
        rg --files --hidden -g '!.git' |
        fzf --query="$*" \
            --preview="$preview" \
            --preview-window='right:60%'
    ) || return

    [[ -n "$file" ]] && "$EDITOR" -- "$file"
}


# fs: fuzzy search file contents
fs() {
    local result
    local file
    local rest
    local line
    local preview

    if command -v bat >/dev/null 2>&1; then
        preview='bat --color=always --style=numbers --highlight-line {2} -- {1}'
    elif command -v batcat >/dev/null 2>&1; then
        preview='batcat --color=always --style=numbers --highlight-line {2} -- {1}'
    else
        preview='head -200 -- {1}'
    fi

    result=$(
        rg --line-number \
            --no-heading \
            --color=always \
            --smart-case \
            --hidden \
            -g '!.git' \
            -- "${*:-.}" |
        fzf --ansi \
            --delimiter ':' \
            --preview="$preview" \
            --preview-window='right:60%:+{2}-5'
    ) || return

    [[ -z "$result" ]] && return

    file="${result%%:*}"
    rest="${result#*:}"
    line="${rest%%:*}"

    "$EDITOR" "+$line" -- "$file"
}



# ==================================================
# Zoxide
# ==================================================

if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init bash)"
fi


# ==================================================
# Starship
# ==================================================

if command -v starship >/dev/null 2>&1; then
    eval "$(starship init bash)"
else
    PS1='\[\e[32m\]\u@\h \[\e[34m\]\w\[\e[0m\] \$ '
fi

export http_proxy="http://127.0.0.1:7897"
export https_proxy="$http_proxy"
export HTTP_PROXY="$http_proxy"
export HTTPS_PROXY="$http_proxy"
