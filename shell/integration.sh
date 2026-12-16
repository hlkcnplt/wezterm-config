# Mac/Linux version of integration.ps1, for zsh and bash. Add to the end of ~/.zshrc or ~/.bashrc:
#   [ "$TERM_PROGRAM" = WezTerm ] && . ~/.config/wezterm/shell/integration.sh
__wez_prompt() {
    local ok=$? url=${PWD//\%/%25}
    url=${url// /%20}
    printf '\033]7;file://%s%s\033\\' "${HOSTNAME:-$HOST}" "$url"
    __wez_branch=$(git symbolic-ref --short -q HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null)
    __wez_branch=${__wez_branch:+ $__wez_branch}
    local arrow='38;2;224;138;106' e=$'\033'
    [ $ok -eq 0 ] || arrow=31
    if [ -n "$ZSH_VERSION" ]; then
        PROMPT="%{$e[38;2;217;218;224m%}%~%{$e[38;2;160;162;174m%}${__wez_branch//\%/%%} %{$e[${arrow}m%}❯%{$e[0m%} "
    else
        PS1="\[$e[38;2;217;218;224m\]\w\[$e[38;2;160;162;174m\]\${__wez_branch} \[$e[${arrow}m\]❯\[$e[0m\] "
    fi
    return $ok
}
if [ -n "$ZSH_VERSION" ]; then
    autoload -Uz add-zsh-hook && add-zsh-hook precmd __wez_prompt
elif [ -n "$BASH_VERSION" ]; then
    case "$PROMPT_COMMAND" in
        *__wez_prompt*) ;;
        *) PROMPT_COMMAND="__wez_prompt${PROMPT_COMMAND:+; $PROMPT_COMMAND}" ;;
    esac
fi
