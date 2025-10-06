# No welcome message
set fish_greeting

# cat  = bat
export BAT_PAGER="cat"

# ls = lsd (https://github.com/Peltoche/lsd)
alias ls "lsd"
alias ll "lsd -la"
alias gs "git status"
alias gap "git add -p"
alias unstage "git restore --staged"
alias llm "/home/jan/dotfiles/llm-cmd/llm-cmd.py"
alias rj "cd /home/jan/rejot"
alias dc "docker compose"
alias gittree "tree --gitignore"
alias gca "git commit --amend"
alias scrpts "cat package.json | jq '.scripts'"
alias semcheck="/home/jan/rejot/semcheck/semcheck"
alias bunlock="/home/jan/dotfiles/bun-lock-resolve-conflicts.sh"

function gpnb
   git push --set-upstream origin $(git branch --show-current)
end

function take
    mkdir $argv && cd $argv
end

# View csv files
function csview
    cat $argv | sed -e 's/,,/, ,/g' | column -s, -t | less -#5 -N -S
end

# Add to path
set PATH /usr/local/go/bin $PATH
set PATH /home/jan/go/bin $PATH
set PATH /home/jan/.cargo/bin $PATH
set PATH /home/jan/.local/bin $PATH

source /home/jan/apps/gcloud/google-cloud-sdk/path.fish.inc

# Disable virtual env custom prompt
export VIRTUAL_ENV_DISABLE_PROMPT=true

export EDITOR=vim

export TERM=xterm-256color


