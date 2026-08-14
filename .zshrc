# ============================================================
#                AmartyaOS ZSH Configuration
# ============================================================
#
# Main entry point for the AmartyaOS ZSH environment.
#
# All AmartyaOS shell modules are stored in:
#
#   ~/.config/amartyaos/
#
# This file intentionally contains only the module loader and
# a small amount of user-independent shell configuration.
#
# ============================================================


# ============================================================
# AmartyaOS Configuration Directory
# ============================================================

AMARTYAOS_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/amartyaos"


# ============================================================
# Load AmartyaOS Modules
# ============================================================

for module in \
    options \
    plugins \
    environment \
    aliases \
    functions \
    startup \
    easteregg \
    handler
do
    module_file="$AMARTYAOS_CONFIG/$module"

    if [[ -f "$module_file" ]]; then
        source "$module_file"
    fi
done


# ============================================================
# User-local Environment
# ============================================================

# User-local executable directory.
export PATH="$HOME/.local/bin:$PATH"

# Cargo-installed binaries.
if [[ -d "$HOME/.cargo/bin" ]]; then
    export PATH="$HOME/.cargo/bin:$PATH"
fi


# ============================================================
# OpenCode
# ============================================================
#
# Add OpenCode to PATH when installed for the current user.
#
# No username-specific path is used.
# ============================================================

if [[ -d "$HOME/.opencode/bin" ]]; then
    export PATH="$HOME/.opencode/bin:$PATH"
fi


# ============================================================
# Shell Options
# ============================================================

setopt INTERACTIVE_COMMENTS


# ============================================================
# AmartyaOS Defaults
# ============================================================

alias quit='exit'
