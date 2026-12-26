#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
PS1='[\u@\h \W]\$ '

# Pi
export PATH="/home/icarus/.local/share/pi-node/node-v22.23.2-linux-x64/bin:$PATH"

# >>> grok installer >>>
export PATH="$HOME/.grok/bin:$PATH"
[[ -r "$HOME/.grok/completions/bash/grok.bash" ]] && source "$HOME/.grok/completions/bash/grok.bash"
# <<< grok installer <<<

. "$HOME/.local/share/../bin/env"

export PATH=$PATH:/home/icarus/.spicetify
export PATH="$HOME/.local/spotify/usr/bin:$PATH"
