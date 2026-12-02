[[ -s "/Users/ndbroadbent/.profile" ]] && source "/Users/ndbroadbent/.profile" # Load the default .profile
source "/Users/ndbroadbent/.bashrc"

test -e "${HOME}/.iterm2_shell_integration.bash" && source "${HOME}/.iterm2_shell_integration.bash"

. "$HOME/.cargo/env"

export PATH="$HOME/.elan/bin:$PATH"
export PATH="/opt/homebrew/opt/imagemagick-full/bin:$PATH"
# >>> kache test runner >>>
[ -n "${CARGO_TARGET_AARCH64_APPLE_DARWIN_RUNNER-}" ] || CARGO_TARGET_AARCH64_APPLE_DARWIN_RUNNER='kache test-runner'; export CARGO_TARGET_AARCH64_APPLE_DARWIN_RUNNER
# <<< kache test runner <<<
# >>> kache shell completions >>>
if [[ $- == *i* && -r '/Users/ndbroadbent/.local/share/kache/completions/kache.bash' ]]; then
    . '/Users/ndbroadbent/.local/share/kache/completions/kache.bash'
fi
# <<< kache shell completions <<<
# >>> kache compiler cache >>>
case "$PATH" in
    '/Users/ndbroadbent/.local/lib/kache/shims'|'/Users/ndbroadbent/.local/lib/kache/shims':*) ;;
    *) export PATH='/Users/ndbroadbent/.local/lib/kache/shims'${PATH:+:"$PATH"} ;;
esac
# <<< kache compiler cache <<<
