HISTFILE=~/.zsh_history HISTSIZE=10000 SAVEHIST=10000
setopt share_history hist_ignore_dups autocd prompt_subst
autoload -Uz compinit vcs_info && compinit
zstyle ':completion:*' menu select
zstyle ':vcs_info:git:*' formats ' %F{magenta}%b%f'
precmd() { vcs_info }
PROMPT='%F{cyan}%~%f${vcs_info_msg_0_} %F{yellow}❯%f '
alias ll='ls -lah --color=auto'
# plugins: paths differ per distro
for p in zsh-autosuggestions zsh-syntax-highlighting; do
  for d in /usr/share/zsh/plugins/$p /usr/share/$p /usr/share/zsh/site-functions; do
    [[ -r $d/$p.zsh ]] && { source $d/$p.zsh; break }
  done
done
export PATH="$HOME/.local/bin:$PATH"
[[ -r ~/.config/zsh/spoonyspoonicus-colors.zsh ]] && source ~/.config/zsh/spoonyspoonicus-colors.zsh
[[ -o interactive ]] && command -v mitufetch >/dev/null && mitufetch
