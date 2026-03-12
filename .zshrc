# .zshrc

# this is required for M2 homebrew installs
fpath+=/opt/homebrew/share/zsh/site-functions

# Make terminal pretty
setup_prompt() {
    git_prompt() {
        local branch stash_marker

        branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null) || return

        if ! git diff --quiet 2>/dev/null \
            || ! git diff --cached --quiet 2>/dev/null \
            || [[ -n $(git ls-files --others --exclude-standard 2>/dev/null) ]]; then
            branch="${branch}%F{203}*%f"
        fi

        if git rev-parse --verify refs/stash >/dev/null 2>&1; then
            stash_marker='%F{214}$%f'
        fi

        printf ' %s%s' "$branch" "$stash_marker"
    }

    setopt prompt_subst
    PROMPT='%F{33}%~%f$(git_prompt)%F{161}❯%f '
}

setup_prompt

# syntax highlighting
source $HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# Useful aliases
alias flask-dev="docker exec -it feelgoodpharma-dev-1 flask dev"
alias ll="ls -lah"

# allow comment in interactive shells
setopt interactivecomments

# Fuzzy finder
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh
