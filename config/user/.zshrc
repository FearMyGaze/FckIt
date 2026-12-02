# ~/.zshrc - F#ckIt! edition

# Doom Emacs CLI
export PATH="$HOME/.config/emacs/bin:$PATH"

# macOS Homebrew (ignored on Arch)
if [[ "$OSTYPE" == darwin* ]]; then
  export HOMEBREW_NO_ENV_HINTS=1
  [[ -d /opt/homebrew/opt/rustup/bin ]] && export PATH="/opt/homebrew/opt/rustup/bin:$PATH"
fi

# Starship prompt
if command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi

# History
HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000
setopt EXTENDED_HISTORY
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_FIND_NO_DUPS
setopt HIST_SAVE_NO_DUPS
setopt SHARE_HISTORY
setopt INC_APPEND_HISTORY

# Options
setopt auto_cd
setopt extended_glob
setopt correct
setopt interactivecomments

# Completion
autoload -Uz compinit
compinit -d ~/.zcompdump
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# Keybindings
bindkey -e
if (( $+widgets[history-substring-search-up] )); then
  bindkey '^[[A' history-substring-search-up
  bindkey '^[[B' history-substring-search-down
fi
bindkey '^R' history-incremental-search-backward
bindkey '^[[3~' delete-char

# zsh-autosuggestions (Arch path, Homebrew fallback)
if [[ -o zle ]]; then
  for _plugin in \
    /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh \
    /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
  do
    [[ -f "$_plugin" ]] && { source "$_plugin"; break; }
  done
  unset _plugin
fi

# Greeting
print -P "%F{red}Be careful%f"
print -P "This machine has no brain use your own"

# File and system aliases
if command -v lsd >/dev/null 2>&1; then
  alias ls='lsd'
  alias ll='lsd -ll'
  alias la='lsd -a'
  alias l='lsd -l'
  alias lt='lsd --tree'
else
  alias ls='ls --color=auto -h'
  alias ll='ls -la'
  alias la='ls -A'
  alias l='ls -CF'
fi
command -v bat >/dev/null 2>&1 && alias cat='bat'
command -v tldr >/dev/null 2>&1 && alias man='tldr'
if command -v tokei >/dev/null 2>&1; then
  alias loc='tokei'
  alias wc='loc'
fi
command -v hunk >/dev/null 2>&1 && alias hunk='hunk diff --mode split'
command -v posting >/dev/null 2>&1 && alias api='posting'
command -v zoxide >/dev/null 2>&1 && alias zs='zoxide query -l'

alias cls='clear'
alias del='rm -rf'
alias '??'=pwd
alias ..='cd ..'
alias ...='cd ../..'
alias '....'='cd ../../..'
alias ver='which'
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'
alias df='df -h'
alias duh='du -h'
alias free='free -h'
alias ps='ps auxf'
alias mkdir='mkdir -pv'
alias wget='wget -c'
alias histg='history | grep'
alias myip='curl ipinfo.io/ip'
alias ports='netstat -tulanp'

# Git aliases
alias g='git'
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gf='git fetch'
alias gm='git merge'
alias gpu='git push'
alias gpl='git pull'
alias gp='git push'
alias gl='git pull'
alias gdiff='git diff'
alias gd='gh dash'
alias gco='git checkout'
alias gb='git branch'
alias gbl='git branch -a'
alias gbc='git switch -c'
alias glog='git log --oneline --graph --decorate --all'
alias lg='lazygit'

# Docker aliases
alias d='docker'
alias dcompose='docker-compose'
alias dps='docker ps'
alias di='docker images'
alias drm='docker rm'
alias drmi='docker rmi'

# System
alias update='yay -Syu'
alias cleanup='yay -Sc && paccache -r'
alias reboot='sudo reboot'
alias poweroff='sudo poweroff'

# Editors
alias emacs='emacs -nw'
alias e='zed'
alias em='emacsclient -c -a emacs'
alias vim='nvim'
alias ds='doom sync'
alias du='doom upgrade'
alias dc='zed ~/.config/doom'

# Rands
alias n='yazi'
alias adbc='adb connect'

# Shell config
alias sz='source ~/.zshrc'
alias zz='zed ~/FckIt'

# Config shortcuts
alias dots='cd ~/FckIt && git status'
alias hyprconf='zed ~/.config/hypr/'
alias zedconf='zed ~/.config/zed/'
alias emacsconf='zed ~/.config/doom/'

