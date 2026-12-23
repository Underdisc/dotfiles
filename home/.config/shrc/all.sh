source ".config/shrc/git.sh"
source ".config/shrc/server.sh"

alias home='cd ~/home'
alias dl='cd ~/home/download/new'
alias nb='node build.js'
alias rmd='rm -rf'
alias diff='diff --color'
alias lapdf='latex -c-style-errors -output-format=pdf'
alias clip='xclip -selection clipboard'

alias rsyncd='rsync --daemon --no-detach'
base_rsync_flags='--human-readable --recursive --times --modify-window=3 --devices --links --specials --verbose --itemize-changes --progress'
alias archive="rsync $base_rsync_flags"
alias reflect="rsync $base_rsync_flags --delete"

alias ls='ls --color=auto'
alias la='ls -a'
alias ll='ls -l --time-style=long-iso --human-readable'
alias lla='ls -la'

r() {
  local action="$1"
  if [[ "$action" == "" ]]; then
    echo "Error: Missing action." >&2
    return
  fi
  local host="$2"
  if [[ "$host" == "" ]]; then
    echo "Error: Missing hostname." >&2
    return
  fi
  local rest="${@:3}"
  local cwd="$PWD/"
  if [[ "$action" == "push" ]]; then
    reflect $rest "$cwd" "$host:$cwd"
  elif [[ "$action" == "pull" ]]; then
    reflect $rest "$host:$cwd" "$cwd"
  else
    echo "Error: \"$action\" is not an acceptable action." >&2
  fi
}

y() {
  local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
  command yazi "$@" --cwd-file="$tmp"
  IFS= read -r -d '' cwd < "$tmp"
  [ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd"
  command rm -f -- "$tmp"
}

t() {
  hostname=$(hostname)
  config_dir=~/.config/btop
  system_config=$config_dir/system.conf
  cat $config_dir/btop.conf > $system_config
  if [ -f $config_dir/$hostname.conf ]; then
    cat $config_dir/$hostname.conf >> $system_config
  fi
  command btop --config $system_config --preset 0
}

format() {
  for file in "$@"; do
    extension="${file##*.}"
    if [[ "$extension" =~ ^(ts|js|html|css)$ ]]; then
      prettier --write --log-level warn "$file"
    elif [[ "$extension" =~ ^(cc|hh|h)$ ]]; then
      clang-format -style=file -i "$file"
    elif [[ "$extension" =~ ^(lua)$ ]]; then
      stylua --search-parent-directories "$file"
    fi
  done;
}

mkcd()
{
  mkdir $1
  cd $1
}

# Save the current directory in a tmux variable so that we can start new panes
# in the same directory.
function set_tmux_pwd() {
  if [ -n "$TMUX" ]; then
    tmux setenv TMUXPWD_$(tmux display -p "#D") "$PWD"
    tmux rename-window "$(echo $PWD | sed 's|^/home/[[:alnum:]]\+|~|')"
  fi
}
function cd_internal() {
  cd "$1"
  set_tmux_pwd
}
set_tmux_pwd
alias cd=cd_internal

# Go to ~ when not in a tmux session.
if [ ! -n "$TMUX" ]; then
  cd ~
fi
