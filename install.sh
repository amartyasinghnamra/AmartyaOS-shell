#!/usr/bin/env bash

set -euo pipefail

# ============================================================
#                 AmartyaOS ZSH Installer
#                         v0.1
# ============================================================
#
# APT-based Debian derivative installer for the AmartyaOS ZSH environment.
#
# Features:
#   • Dependency detection
#   • Dependency installation
#   • Real dry-run mode
#   • Configuration backup
#   • Safe configuration installation
#   • Installed configuration validation
#   • Installation state tracking
#
# Usage:
#
#   ./install.sh
#   ./install.sh --dry-run
#   ./install.sh --help
#
# ============================================================


# ============================================================
# Configuration
# ============================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

SOURCE_CONFIG="$SCRIPT_DIR/amartyaos"
SOURCE_ZSHRC="$SCRIPT_DIR/.zshrc"

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"

TARGET_CONFIG="$CONFIG_HOME/amartyaos"
TARGET_ZSHRC="$HOME/.zshrc"

STATE_ROOT="$HOME/.local/share/amartyaos"
STATE_FILE="$STATE_ROOT/state"

BACKUP_ROOT="$STATE_ROOT/backups"

BACKUP_ID="$(date '+%Y%m%d-%H%M%S')"
BACKUP_DIR="$BACKUP_ROOT/$BACKUP_ID"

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

AmartyaOS ZSH Installer

Usage:
    ./install.sh
    ./install.sh --dry-run
    ./install.sh --help

Options:

    --dry-run
        Show what the installer would do without making changes.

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
            echo "Use './install.sh --help' for usage."
            exit 1
            ;;

    esac

done


# ============================================================
# Command Execution Wrapper
# ============================================================
#
# Normal mode:
#     command is executed.
#
# Dry-run mode:
#     command is displayed but NOT executed.
#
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
# File Copy Wrapper
# ============================================================

copy_file() {

    local source="$1"
    local destination="$2"

    if [[ "$DRY_RUN" == true ]]; then

        printf '[DRY-RUN] cp -a %q %q\n' \
            "$source" \
            "$destination"

    else

        cp -a "$source" "$destination"

    fi
}


# ============================================================
# Basic Checks
# ============================================================

if [[ "$EUID" -eq 0 ]]; then

    error "Do not run this installer as root."
    error "Run it as your normal user."

    exit 1

fi


if [[ ! -d "$SOURCE_CONFIG" ]]; then

    error "AmartyaOS configuration directory not found:"
    error "$SOURCE_CONFIG"

    exit 1

fi


if [[ ! -f "$SOURCE_ZSHRC" ]]; then

    error "AmartyaOS .zshrc not found:"
    error "$SOURCE_ZSHRC"

    exit 1

fi


# ============================================================
# Dry-Run Notice
# ============================================================

if [[ "$DRY_RUN" == true ]]; then

    echo
    echo "============================================================"
    echo "                 AMARTYAOS DRY RUN"
    echo "============================================================"
    echo
    echo "No changes will be made to the system."
    echo

fi


# ============================================================
# APT Package Manager Detection
# ============================================================
#
# Do not identify distributions by /etc/os-release ID or name.
# Debian-based distributions use APT even when their IDs differ.
# Requiring apt-get keeps this installer independent of distro names.
#
# ============================================================

if ! command -v apt-get >/dev/null 2>&1; then

    error "APT package manager (apt-get) was not found."
    error "This installer requires an APT-based Debian derivative."

    exit 1

fi

PACKAGE_MANAGER="$(command -v apt-get)"

success "APT package manager detected: $PACKAGE_MANAGER"



# ============================================================
# Dependency Definitions
# ============================================================
#
# Format:
#
#   TYPE|CHECK|PACKAGE
#
# TYPE:
#   command → executable must exist
#   file    → specific file must exist
#
# ============================================================

DEPENDENCIES=(

    "command|eza|eza"
    "command|zoxide|zoxide"
    "command|fortune|fortune"
    "command|broot|broot"
    "command|fdfind|fd-find"

    "file|/usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh|zsh-autosuggestions"

    "file|/usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh|zsh-syntax-highlighting"

)


# ============================================================
# Dependency Checking
# ============================================================

MISSING_PACKAGES=()


check_dependency() {

    local type="$1"
    local check="$2"

    case "$type" in

        command)

            command -v "$check" >/dev/null 2>&1

            ;;

        file)

            [[ -f "$check" ]]

            ;;

        *)

            return 1

            ;;

    esac
}


info "Checking dependencies..."


for dependency in "${DEPENDENCIES[@]}"; do

    IFS='|' read -r type check package <<< "$dependency"

    if check_dependency "$type" "$check"; then

        success "$check"

    else

        warning "$check is missing"

        MISSING_PACKAGES+=("$package")

    fi

done


# ============================================================
# Missing Dependency Installation
# ============================================================

