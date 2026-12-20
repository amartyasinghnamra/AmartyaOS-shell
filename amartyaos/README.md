# AmartyaOS Shell Configuration

The AmartyaOS Shell Configuration provides the modular ZSH
environment used by AmartyaOS.

## Version

0.05

## Modules

| Module | Purpose |
|---|---|
| `aliases` | Shell aliases |
| `options` | ZSH options and completion |
| `startup` | Startup message and prompt |
| `plugins` | External ZSH plugins |
| `functions` | Custom shell functions |
| `easteregg` | AmartyaOS terminal Easter eggs |
| `handler` | Command-not-found and other command handlers |
| `environment` | Environment variables and command mappings |

## Dependencies

The current configuration requires the following packages:

- `eza`
- `zoxide`
- `fortune`
- `zsh-autosuggestions`
- `zsh-syntax-highlighting`
- `broot`
- `fd-find`

### Debian-based distributions (APT)

On Debian-based distributions with APT, install the required dependencies
with:

sudo apt update
sudo apt install eza zoxide fortune zsh-autosuggestions zsh-syntax-highlighting broot fd-find

> Note: `fd-find` is the package name.
> On Ubuntu/Debian, its executable is `fdfind`.

## Configuration

The main ZSH configuration loads the AmartyaOS modules from:

~/.config/amartyaos/

The configuration is intentionally modular so individual components
can be modified without turning `.zshrc` into a large configuration file.

## Installation

The configuration is currently under development.

A reproducible installation script will be provided as the AmartyaOS
shell configuration is migrated into the main AmartyaOS repository.

## Easter Eggs

The `easteregg` module provides small interactive responses for
common commands and greetings.

These are purely cosmetic and are not required for the shell
environment to function.

## Project Structure

amartyaos/
├── aliases
├── easteregg
├── environment
├── functions
├── handler
├── options
├── plugins
├── startup
├── version
├── README.md
└── backup/
    └── bashrc.backup

## License

Part of the AmartyaOS project.
