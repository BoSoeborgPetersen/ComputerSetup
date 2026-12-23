# ComputerSetup

Personal Windows setup: install script, shell profile, terminal settings and icons.

| File | Purpose | Goes in |
| --- | --- | --- |
| `win-setup.ps1` | Installs apps (WinGet), WSL and PowerShell modules, and removes preinstalled apps | Run from the repo |
| `Microsoft.PowerShell_profile.ps1` | PowerShell profile: prompt, aliases, helper functions | `$PROFILE` |
| `bsobo.omp.json` | Oh My Posh theme, loaded by the profile | `~\bsobo.omp.json` |
| `windows-terminal-settings.json` | Windows Terminal settings | Windows Terminal's `settings.json` |
| `.gitconfig` | Git user and core settings | `~\.gitconfig` |
| `winfetch.ps1` | Copy of [winfetch](https://github.com/lptstr/winfetch) 2.5.1 (system info) | Anywhere on `PATH` |
| `Icons/` | Icons and background images for terminal profiles | `Pictures\Icons` in OneDrive |

## Notes

- `win-setup.ps1` is best run section by section rather than in one go. It changes
  UAC and execution policy settings, and some lines are marked `# Work` or
  `# Private` and only apply to that kind of machine.
- The terminal settings and the last part of `win-setup.ps1` contain absolute paths
  (user name, OneDrive folder, `C:\git`). Adjust them for a new machine.
- The terminal font is `CaskaydiaCove NF`, from [Nerd Fonts](https://github.com/ryanoasis/nerd-fonts).
