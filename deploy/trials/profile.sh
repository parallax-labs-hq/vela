# Every sign-in: a plain prompt, no saved history (the next player must not see it), and the lock's message.
export LANG=C.UTF-8 PAGER=less
unset HISTFILE
case $- in *i*)
  PS1='\u:\w\$ '
  alias ls='ls --color=auto' grep='grep --color=auto'
  [ -r "$HOME/dare.txt" ] && { echo; cat "$HOME/dare.txt"; echo; } ;;
esac