# macOS-only helpers
if [[ "$OSTYPE" == darwin* ]]; then
  alias buc='echo "Upgrading Homebrew packages" && brew upgrade && echo "Starting cleanup" && brew cleanup --prune=all'
  alias defaultKeyRepeat='defaults write -g InitialKeyRepeat -int 12 && defaults write -g KeyRepeat -int 1 && print -P "%F{red}Settings applied%f"'
  alias showHiddenFiles='defaults write com.apple.finder AppleShowAllFiles YES && killall Finder'
  alias quarantine='sudo xattr -rd com.apple.quarantine'
  alias vlc_wav='duti -s org.videolan.vlc com.microsoft.waveform-audio all'
  alias vlc_mp3='duti -s org.videolan.vlc public.mp3 all'
fi

# OpenCode in the current directory
uwu() {
  opencode "$PWD"
}

# Functions
mkcd() { mkdir -p "$1" && cd "$1"; }

mdir() {
  mkdir -p "$@" && cd "$@"
}

extract() {
  if [ -f "$1" ]; then
    case "$1" in
      *.tar.bz2) tar xjf "$1" ;;
      *.tar.gz) tar xzf "$1" ;;
      *.bz2) bunzip2 "$1" ;;
      *.rar) unrar x "$1" ;;
      *.gz) gunzip "$1" ;;
      *.tar) tar xf "$1" ;;
      *.tbz2) tar xjf "$1" ;;
      *.tgz) tar xzf "$1" ;;
      *.zip) unzip "$1" ;;
      *.Z) uncompress "$1" ;;
      *.7z) 7z x "$1" ;;
      *) echo "'$1' cannot be extracted via extract()" ;;
    esac
  else
    echo "'$1' is not a valid file"
  fi
}

downloadVideo() {
  yt-dlp -f 'bv*+ba/b' "$@"
}

downloadVideos() {
  yt-dlp -f 'bv*+ba/b' -a "$@"
}

downloadPlaylist() {
  yt-dlp -x --audio-format mp3 --audio-quality 0 -o "%(playlist_index)03d - %(title)s.%(ext)s" --yes-playlist "$@"
}

downloadPlaylistFrom() {
  yt-dlp -x --audio-format mp3 --audio-quality 0 -o "%(playlist_index)03d - %(title)s.%(ext)s" --yes-playlist --playlist-start "$@"
}

downloadSong() {
  yt-dlp -x --audio-format mp3 --audio-quality 0 -o "%(title)s.%(ext)s" "$@"
}

downloadSongs() {
  yt-dlp -x --audio-format mp3 --audio-quality 0 -a "$@"
}

mp4_to_mp3() {
  for file in *.mp4 *.mkv *.avi *.webm *.flv(N); do
    ffmpeg -i "$file" -vn -ab 192k "${file:r}.mp3"
  done
}

mov_to_mp4() {
  if [[ $# -eq 0 ]]; then
    echo "Usage: mov_to_mp4 <file.mov>"
    return 1
  fi
  for file in "$@"; do
    if [[ -f "$file" ]]; then
      ffmpeg -i "$file" -vcodec libx264 -acodec aac "${file:r}.mp4"
    else
      echo "File not found: $file"
    fi
  done
}

webm_to_mp4() {
  if [[ $# -eq 0 ]]; then
    echo "Usage: webm_to_mp4 <file.webm>"
    return 1
  fi
  for file in "$@"; do
    if [[ -f "$file" ]]; then
      ffmpeg -i "$file" -c:v libx264 -pix_fmt yuv420p -c:a aac "${file:r}.mp4"
    else
      echo "File not found: $file"
    fi
  done
}

vcompress() {
  local input="$1"
  if [[ -z "$input" ]]; then
    echo "Usage: vcompress input_file.mp4 [bitrate]"
    return 1
  fi
  local bitrate="${2:-2000k}"
  local output="${input:r}_compressed.mp4"
  local encoder='libx264'
  [[ "$OSTYPE" == darwin* ]] && encoder='h264_videotoolbox'
  ffmpeg -i "$input" -vcodec "$encoder" -b:v "$bitrate" "$output"
}

# Tool initialization
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init zsh)"
if [[ -t 0 && -o zle ]] && command -v fzf >/dev/null 2>&1; then
  eval "$(fzf --zsh)" 2>/dev/null || true
fi
if command -v direnv >/dev/null 2>&1; then
  eval "$(direnv hook zsh)"
fi

# zsh-syntax-highlighting (keep last)
if [[ -o zle ]]; then
  for _plugin in \
    /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
    /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
  do
    [[ -f "$_plugin" ]] && { source "$_plugin"; break; }
  done
  unset _plugin
fi

# Local overrides
[ -f ~/.zshrc.local ] && source ~/.zshrc.local
