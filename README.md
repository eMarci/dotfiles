# `dotfiles`

My personal `dotfiles` repository, managed by [chezmoi](https://github.com/twpayne/chezmoi).

> Use this repo as-is at your own risk. If you want to fork and customize it, you're more than welcome to do so!

## Philosophy

I've always found it annoying to have to manage configuration, scripts and tooling across multiple systems, or to have to set up a dev environment at a new job from scratch.
This repository's goal is to make that as seamless as possible.
For convenience, I wanted to use one single package manager that is portable across different systems.

Supporting every single system and CPU architecture is impossible, so this repo focuses on a specific subset. It is possible that this repo will work on other systems, but unless explicitly declared here, it is not guaranteed.

List of currently supported systems:

- Ubuntu (22.04+), x86 and ARM
- Debian

Since most work laptops today run Windows, this repo also aims to support WSL, though WSL-specific features and configuration is optional and can be opted out of during `chemzoi init`.

I decided to use `mise` as the package manager for my tooling. It provides a single, stable interface to installing all of my tools and configuration.

Dotfile management is done by `chezmoi`.

Since most of this configuration is self-documenting (or comments are included), I will not duplicate shell alias or task descriptions in this file.

## Tools

The current list of included apps (and relevant plugins) are as follows:

- [sharkdp/bat](https://github.com/sharkdp/bat)
- [eza-community/eza](https://github.com/eza-community/eza)
- [sharkdp/fd](https://github.com/sharkdp/fd)
- [junegunn/fzf](https://github.com/junegunn/fzf)
- [(GitHub) cli/cli](https://github.com/cli/cli)
  - [dlvhdr/gh-dash](https://github.com/dlvhdr/gh-dash)
- [danielrobbins/keychain](https://github.com/danielrobbins/keychain)
- [jarun/nnn](https://github.com/jarun/nnn)
- [jqlang/jq](https://github.com/jqlang/jq)
- [jesseduffield/lazydocker](https://github.com/jesseduffield/lazydocker)
- [BurntSushi/ripgrep](https://github.com/BurntSushi/ripgrep)
- [koalaman/shellcheck](https://github.com/koalaman/shellcheck)
- [mvdan/sh (shfmt)](https://github.com/mvdan/sh)
- [starship/starship](https://github.com/starship/starship)
- [tmux/tmux](https://github.com/tmux/tmux)
  - [tmux-plugins/tpm](https://github.com/tmux-plugins/tpm)
  - [tmux-plugins/tmux-sensible](https://github.com/tmux-plugins/tmux-sensible)
  - [nordtheme/tmux](https://github.com/nordtheme/tmux)
- [mikefarah/yq](https://github.com/mikefarah/yq)
- [junegunn/vim-plug](https://junegunn/vim-plug)
  - [nordtheme/vim](https://github.com/nordtheme/vim)
  - [vim-airline/vim-airline](https://github.com/vim-airline/vim-airline)

`mise` is configured to install new tools to `~/.config/mise/config.local.toml` by default, see `dot_config/mise/config.toml`. This is configured so that you can install your own tools locally, without polluting the dotfiles repository. If you want to install something to the global config, you can run `mise use --path <global-config-file> ...`, then save your changes using `chezmoi re-add ~/.config/mise/`.

## Theme

I went with [Nord](https://www.nordtheme.com/) because I prefer a smooth, pastel blue color palette in general.
Most programs in this repository are configured to follow the Nord color palette, including `man`, `tmux`, `vim`, `fzf`, etc.

Proper color mapping also requires that your terminal application has Nord set as its theme. Some apps such as `vim` will work
with any terminal theme, but `tmux` specifically needs the terminal to use the Nord theme for the colors to be mapped correctly.

In the case of [Windows Terminal](https://github.com/microsoft/terminal) (as of version [1.24.10921.0](https://github.com/microsoft/terminal/releases/tag/v1.24.10921.0))
there is no built-in Nord theme, so as an alternative, use [this](https://github.com/thismat/nord-windows-terminal) repository.

## Installation

The install scripts don't rely on any package manager, but they do rely on other tools, listed below:

- curl
- sh
- git
- bash
- vim (since we're not installing it manually, it is expected to be installed on the system)

In the case of minimized environments, such as a container, you will probably need to install some of these via a package manager.

### Installer script

```bash
curl -L https://raw.githubusercontent.com/eMarci/dotfiles/refs/heads/main/install.sh | bash && exec bash
```

To checkout a specific branch right away, e.g. `feat/my-branch`:

```bash
curl -L https://raw.githubusercontent.com/eMarci/dotfiles/refs/heads/main/install.sh | bash -s -- "feat/my-branch" && exec bash
```

## Caveats

GitHub CLI unfortunately only allows interactive login without an access token.
During interactive login, you may provide an access token or choose the browser login.
Only after authentication succeeds can we install extensions, such as `gh-dash`.
This authentication flow is managed in the `.bashrc` file, not by `chezmoi`.
