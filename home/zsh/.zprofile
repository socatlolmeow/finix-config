# env vars set on login, from BreadOnPenguins' dots (GPL-3.0). zsh settings are in .zshrc

export PATH="$HOME/.local/bin:$PATH"
export EDITOR="emacs"
export TERMINAL="alacritty"
export BROWSER="librewolf"
export FZF_CTRL_R_OPTS="--style minimal --color 16 --info inline --no-sort --no-preview" # history search

# colored less and man pages
export LESS="R --use-color -Dd+r -Du+b"
export MANPAGER="less -R --use-color -Dd+r -Du+b"
