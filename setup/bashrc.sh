#!/usr/bin/env bash
# Writes ~/.bash_profile and ~/.bashrc. Everything else is in bashrc/main.sh.
CURRENT_DIR=$(pwd)

echo "=> Setting up ~/.bash_profile..."
cat > ~/.bash_profile <<'EOF'
# Login shells load the same config as other interactive shells.
[[ -r ~/.bashrc ]] && source ~/.bashrc
EOF

echo "=> Setting up ~/.bashrc..."
cat > ~/.bashrc <<EOF
export DOTFILES_PATH="${CURRENT_DIR}"
source "\$DOTFILES_PATH/bashrc/main.sh"
EOF
