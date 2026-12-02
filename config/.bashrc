#
# ~/.bashrc
#

shopt -s histappend
shopt -s extglob
shopt -s globstar
shopt -s checkjobs

# If not running interactively, don't do anything
[[ $- != *i* ]] && return
HISTCONTROL=ignoredups:ignorespace:ignoreboth
HISTSIZE=50000
HISTFILESIZE=100000

# 1. Share immediately to the file, but DO NOT force-feed it to the up-arrow
export PROMPT_COMMAND="history -a; $PROMPT_COMMAND"

# 2. Tell fzf to read the freshly updated history file every time you press Ctrl+R
if [ -n "$FZF_TMUX" ] || [ -f ~/.fzf.bash ] || command -v fzf &> /dev/null; then
    # Bind Ctrl+R to sync the file first, then trigger fzf
    bind '"\C-r": "\C-e \C-u history -a; history -c; history -r; fzf-history-widget\n"'
fi

alias ls='eza --icons -lAh --group-directories-first'
alias bashrc='source ~/.bashrc'
alias hx='helix'
alias update='sudo pacman -Syu'
alias pupdate='paru -Syu'
alias install='sudo pacman -S'
alias remove='sudo pacman -Rs'
alias pinstall='paru -S'
alias premove='paru -Rs'
alias search='pacman -Ss'
alias psearch='paru -Ss'
alias zed='env -u WAYLAND_DISPLAY zeditor'
alias lg='lazygit'
alias ldock='lazydocker'
alias save='tmux-session save'
alias restore='tmux-session restore'
alias tarcosa='tmux a -t Arcosa || tmux new-session -A -s Arcosa'
alias rm='rm -iv'
alias claer='clear'
alias clera='clear'
alias clare='clear'
alias crd='npx concurrently -c "#93c5fd,#c4b5fd,#9636a4" "php artisan serve --host=localhost" "npm run dev --silent" "php artisan reverb:start --port=8082" --names=server,vite,reverb --kill-others'
alias fast="python -m uvicorn main:app --host 0.0.0.0 --port 5000 --reload"
alias crdf='npx concurrently -c "#93c5fd,#c4b5fd" "php artisan serve --host=localhost --port=8001" "npm run dev --silent" --names=server,client --kill-others'
alias up='docker compose -f ~/Work/wms_arcosa/docker-compose.yml up --build -d'
alias down='docker compose -f ~/Work/wms_arcosa/docker-compose.yml down'
alias pstorm='setsid flatpak run com.jetbrains.PhpStorm >/dev/null 2>&1 &'

activate() {
  local NAME=$1
  source "$NAME/bin/activate"
}

# Local binaries
export PATH="/home/mau/.local/bin:$PATH"

# PHP
# export PATH="/home/mau/.config/herd-lite/bin:$PATH"
# export PHP_INI_SCAN_DIR="/home/mau/.config/herd-lite/bin:$PHP_INI_SCAN_DIR"
export PATH="/home/mau/.laravel/bin":$PATH

# Node
export PATH="/home/mau/.npm-global/bin:$PATH"

# fnm
FNM_PATH="/home/mau/.local/share/fnm"
if [ -d "$FNM_PATH" ]; then
  export PATH="$FNM_PATH:$PATH"
  eval "$(fnm env --shell bash)"
fi
# export NODE_OPTIONS="--max-old-space-size=1200"

# Go
export PATH=$PATH:/usr/local/go/bin
export PATH="$PATH:$(go env GOPATH)/bin"

# Starship
export STARSHIP_CONFIG=~/.config/starship/starship.toml
eval "$(starship init bash)"

# Mermaid
export PUPPETEER_EXECUTABLE_PATH=/usr/bin/chromium

fastfetch

. "$HOME/.cargo/env"

eval "$(fzf --bash)"

# opencode
export PATH=/home/mau/.opencode/bin:$PATH
export TINYFISH_API_KEY='sk-tinyfish-WhKYWP9aNHEzDcBeZicM95Vou8HSlJsJ'

# Zoxide
eval "$(zoxide init bash)"
