# .zshrc

# this is required for M2 homebrew installs
fpath+=/opt/homebrew/share/zsh/site-functions

# Make termianl pretty
autoload -U promptinit; promptinit
prompt pure
prompt_newline='%666v'
PROMPT=" $PROMPT"
zstyle :prompt:pure:git:stash show yes

# syntax highlighting
source $HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# Useful aliases
alias flask-dev="docker exec -it feelgoodpharma-dev-1 flask dev"
alias ll="ls -lah"

# allow comment in interactive shells
setopt interactivecomments

# Fuzzy finder
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh