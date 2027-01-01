# Stick your fingers in my eyes
source $ZDOTDIR/alias
[ -e $ZDOTDIR/local ] && source $ZDOTDIR/local # not in the repo

# load modules
zmodload zsh/complist
autoload -U compinit && compinit
autoload -U colors && colors

# cmp opts
zstyle ':completion:*' menu select # tab opens cmp menu
zstyle ':completion:*' special-dirs true # force . and .. to show in cmp menu
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS} ma=7 # colorize cmp menu
zstyle ':completion:*' squeeze-slashes false # explicit disable to allow /*/ expansion

# main opts
setopt append_history inc_append_history share_history # save at once, share across sessions
setopt hist_ignore_dups hist_ignore_space # don't save repeats or commands starting with a space
setopt auto_menu menu_complete # autocmp first menu match
setopt autocd # type a dir to cd
setopt auto_param_slash # when a dir is completed, add a / instead of a trailing space
setopt no_case_glob no_case_match # make cmp case insensitive
setopt globdots # include dotfiles
setopt extended_glob # match ~ # ^
setopt interactive_comments # allow comments in shell
unsetopt prompt_sp # don't autoclean blanklines
stty stop undef # disable accidental ctrl s

# history opts
HISTSIZE=1000000
SAVEHIST=1000000
HISTFILE=~/.cache/zsh_history

# binds
bindkey -e # no vim mode (zsh turns it on by itself when EDITOR is nvim)
source <(fzf --zsh) # ctrl r searches history
bindkey "^H" backward-kill-word

# prompt: one line, tide style, no background. colours come from stylix (see zsh.nix)
source $ZDOTDIR/colors
zmodload zsh/datetime
autoload -U add-zsh-hook

_prompt_preexec() { _cmd_start=$EPOCHSECONDS }

# git branch and counts: ⇡ahead ⇣behind ~conflict +staged !changed ?untracked
_prompt_git() {
  REPLY=
  local out line branch oid s
  local -i ahead behind conflict staged changed untracked
  out=$(command git status --porcelain=v2 --branch 2>/dev/null) || return
  for line in ${(f)out}; do
    case $line in
      '# branch.oid '*) oid=${line#\# branch.oid } ;;
      '# branch.head '*) branch=${line#\# branch.head } ;;
      '# branch.ab '*) s=(${=line}); ahead=${s[3]#+}; behind=${s[4]#-} ;;
      u\ *) (( conflict++ )) ;;
      [12]\ *)
        [[ ${line[3]} != . ]] && (( staged++ ))
        [[ ${line[4]} != . ]] && (( changed++ )) ;;
      \?\ *) (( untracked++ )) ;;
    esac
  done
  [[ $branch == '(detached)' ]] && branch=@${oid[1,7]}

  REPLY=" %F{$c_git} ${branch//\%/%%}"
  (( ahead )) && REPLY+=" ⇡$ahead"
  (( behind )) && REPLY+=" ⇣$behind"
  (( conflict )) && REPLY+=" %F{$c_error}~$conflict"
  (( staged )) && REPLY+=" %F{$c_dirty}+$staged"
  (( changed )) && REPLY+=" %F{$c_dirty}!$changed"
  (( untracked )) && REPLY+=" %F{$c_muted}?$untracked"
  REPLY+='%f'
}

_prompt_precmd() {
  local code=$? dir head= tail right=
  local -i took

  # parent dirs in normal weight, current dir in bold; long paths get shortened
  dir=${(%):-'%(5~|%-1~/…/%3~|%~)'}
  tail=${dir:t}
  [[ $dir == */?* ]] && head=${dir%$tail}
  [[ $dir == / ]] && tail=/

  _prompt_git
  PROMPT="%F{$c_icon}%f  %F{$c_dir}${head//\%/%%}%B${tail//\%/%%}%b%f${REPLY} %(?.%F{$c_ok}.%F{$c_error})❯%f "

  # right side: exit code, slow command time, background jobs, clock
  (( code )) && right+="%F{$c_error}✘ $code%f  "
  if [[ -n $_cmd_start ]]; then
    (( took = EPOCHSECONDS - _cmd_start ))
    if (( took >= 3600 )); then right+="%F{$c_dirty}$(( took / 3600 ))h $(( took % 3600 / 60 ))m%f  "
    elif (( took >= 60 )); then right+="%F{$c_dirty}$(( took / 60 ))m $(( took % 60 ))s%f  "
    elif (( took >= 3 )); then right+="%F{$c_dirty}${took}s%f  "
    fi
    unset _cmd_start
  fi
  RPROMPT="${right}%(1j.%F{$c_git}✦ %j%f  .)%F{$c_muted}%D{%-I:%M%P}%f"
}

add-zsh-hook preexec _prompt_preexec
add-zsh-hook precmd _prompt_precmd

# start message. uptime is read from /proc so it works with any `uptime` binary
_uptime() {
  local secs rest
  read -r secs rest < /proc/uptime
  secs=${secs%.*}
  local -i d=$(( secs / 86400 )) h=$(( secs % 86400 / 3600 )) m=$(( secs % 3600 / 60 ))
  local -a parts
  (( d )) && parts+=("$d day${${d:#1}:+s}")
  (( h )) && parts+=("$h hour${${h:#1}:+s}")
  (( m || ! $#parts )) && parts+=("$m minute${${m:#1}:+s}")
  print -r -- ${(j:, :)parts}
}

# syntax highlighting, must stay last
source ~/.nix-profile/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# highlight what you type in theme colours too
ZSH_HIGHLIGHT_STYLES[command]="fg=$c_dir"
ZSH_HIGHLIGHT_STYLES[builtin]="fg=$c_dir"
ZSH_HIGHLIGHT_STYLES[alias]="fg=$c_dir"
ZSH_HIGHLIGHT_STYLES[function]="fg=$c_dir"
ZSH_HIGHLIGHT_STYLES[unknown-token]="fg=$c_error"
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]="fg=$c_git"
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]="fg=$c_git"
