# No welcome message
set fish_greeting

# cat  = bat
export BAT_PAGER="cat"
export BAT_STYLE="changes,grid,header-filename,snip"
# ls = lsd (https://github.com/Peltoche/lsd)
alias ls "lsd"
alias ll "lsd -la"
alias gs "git status"
alias gap "git add -p"
alias unstage "git restore --staged"
alias rj "cd ~/rejot"
alias dc "docker compose"
alias gittree "tree --gitignore"
alias gca "git commit --amend"
alias scrpts "cat package.json | jq '.scripts'"
alias semcheck="~/rejot/semcheck/semcheck"
alias bunlock="~/dotfiles/bun-lock-resolve-conflicts.sh"
alias brwsr="~/pro/adw-browser/target/release/adw-browser"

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
fish_add_path -gPm /usr/local/go/bin
fish_add_path -gPm ~/go/bin
fish_add_path -gPm ~/.cargo/bin
fish_add_path -gPm ~/.local/bin

source ~/apps/gcloud/google-cloud-sdk/path.fish.inc

# Disable virtual env custom prompt
export VIRTUAL_ENV_DISABLE_PROMPT=true

export EDITOR=vim

export JAVA_HOME=/usr/lib/jvm/default/

# API keys from gnome-keyring
source ~/.config/fish/secrets.fish

# Prompt (cargo install starship --locked)
starship init fish | source


# pnpm
set -gx PNPM_HOME ~/.local/share/pnpm
fish_add_path -gPm $PNPM_HOME/bin
# pnpm end
