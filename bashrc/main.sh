#!/bin/bash
# Minimal interactive Bash config: environment for agents, and a prompt that costs almost nothing.
#
# The prompt runs no programs at all (the git branch comes from reading .git/HEAD), so a shell is back instantly
# after quitting an agent. Mise updates its environment only on cd, not at every prompt.
#
# Unloaded from the old config, in bashrc/disabled/: starship and the old prompt, direnv, bash-completion,
# auto-reload, and the old ~/.bashrc and ~/.bash_profile.

export LC_ALL=en_US.UTF-8
export BASH_SILENCE_DEPRECATION_WARNING=1
export HOMEBREW_NO_AUTO_UPDATE=1
# https://github.com/puma/puma/issues/1421
export OBJC_DISABLE_INITIALIZE_FORK_SAFETY=YES

export EDITOR="code --wait" VISUAL="code --wait" GIT_EDITOR=vim KUBE_EDITOR="code --wait"
# GUI_EDITOR is what `e` opens files and folders with
export GUI_EDITOR=code REACT_EDITOR=code BUNDLER_EDITOR=code

export HISTSIZE=20000 HISTFILESIZE=20000 HISTCONTROL=ignoredups:ignorespace
shopt -s histappend checkwinsize
unset MAILCHECK

# Builds and agents open many files at once. No `ulimit -u`: it set the hard limit too (below macOS's per-user
# limit), so shells and agents started from this one could hit "fork: Resource temporarily unavailable".
ulimit -n 1000000 2>/dev/null

# ---------------------------------------------------------------------------------------------------------------
# Toolchains
# ---------------------------------------------------------------------------------------------------------------
export JAVA_HOME="/opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home"
export GOPATH="$HOME/go"
export BUN_INSTALL="$HOME/.bun"
export PNPM_HOME="$HOME/Library/pnpm"
export PKG_CONFIG_PATH="/opt/homebrew/opt/openssl/lib/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"
# Homebrew zstd, for native gems (mysql2 and others)
export LDFLAGS="-L/opt/homebrew/opt/zstd/lib${LDFLAGS:+ $LDFLAGS}"
export CPPFLAGS="-I/opt/homebrew/opt/zstd/include${CPPFLAGS:+ $CPPFLAGS}"

# Rust: kache is Cargo's rustc-wrapper (~/.cargo/config.toml) and passes what it can't cache to sccache. Don't
# export RUSTC_WRAPPER: it would override kache.
# `kache init` keeps its own blocks in ~/.bashrc (test runner, shims on PATH, completions).
export SCCACHE_DIR="${SCCACHE_DIR:-$HOME/.cache/sccache}"

# Production Talira's MCP server token for Codex (~/.codex/config.toml, mcp_servers.talira bearer_token_env_var).
# Claude Code reads the same file through ~/.local/bin/talira-claude-headers. Source: 1Password
# op://nathans-ai-agents/talira-production-api-token/credential.
[[ -r $HOME/.config/talira/production-token ]] &&
  read -r TALIRA_API_TOKEN < "$HOME/.config/talira/production-token" && export TALIRA_API_TOKEN

# Claude Code billed to the DocSpring Anthropic API key (Commercial Terms + DPA).
# Only for customer-data deep dives; see Notion > Compliance > AI Tools and Customer Data.
alias claude-api='CLAUDE_CONFIG_DIR="$HOME/.claude-api" claude'

