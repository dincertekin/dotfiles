# dotfiles

My Windows setup, NixOS configuration and editor settings, kept in Git so a
new machine feels like home in minutes. New to dotfiles? See the
[Arch Wiki](https://wiki.archlinux.org/title/Dotfiles).

## What's inside

| Folder | What it is |
|---|---|
| [`windows/setup.ps1`](windows/setup.ps1) | Installs my apps with winget (browser, media, dev tools, PowerToys, Everything…) and schedules a daily `winget upgrade --all` |
| [`windows/tweaks.ps1`](windows/tweaks.ps1) | Privacy and quality-of-life tweaks: telemetry, advertising ID and activity history off, AutoPlay off, firewall on, Quad9 DNS, debloat, file extensions shown |
| [`nix/configuration.nix`](nix/configuration.nix) | NixOS with the default Cinnamon desktop, hardening and privacy settings, security tools and daily apps |
| [`zed/settings.json`](zed/settings.json) | Zed editor settings |
| [`.vscode/settings.json`](.vscode/settings.json) | VS Code settings |

## Windows

Read the scripts first: they install software and change system settings. Run
them in PowerShell opened as Administrator, from your own account.

```powershell
winget install --id Git.Git -e   # if you don't have Git yet, then reopen PowerShell
git clone https://github.com/dincertekin/dotfiles.git
cd dotfiles\windows
.\setup.ps1      # install apps
.\tweaks.ps1     # then sign out or reboot
```

If PowerShell refuses to run the scripts, allow local scripts for your user
first:

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

## NixOS

Needs NixOS 26.11 on a 64-bit Intel or AMD machine, and downloads about 7 GB.
Turn on disk encryption in the installer: the configuration cannot add it later.

Copy the configuration over your own, keeping your
`hardware-configuration.nix`, then rebuild. Before rebuilding, change these to
yours:

- `networking.hostName` and `time.timeZone`
- `users.users.dincertekin`: your username
- `system.stateVersion`: the value from your original `configuration.nix`

```bash
sudo cp /etc/nixos/configuration.nix /etc/nixos/configuration.nix.bak
sudo cp nix/configuration.nix /etc/nixos/configuration.nix
sudoedit /etc/nixos/configuration.nix
sudo nixos-rebuild switch
```

The configuration sets no password. If the user is new, run
`sudo passwd <username>` before you log out.

Good to know:

- All inbound connections are blocked. Open a port on the lab VPN interface to
  catch reverse shells; there is an example in the file.
- DNS is always encrypted, so some public Wi-Fi login pages will not open until
  you relax `DNSOverTLS`.
- Docker runs rootless: use it without `sudo`, with ports from 1024 up.
- `/etc/hosts` can be edited for lab machines, but a rebuild resets it.
- Run `wordlists` to find rockyou and SecLists.

Only use the security tools on systems you own or have permission to test.

## Editors

Copy the settings file to your editor's config folder:

| Editor | Windows | macOS | Linux |
|---|---|---|---|
| Zed | `%APPDATA%\Zed\settings.json` | `~/.config/zed/settings.json` | `~/.config/zed/settings.json` |
| VS Code | `%APPDATA%\Code\User\settings.json` | `~/Library/Application Support/Code/User/settings.json` | `~/.config/Code/User/settings.json` |

Zed installs its theme and icons by itself.

Both setups trust every folder you open without asking. To get the prompt back,
remove `trust_all_worktrees` (Zed) and `security.workspace.trust.enabled`
(VS Code).

## License

[MIT](LICENSE): take whatever is useful.
