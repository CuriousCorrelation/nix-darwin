# Personal Nix Darwin Configuration

![Firefox-Neofetch-Alacritty](screenshots/firefox-neofetch-alacritty.png)

My declarative way to manage  macOS system configuration, including packages, system settings, and development environment using [nix-darwin](https://github.com/nix-darwin/nix-darwin) and [Lix](https://lix.systems).

## Why?

While this configuration supports both Nix and Homebrew, I recommend using Nix as your primary package manager for a bunch of reasons:

### Reproducibility
- Ever had to set up a new machine and thought, "this will take days"? Not anymore!
- No more scattered dotfiles or "what did I install again?" moments.
- If you work on developing cross-platform apps, sometimes you need to nuke your system 🥲 this way, you can get it back up and running in a blink.

### Declarative Configuration
- Your entire system setup is in code—like Infrastructure as Code, but for your PC.
- That moment when an update breaks everything? Roll back instantly, just `git reset` to go back in time!
- Share your setup with your team without writing a 50-page wiki document.

### Isolation
- Need Python 2.7 for that legacy project but Python 3.11 for the new stuff? No problem!
    - Though maybe it's time to rewrite it in Rust? 🦀
- No more "but it works in development" when your local Node version is different from production.
    - Though maybe it's time to rewrite it in Rust? 🦀
- Each project gets its own little world with exactly what it needs.

### Collaboration
- Share your setup with your team without writing a 50-page wiki document.

This still supports Homebrew, although it's mainly a fallback, use it only for:
- Apps that just won't play nice with Nix
- Apps not available in Nix (rare but happens)
- Apps that require system integration that Nix can't provide
- System stuff that needs special macOS permissions
- When you absolutely need that one app that's only on the Mac App Store

## Installation

```bash
curl -sSfL https://raw.githubusercontent.com/CuriousCorrelation/nix-darwin/main/install.sh | sh
```

The script asks for your Git name and email, and optionally a personal and a
work GitHub account. It writes them to `~/.config/git/identity` and
`~/.config/gh-allow/accounts.nix`, outside this repo, installs Lix if Nix is
missing, checks this repo out in `~/.config`, and builds. Files already
in `~/.config` stay, and the checkout stops if one would be overwritten.

The build reads your username, so it takes `--impure`. After the first build,
`rebuild` is short for:

```bash
sudo darwin-rebuild switch --impure --flake ~/.config#default
```

> [!NOTE]
> The first build might take some time as it downloads and builds all required packages.

## Flake Structure
This configuration uses several flake inputs:
- `nixpkgs`: The main Nix packages repository
- `app-nixpkgs`: The newer Nixpkgs pin for Firefox, Chrome, Slack, ChatGPT, Claude and WezTerm
- `nix-darwin`: For macOS system configuration
- `home-manager`: For user environment management
- `stable`: Stable NixOS channel for certain packages
- And various utilities like `flake-utils` and `treefmt-nix`

## Configuration Structure

`modules/darwin/` holds the nix-darwin modules and `modules/home-manager/` the Home Manager ones, one file per program or system area. Each folder's `default.nix` lists its imports and nothing else, so a new program is a new file and a line there.

* [flake.nix](https://github.com/CuriousCorrelation/nix-darwin/blob/main/flake.nix) - Flake inputs and the `default` configuration

### Darwin
* [apps.nix](https://github.com/CuriousCorrelation/nix-darwin/blob/main/modules/darwin/apps.nix) - macOS apps installed with Nix
* [aqua.nix](https://github.com/CuriousCorrelation/nix-darwin/blob/main/modules/darwin/aqua.nix) - Window manager settings (yabai + skhd)
* [brew.nix](https://github.com/CuriousCorrelation/nix-darwin/blob/main/modules/darwin/brew.nix) - Homebrew configuration
* [core.nix](https://github.com/CuriousCorrelation/nix-darwin/blob/main/modules/darwin/core.nix) - Core system settings
* [home-manager.nix](https://github.com/CuriousCorrelation/nix-darwin/blob/main/modules/darwin/home-manager.nix) - Home Manager setup
* [nix.nix](https://github.com/CuriousCorrelation/nix-darwin/blob/main/modules/darwin/nix.nix) - Nix and nixpkgs settings
* [packages.nix](https://github.com/CuriousCorrelation/nix-darwin/blob/main/modules/darwin/packages.nix) - System packages
* [preferences.nix](https://github.com/CuriousCorrelation/nix-darwin/blob/main/modules/darwin/preferences.nix) - macOS system preferences
* [shell.nix](https://github.com/CuriousCorrelation/nix-darwin/blob/main/modules/darwin/shell.nix) - Login shells
* [user.nix](https://github.com/CuriousCorrelation/nix-darwin/blob/main/modules/darwin/user.nix) - Primary user

### Home Manager
* [alacritty.nix](https://github.com/CuriousCorrelation/nix-darwin/blob/main/modules/home-manager/alacritty.nix) - Terminal emulator config
* [bat.nix](https://github.com/CuriousCorrelation/nix-darwin/blob/main/modules/home-manager/bat.nix) - bat (cat alternative) config
* [emacs.nix](https://github.com/CuriousCorrelation/nix-darwin/blob/main/modules/home-manager/emacs.nix) - Doom Emacs config
* [fzf.nix](https://github.com/CuriousCorrelation/nix-darwin/blob/main/modules/home-manager/fzf.nix) - Fuzzy finder config
* [git.nix](https://github.com/CuriousCorrelation/nix-darwin/blob/main/modules/home-manager/git.nix) - Git configuration and GitHub accounts
* [home.nix](https://github.com/CuriousCorrelation/nix-darwin/blob/main/modules/home-manager/home.nix) - Session variables and paths
* [packages.nix](https://github.com/CuriousCorrelation/nix-darwin/blob/main/modules/home-manager/packages.nix) - User packages
* [ssh.nix](https://github.com/CuriousCorrelation/nix-darwin/blob/main/modules/home-manager/ssh.nix) - SSH configuration
* [wezterm.nix](https://github.com/CuriousCorrelation/nix-darwin/blob/main/modules/home-manager/wezterm.nix) - WezTerm config
* [zsh.nix](https://github.com/CuriousCorrelation/nix-darwin/blob/main/modules/home-manager/zsh.nix) - Shell configuration

## Usage

### Adding New Packages

Firefox, Chrome, Slack, ChatGPT and Claude are in `modules/darwin/apps.nix`, Homebrew casks
in `modules/darwin/brew.nix` and user packages in
`modules/home-manager/packages.nix`. `rebuild` applies a change.

### Updating System
To update all packages and apply changes:
```bash
nix flake update  # Updates all flake inputs
sudo darwin-rebuild switch --impure --flake .#default
```

> [!TIP]
> You can update specific inputs using `nix flake update home-manager` for example.

### Troubleshooting
If you encounter issues:
1. Check system logs: `tail -f /var/log/system.log`
2. Check nix logs: `tail -f /nix/var/log/nix/daemon.log`
3. Verbose output: `sudo darwin-rebuild switch --impure --flake .#default --show-trace -v`

> [!TIP]
> If the build says the username is unknown, add `--impure`.

## Uninstalling

> [!IMPORTANT]
> Make sure to uninstall in the correct order to avoid system issues.

1. First uninstall nix-darwin:
```bash
sudo nix run nix-darwin/master#darwin-uninstaller
```

2. Then uninstall Lix:
```bash
/nix/lix-installer uninstall
```

## Inspiration
- https://github.com/kclejeune/system
- https://github.com/MatthiasBenaets/nix-config
- https://github.com/i077/system


## Resources
- [Nix Manual](https://nixos.org/manual/nix/stable/)
- [nix-darwin Manual](https://daiderd.com/nix-darwin/manual/index.html)
- [Home Manager Manual](https://nix-community.github.io/home-manager/)
- [Nix Darwin Options](https://mynixos.com/nix-darwin/options)
- [Nix Flakes](https://nixos.wiki/wiki/Flakes)
