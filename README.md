# AmartyaOS Shell

A modular ZSH environment developed for **AmartyaOS** and designed to
work across Debian-based Linux distributions.

AmartyaOS Shell provides a structured, reproducible ZSH configuration
with custom aliases, functions, startup UI, command handlers, terminal
Easter eggs, plugins, dependency management, and safe
installation/uninstallation.

The configuration is designed so it can be cloned and installed without
depending on the original developer's home directory.

------------------------------------------------------------------------

## Features

-   Modular ZSH configuration
-   Custom aliases and navigation helpers
-   Custom shell functions
-   ZSH autosuggestions
-   ZSH syntax highlighting
-   Zoxide integration
-   Broot integration
-   `eza` based file listing
-   `fd-find` integration
-   Fortune-based terminal Easter eggs
-   Custom command-not-found handling
-   AmartyaOS startup banner and system initialization display
-   Automatic dependency detection
-   Optional dependency installation
-   Safe `.zshrc` backup
-   Installation state tracking
-   Safe uninstall and configuration restoration
-   Full dry-run mode

------------------------------------------------------------------------

## Requirements

Supported platforms:

-   Debian-based Linux distributions with the APT package manager
    (`apt-get`), including Debian, Ubuntu, Linux Mint, Pop!_OS, Zorin OS,
    Kali Linux, and other APT-based derivatives.
-   Package availability can vary by distribution release and enabled
    repositories.

Required shell:

-   ZSH

Dependencies:

-   `eza`
-   `zoxide`
-   `fortune`
-   `broot`
-   `fd-find`
-   `zsh-autosuggestions`
-   `zsh-syntax-highlighting`

The installer checks for these dependencies and can install missing
packages through APT on supported systems. It does not rely on a
distribution name or a hard-coded list of OS IDs.

------------------------------------------------------------------------

## Installation

Clone the repository:

``` bash
git clone https://github.com/amartyasinghnamra/AmartyaOS-shell
cd AmartyaOS-shell
```

Run the installer:

``` bash
./install.sh
```

The installer will:

1.  Detect the operating system.
2.  Check required dependencies.
3.  Offer to install missing dependencies.
4.  Back up the existing `.zshrc`.
5.  Back up the existing AmartyaOS configuration if present.
6.  Install the AmartyaOS ZSH configuration.
7.  Validate the installed configuration.
8.  Record installation state.

After installation:

``` bash
source ~/.zshrc
```

### Set ZSH as your default shell (optional)

AmartyaOS Shell configures ZSH, but it does **not** change your default
login shell automatically. You can keep your current shell and start ZSH
manually whenever you want.

If ZSH is not installed yet, install it first:

``` bash
sudo apt-get update
sudo apt-get install zsh
```

Check that ZSH is available:

``` bash
command -v zsh
zsh --version
```

To make ZSH your default login shell for your user:

``` bash
chsh -s "$(command -v zsh)"
```

Enter your user password if prompted, then **log out and log back in**
(or restart your terminal session). Verify the selected login shell with:

``` bash
echo "$SHELL"
```

It should show the path to ZSH, commonly `/usr/bin/zsh`.

> **Note:** Changing the default shell is optional and affects only your
> user account. The installer does not run `chsh` or change your login
> shell. If you prefer to keep your current default shell, simply run
> `zsh` whenever you want to use AmartyaOS Shell.

------------------------------------------------------------------------

## Dry Run

The installer supports a dry-run mode:

``` bash
./install.sh --dry-run
```

Dry-run mode shows the operations that would be performed without
changing the system.

It does not:

-   modify `.zshrc`
-   modify `~/.config/amartyaos`
-   install packages
-   create backups
-   create installation state

This makes it possible to inspect the installation before applying it.

------------------------------------------------------------------------

## Uninstallation

Run:

``` bash
./uninstall.sh
```

The uninstaller uses the installation state created by `install.sh`.

It identifies the exact backup associated with the installation instead
of simply selecting the newest backup.

The uninstaller will:

1.  Verify that an AmartyaOS installation state exists.
2.  Verify that the recorded backup exists.
3.  Ask for confirmation.
4.  Remove the installed AmartyaOS configuration.
5.  Restore the backed-up `.zshrc`.
6.  Remove the installation state.

Backups are intentionally preserved.

A dry-run is also available:

``` bash
./uninstall.sh --dry-run
```

------------------------------------------------------------------------

## Installation State

AmartyaOS Shell stores installation state under:

``` text
~/.local/share/amartyaos/
```

The structure is:

``` text
~/.local/share/amartyaos/
├── state
└── backups/
    └── <installation-timestamp>/
```

The state file records:

-   installation status
-   configuration version
-   exact backup directory
-   installed configuration directory
-   installed `.zshrc`
-   installation timestamp

This allows the uninstaller to restore the correct backup safely.

------------------------------------------------------------------------

## Configuration

The installed configuration is placed in:

``` text
~/.config/amartyaos/
```

The repository contains:

``` text
amartyaos/
├── aliases
├── dependencies
├── easteregg
├── environment
├── functions
├── handler
├── options
├── plugins
├── startup
├── version
└── README.md
```

### Modules

  Module           Purpose
  ---------------- -----------------------------------------------------
  `aliases`        Shell aliases and command shortcuts
  `dependencies`   Dependency definitions and related configuration
  `easteregg`      Terminal Easter eggs and greeting responses
  `environment`    Environment variables and environment configuration
  `functions`      Custom shell functions
  `handler`        Command-not-found handling
  `options`        ZSH options and completion configuration
  `plugins`        External ZSH plugin integration
  `startup`        Startup banner and prompt
  `version`        Configuration version
  `README.md`      Module documentation

------------------------------------------------------------------------

## Shell Experience

The configuration provides an AmartyaOS-style startup experience and
prompt.

The startup environment displays system information and presents the
terminal as part of the AmartyaOS user experience.

------------------------------------------------------------------------

## Easter Eggs

AmartyaOS Shell contains intentional terminal Easter eggs.

Examples include:

``` text
hi
hello
hey
namaste
namaskar
konnichiwa
ohayo
nihao
bonjour
hola
```

These are handled by the command-not-found system and may return
greetings and a random fortune.

These are **Easter eggs**, not core system functionality.

------------------------------------------------------------------------

## Design Principles

### Reproducibility

The configuration does not depend on the developer's home directory.

Paths are resolved using the current user's environment.

### Modularity

Configuration is separated into independent modules rather than being
placed into one large `.zshrc`.

### Safety

Existing user configuration is backed up before installation.

The uninstaller refuses to remove an unregistered configuration when no
valid installation state exists.

### Reversibility

Every installation records the exact backup associated with that
installation.

This allows the previous configuration to be restored.

### Transparency

Dry-run mode allows users to inspect what the installer intends to do
before making changes.

------------------------------------------------------------------------

## Repository Structure

``` text
.
├── .gitignore
├── .zshrc
├── README.md
├── LICENSE
├── install.sh
├── uninstall.sh
└── amartyaos/
    ├── aliases
    ├── dependencies
    ├── easteregg
    ├── environment
    ├── functions
    ├── handler
    ├── options
    ├── plugins
    ├── startup
    ├── version
    └── README.md
```

------------------------------------------------------------------------

## Version

Current configuration version:

``` text
0.05
```

The installer and uninstaller are currently an early distribution
version of the AmartyaOS Shell environment.

------------------------------------------------------------------------

## License

See `LICENSE`.

------------------------------------------------------------------------

## Author

**Amartya Singh Namra**

AmartyaOS is an independent personal operating-system customization and
development project.