# ---------------------------------------------------------------------------------------------------------------
# PATH, highest priority first. Built once from scratch, so reloading this file doesn't grow it.
# ---------------------------------------------------------------------------------------------------------------
__path_front=(
  "$HOME/.local/lib/kache/shims"
  "$HOME/.selltraces/bin"
  "$HOME/.opencode/bin"
  "$HOME/.cargo/bin"
  "$PNPM_HOME"
  "$HOME/.elan/bin"
  /opt/homebrew/opt/imagemagick-full/bin
  "$GOPATH/bin"
  # Terraform wrapper to speed up convox commands
  "$HOME/code/convox_racks_terraform/scripts/terraform_wrapper"
  /opt/homebrew/opt/coreutils/libexec/gnubin
  "$BUN_INSTALL/bin"
  "$JAVA_HOME/bin"
  # Mise shims come before Homebrew so mise's versions win
  "$HOME/.local/share/mise/shims"
  /opt/homebrew/bin
  /opt/homebrew/sbin
  "$HOME/.npm-global/bin"
  "$HOME/bin"
  "$HOME/.local/bin"
)
__path_back=(
  ./node_modules/.bin
  "$DOTFILES_PATH/bin"
  /opt/homebrew/opt/imagemagick/bin
)
# Keep whatever the parent set (path_helper's system dirs, entries from the terminal or an agent harness), minus
# what's listed above.
__path_rest=:${__MISE_ORIG_PATH:-$PATH}:
for __p in "${__path_front[@]}" "${__path_back[@]}"; do
  while [[ $__path_rest == *":$__p:"* ]]; do __path_rest=${__path_rest//":$__p:"/:}; done
done
__path_rest=${__path_rest#:}; __path_rest=${__path_rest%:}
__path=
for __p in "${__path_front[@]}"; do [[ -d $__p ]] && __path+=${__path:+:}$__p; done
__path+=${__path_rest:+:$__path_rest}
for __p in "${__path_back[@]}"; do __path+=:$__p; done
export PATH=$__path
unset __p __path __path_front __path_back __path_rest

# ---------------------------------------------------------------------------------------------------------------
# Mise: loads each repo's tools and [env] (PATH entries, ports, keys), which agents started from this shell
# inherit. Its hook runs on cd only: after editing mise.toml in place, run `cd .` to reload it.
# ---------------------------------------------------------------------------------------------------------------
if [[ -x $HOME/.local/bin/mise ]]; then
  unset __MISE_ORIG_PATH
  eval "$("$HOME/.local/bin/mise" activate bash)"
fi

# ---------------------------------------------------------------------------------------------------------------
# Shortcuts: SCM Breeze's git shortcuts (gl, gco, gps…), aliases and functions (d, c, cls, clsr, e, dw, cdx, cx…).
# These only define names, so they cost nothing at the prompt; SCM Breeze adds ~0.17s when a shell starts.
# Never add anything here that sets PROMPT_COMMAND or a DEBUG trap.
# ---------------------------------------------------------------------------------------------------------------
[[ $- == *i* && -s $HOME/.scm_breeze/scm_breeze.sh ]] && source "$HOME/.scm_breeze/scm_breeze.sh"
for __m in aliases functions development convox docker haskell ip react_native ruby_on_rails gitlab github; do
  source "$DOTFILES_PATH/bashrc/$__m.sh"
done
unset __m autoreload_prompt_command
# Tab completion for git aliases and `c`, without loading bash-completion (~0.26s)
source "$DOTFILES_PATH/bashrc/git_completions.sh"
source "$DOTFILES_PATH/bash_completions/code_jump.bash"
source "$DOTFILES_PATH/rails_shell/rails_shell.sh"

# ---------------------------------------------------------------------------------------------------------------
# Prompt: "~/code/docspring main $". No subshells and no programs; `$` turns red after a failed command.
# ---------------------------------------------------------------------------------------------------------------
__prompt() {
  local status=$? dir=$PWD git='' head='' branch=''
  while :; do
    if [[ -f $dir/.git/HEAD ]]; then
      git=$dir/.git
      break
    elif [[ -f $dir/.git ]]; then
      # A worktree or submodule: .git is a file holding "gitdir: <path>"
      read -r git < "$dir/.git"
      git=${git#gitdir: }
      [[ $git == /* ]] || git=$dir/$git
      break
    fi
    [[ -z $dir ]] && break
    dir=${dir%/*}
  done
  if [[ -n $git ]] && read -r head < "$git/HEAD" 2>/dev/null; then
    if [[ $head == "ref: refs/heads/"* ]]; then branch=${head#ref: refs/heads/}; else branch=${head:0:7}; fi
  fi
  local mark='\[\e[0m\]$'
  ((status)) && mark='\[\e[1;31m\]$\[\e[0m\]'
  PS1="\[\e[1;36m\]\w\[\e[0m\]${branch:+ \[\e[35m\]$branch\[\e[0m\]} $mark "
}
PROMPT_COMMAND=__prompt
