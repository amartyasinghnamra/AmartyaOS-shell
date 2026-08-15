# AmartyaOS Shell — Pre-Release Notes

**Version:** 0.05  
**Status:** Pre-release / active testing

This document records known issues discovered during real-world testing
before the first stable release.

---

## Known Issue

### Installer Backup Point Is Replaced During Reinstallation

**Status:** Known bug  
**Severity:** High for uninstall/reinstallation workflows  
**Discovered:** 2026-08-14

When AmartyaOS Shell is installed for the first time, the installer correctly
backs up the user's existing `.zshrc`.

However, if AmartyaOS Shell is subsequently installed again while it is
already active, the installer currently creates a new backup of the
AmartyaOS `.zshrc` itself.

This can replace the original user configuration as the backup referenced by
the installation state.

### Observed behavior

The original custom ZSH configuration existed before AmartyaOS Shell was
created.

After the first installation, the original configuration was correctly
backed up.

After uninstalling and reinstalling AmartyaOS Shell, a later backup contained
the AmartyaOS `.zshrc`:

    # AmartyaOS ZSH Configuration

    source ~/.config/amartyaos/...

When that later backup was restored during uninstall, the AmartyaOS
configuration directory had already been removed.

This resulted in the user's original custom ZSH environment not being
restored correctly and instead falling back toward a default/broken ZSH
environment.

### Expected behavior

The first pre-AmartyaOS user configuration should remain the canonical
restoration point for the lifetime of the installation.

Repeated installations or reinstalls should not replace that restoration
point.

The intended lifecycle is:

    Original user ZSH
          ↓
    Install AmartyaOS
          ↓
    AmartyaOS Shell
          ↓
    Reinstall / update
          ↓
    AmartyaOS Shell
          ↓
    Uninstall
          ↓
    Original user ZSH

### Planned fix

The installer will distinguish between:

- first installation
- reinstallation/update

On the first installation, the user's existing `.zshrc` becomes the
canonical uninstall restoration point.

On subsequent installations, that restoration point will be preserved.

Additional backups may still be created for rollback or update purposes, but
the uninstaller will continue to use the canonical pre-installation backup
recorded in the installation state.

---

## Testing Status

The following workflows have been tested on the development system:

- Dependency detection — PASS
- Dependency installation/verification — PASS
- Installer dry-run — PASS
- Initial installation — PASS
- Configuration validation — PASS
- Installation state creation — PASS
- Uninstallation — PARTIAL
- Original custom ZSH restoration after reinstall — FAIL
- Reinstallation after uninstall — PASS

The installer is currently functional for normal first-time installation,
but the reinstall/uninstall lifecycle should be considered **not yet
release-ready**.

---

## Release Policy

This pre-release should not yet be considered a stable release.

The backup lifecycle bug should be fixed and the following sequence should
pass before the first stable release:

    install
      ↓
    uninstall
      ↓
    original configuration restored
      ↓
    install again
      ↓
    uninstall again
      ↓
    original configuration restored again

Fresh-machine testing should also be performed with a user account other
than the original development account.

