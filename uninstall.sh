#!/usr/bin/env bash

set -euo pipefail

# ============================================================
#               AmartyaOS ZSH Uninstaller
# ============================================================
#
# Removes the installed AmartyaOS ZSH configuration and
# restores the most recent backup created by install.sh.
#
# Usage:
#
#   ./uninstall.sh
#   ./uninstall.sh --dry-run
#   ./uninstall.sh --help
#
# ============================================================


# ============================================================
# Configuration
# ============================================================
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"

TARGET_CONFIG="$CONFIG_HOME/amartyaos"
TARGET_ZSHRC="$HOME/.zshrc"

STATE_ROOT="$HOME/.local/share/amartyaos"
STATE_FILE="$STATE_ROOT/state"


DRY_RUN=false


# ============================================================
# Output
# ============================================================

info() {
    printf '\n[AmartyaOS] %s\n' "$1"
}

success() {
    printf '[✓] %s\n' "$1"
}

warning() {
    printf '[!] %s\n' "$1"
}

error() {
    printf '[✗] %s\n' "$1" >&2
}


# ============================================================
# Help
# ============================================================

show_help() {

    cat <<EOF

AmartyaOS ZSH Uninstaller

Usage:
    ./uninstall.sh
    ./uninstall.sh --dry-run
    ./uninstall.sh --help

Options:

    --dry-run
        Show what would be removed/restored without making changes.

    --help
        Show this help message.

EOF

}


# ============================================================
# Argument Parsing
# ============================================================

for argument in "$@"; do

    case "$argument" in

        --dry-run)
            DRY_RUN=true
            ;;

        --help|-h)
            show_help
            exit 0
            ;;

        *)
            error "Unknown option: $argument"
            exit 1
            ;;

    esac

done


# ============================================================
# Command Wrapper
# ============================================================

run() {

    if [[ "$DRY_RUN" == true ]]; then

        printf '[DRY-RUN]'

        for argument in "$@"; do
            printf ' %q' "$argument"
        done

        printf '\n'

    else

        "$@"

    fi
}


# ============================================================
# Basic Checks
# ============================================================

if [[ "$EUID" -eq 0 ]]; then
    error "Do not run this uninstaller as root."
    error "Run it as your normal user."
    exit 1
fi

# ============================================================
# Read Installation State
# ============================================================

if [[ ! -f "$STATE_FILE" ]]; then

    warning "No AmartyaOS installation state was found."

    if [[ ! -d "$TARGET_CONFIG" ]]; then
        info "AmartyaOS does not appear to be installed."
        exit 0
    fi

    error "An AmartyaOS configuration exists, but it is not"
    error "registered as an AmartyaOS installation."

    error "Refusing to remove it automatically."

    exit 1

fi


# ============================================================
# Load Installation State
# ============================================================

source "$STATE_FILE"


if [[ "${installed:-false}" != "true" ]]; then

    error "Installation state is invalid."
    error "Refusing to uninstall."

    exit 1

fi


BACKUP_DIR="${backup_dir:-}"


if [[ -z "$BACKUP_DIR" ]]; then

    error "Installation state does not contain a backup path."
    error "Refusing to uninstall."

    exit 1

fi


if [[ ! -d "$BACKUP_DIR" ]]; then

    error "Recorded backup does not exist:"
    error "$BACKUP_DIR"

    error "Refusing to remove the current configuration."

    exit 1

fi


# ============================================================
# Show Registered Installation
# ============================================================

info "Registered AmartyaOS installation found."

printf '  Version : %s\n' "${version:-unknown}"
printf '  Backup  : %s\n' "$BACKUP_DIR"

# ============================================================
# Confirmation
# ============================================================

if [[ "$DRY_RUN" == false ]]; then

    echo
    warning "This will remove the currently installed AmartyaOS"
    warning "ZSH configuration and restore the selected backup."
    echo

    read -r -p "Continue? [y/N] " answer

    case "$answer" in

        y|Y|yes|YES)
            ;;

        *)
            info "Uninstallation cancelled."
            exit 0
            ;;

    esac

fi


# ============================================================
# Remove AmartyaOS Configuration
# ============================================================

info "Removing AmartyaOS configuration..."

if [[ -d "$TARGET_CONFIG" ]]; then

    run rm -rf "$TARGET_CONFIG"

else

    warning "AmartyaOS configuration directory not found."

fi


# ============================================================
# Restore .zshrc
# ============================================================

BACKUP_ZSHRC="$BACKUP_DIR/.zshrc"

if [[ -f "$BACKUP_ZSHRC" ]]; then

    info "Restoring previous .zshrc..."

    run cp -a "$BACKUP_ZSHRC" "$TARGET_ZSHRC"

    success "Previous .zshrc restored."

else

    warning "No backed-up .zshrc exists in the selected backup."

fi


# ============================================================
# Complete
# ============================================================

echo

if [[ "$DRY_RUN" == true ]]; then

    echo "============================================================"
    echo "                  DRY RUN COMPLETE"
    echo "============================================================"
    echo
    echo "No changes were made."
    echo

else

    echo "============================================================"
    echo "            AMARTYAOS UNINSTALLATION COMPLETE"
    echo "============================================================"
    echo
    echo "The previous ZSH configuration has been restored."
    echo
    echo "Run:"
    echo
    echo "  source ~/.zshrc"
    echo
    echo "============================================================"

fi
