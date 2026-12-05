# Export path of dotfiles repo
export DOTFILES_PATH="/Users/ndbroadbent/code/dotfiles"
source "$DOTFILES_PATH/bashrc/main.sh"

# Task Master aliases added on 6/27/2025
alias tm='task-master'
alias taskmaster='task-master'

# pnpm
export PNPM_HOME="/Users/ndbroadbent/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end
. "$HOME/.cargo/env"

# opencode
export PATH=/Users/ndbroadbent/.opencode/bin:$PATH

# Claude Code billed to the DocSpring Anthropic API key (Commercial Terms + DPA).
# Only for customer-data deep dives; see Notion > Compliance > AI Tools and Customer Data.
alias claude-api='CLAUDE_CONFIG_DIR="$HOME/.claude-api" claude'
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

# selltraces
export PATH="$HOME/.selltraces/bin:$PATH"

# Production Talira's MCP server token for Codex (~/.codex/config.toml, mcp_servers.talira bearer_token_env_var).
# Claude Code reads the same file through ~/.local/bin/talira-claude-headers. Source: 1Password
# op://nathans-ai-agents/talira-production-api-token/credential.
if [ -r "$HOME/.config/talira/production-token" ]; then
  TALIRA_API_TOKEN="$(tr -d '[:space:]' < "$HOME/.config/talira/production-token")"
  export TALIRA_API_TOKEN
fi