if (( ${#MISSING_PACKAGES[@]} > 0 )); then

    echo
    echo "The following packages are missing:"
    echo

    printf '  • %s\n' "${MISSING_PACKAGES[@]}"

    echo

    if [[ "$DRY_RUN" == true ]]; then

        echo "The installer would ask:"
        echo
        echo "Install them now? [Y/n]"
        echo
        echo "[DRY-RUN] No packages will actually be installed."

    else

        read -r -p "Install them now? [Y/n] " answer

        case "${answer:-Y}" in

            y|Y|yes|YES)

                info "Updating package lists..."

                run sudo "$PACKAGE_MANAGER" update

                info "Installing dependencies..."

                run sudo "$PACKAGE_MANAGER" install -y "${MISSING_PACKAGES[@]}"

                success "Dependency installation completed."

                ;;

            *)

                error "Required dependencies were not installed."
                error "Installation cancelled."

                exit 1

                ;;

        esac

    fi

else

    success "All dependencies are installed."

fi


# ============================================================
# Dependency Verification
# ============================================================

if [[ "$DRY_RUN" == false ]]; then

    info "Verifying dependencies..."

    for dependency in "${DEPENDENCIES[@]}"; do

        IFS='|' read -r type check package <<< "$dependency"

        if ! check_dependency "$type" "$check"; then

            error "Dependency verification failed:"
            error "$check"

            exit 1

        fi

    done

    success "Dependency verification passed."

fi


# ============================================================
# Backup
# ============================================================

info "Preparing configuration backup..."


if [[ -f "$TARGET_ZSHRC" ]]; then

    run mkdir -p "$BACKUP_DIR"

    copy_file "$TARGET_ZSHRC" "$BACKUP_DIR/.zshrc"

    if [[ "$DRY_RUN" == true ]]; then
        echo "[DRY-RUN] Existing .zshrc would be backed up."
    else
        success "Existing .zshrc backed up."
    fi

fi


if [[ -d "$TARGET_CONFIG" ]]; then

    run mkdir -p "$BACKUP_DIR"

    copy_file "$TARGET_CONFIG" "$BACKUP_DIR/amartyaos"

    if [[ "$DRY_RUN" == true ]]; then
        echo "[DRY-RUN] Existing AmartyaOS configuration would be backed up."
    else
        success "Existing AmartyaOS configuration backed up."
    fi

fi


if [[ "$DRY_RUN" == true ]]; then

    echo
    echo "[DRY-RUN] Backup location:"
    echo "           $BACKUP_DIR"

else

    if [[ -d "$BACKUP_DIR" ]]; then

        success "Backup created:"
        printf '  %s\n' "$BACKUP_DIR"

    fi

fi


# ============================================================
# Install Configuration
# ============================================================

info "Installing AmartyaOS shell configuration..."


run mkdir -p "$CONFIG_HOME"


if [[ -d "$TARGET_CONFIG" ]]; then

    run rm -rf "$TARGET_CONFIG"

fi


copy_file "$SOURCE_CONFIG" "$TARGET_CONFIG"

copy_file "$SOURCE_ZSHRC" "$TARGET_ZSHRC"


if [[ "$DRY_RUN" == true ]]; then

    echo "[DRY-RUN] Configuration would be installed."

else

    success "Configuration installed."

fi


# ============================================================
# Validate Installed Configuration
# ============================================================

info "Validating configuration..."


if [[ "$DRY_RUN" == true ]]; then

    echo "[DRY-RUN] Would validate:"
    echo "           $TARGET_ZSHRC"
    echo "           $TARGET_CONFIG"

else

    if ! zsh -n "$TARGET_ZSHRC"; then

        error "Installed .zshrc failed syntax validation."
        error "Installation has not been registered."

        exit 1

    fi


    for file in "$TARGET_CONFIG"/*; do

        [[ -f "$file" ]] || continue

        case "$(basename "$file")" in

            README.md|version|dependencies)
                continue
                ;;

        esac


        if ! zsh -n "$file"; then

            error "Syntax validation failed:"
            error "$file"

            error "Installation has not been registered."

            exit 1

        fi

    done


    success "Configuration validation passed."

fi


# ============================================================
# Record Installation State
# ============================================================
#
# State is written ONLY after installation and validation
# succeed.
#
# This allows uninstall.sh to identify the exact backup
# belonging to this installation.
#
# ============================================================

if [[ "$DRY_RUN" == true ]]; then

    echo
    echo "[DRY-RUN] Would create installation state:"
    echo "           $STATE_FILE"

else

    mkdir -p "$STATE_ROOT"

    VERSION="unknown"

    if [[ -f "$SOURCE_CONFIG/version" ]]; then
        VERSION="$(cat "$SOURCE_CONFIG/version")"
    fi


    cat > "$STATE_FILE" <<EOF
installed=true
version=$VERSION
backup_dir=$BACKUP_DIR
config_dir=$TARGET_CONFIG
zshrc=$TARGET_ZSHRC
installed_at=$(date --iso-8601=seconds)
EOF


    success "Installation state recorded."

fi


# ============================================================
# Completion
# ============================================================

echo


if [[ "$DRY_RUN" == true ]]; then

    echo "============================================================"
    echo "                    DRY RUN COMPLETE"
    echo "============================================================"
    echo
    echo "No changes were made."
    echo
    echo "Run './install.sh' to perform the actual installation."
    echo

else

    echo "============================================================"
    echo "             AMARTYAOS INSTALLATION COMPLETE"
    echo "============================================================"
    echo
    echo "Configuration:"
    echo "  $TARGET_CONFIG"
    echo
    echo "Backup:"
    echo "  $BACKUP_DIR"
    echo
    echo "State:"
    echo "  $STATE_FILE"
    echo
    echo "Activate with:"
    echo
    echo "  source ~/.zshrc"
    echo
    echo "============================================================"

fi
