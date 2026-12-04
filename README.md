# dotfiles without a single dot

A super lazy programmer's dotfiles, although it's more like a setup script for the Mac OS environment.

## Features

- Installs brew packages via `Brewfile`

- Downloads `zsh` and `prezto`

- Sets `.gitconfig` and `.gitignore_global`

- Creates `~/.ssh/config` and a Secure Enclave SSH key for GitHub

- Creates directories in `directories`

- Sets default apps for file types and URL schemes from `default-apps.yaml` (with [dutix](https://github.com/jackchuka/dutix))

## Get Started

One line, from a fresh Mac:

```sh
curl -fsSL https://raw.githubusercontent.com/jackchuka/dotfiles/master/bootstrap.sh | bash
```

It installs the Xcode Command Line Tools if `git` is missing, clones the repo into
`~/ghq/github.com/jackchuka/dotfiles` (re-running just pulls), and drops you into the
interactive installer.

To run everything without the menu:

```sh
curl -fsSL https://raw.githubusercontent.com/jackchuka/dotfiles/master/bootstrap.sh | bash -s -- all
```

Override the clone location with `DOTFILES_DIR=...`.

<details>
<summary>Manual</summary>

```sh
$ git clone https://github.com/jackchuka/dotfiles.git
$ cd dotfiles
$ make install
```

</details>

Config files are symlinked back to this checkout, so moving or renaming the
directory afterwards breaks them. Anything already at a target path is moved
aside to `<name>.backup` first.

### Available Commands

```
all                            Run all setup
help                           Show this help
install                        Run interactive installer
list                           List all options available
```

### Install Options

When you run `make install`, prompt will ask you to select what script to run.

#### xcode

Installs Xcode Command Line Tools

#### [brew](https://brew.sh/)

Installs brew itself and packages specified in `Brewfile`

#### ssh

Writes `~/.ssh/config` (post-quantum key exchange first, `StrictHostKeyChecking accept-new`, then `Include`s the synced config) and,
if missing, creates a non-exportable Secure Enclave key `~/.ssh/id_github` used for GitHub authentication and commit signing.
Register it on GitHub as both an authentication and a signing key (the script prints the `gh ssh-key add` commands).
Also links `bin/ssh-sk-keygen` -> `$HOME/.local/bin/ssh-sk-keygen`, the `gpg.ssh.program` that lets git sign with that key from any app.

#### directories

Creates directories in `directories` file

#### gitconfig

Creates symlinks to $HOME directory

- `gitconfig` -> `$HOME/.gitconfig`

- `gitignore_global` -> `$HOME/.gitignore_global`

#### gnupg

Writes `~/.gnupg/gpg-agent.conf` so commit signing uses `pinentry-mac` and the
passphrase is cached (tick "Save in Keychain" the first time you sign)

#### aerospace

Setups aerospace config symlinks

- `aerospace.toml` -> `$HOME/.config/aerospace/aerospace.toml`

#### [herdr](https://herdr.dev/)

Installs the Herdr app (into `~/Applications`) if missing and setups config symlinks (keybindings aligned with Superset)

- `herdr/keys.json` -> `$HOME/.config/herdr-app/keys.json`
- `herdr/settings.json` -> `$HOME/.config/herdr-app/settings.json`
- `herdr/mods/agent-top` -> `$HOME/.config/herdr-app/mods/agent-top` (⌘; jumps to the top agent in Priority order)

#### [mouseless](https://mouseless.click/)

Setups Mouseless config symlink (configs live in Dropbox so they sync across machines)

- `~/Dropbox/sync/mouseless-configs` -> `$HOME/Library/Application Support/Mouseless/configs`

#### [gh oss-watch](https://github.com/jackchuka/gh-oss-watch)

Setups `gh oss-watch` config symlink (watch list and last-seen cache live in
Dropbox so they sync across machines)

- `~/Dropbox/sync/gh-oss-watch` -> `$HOME/.gh-oss-watch`

#### [prezto](https://github.com/sorin-ionescu/prezto)

Downloads prezto and updates `zpreztorc`

Runcoms are symlinked from the clone, except `.zshrc` and `.zpreztorc`, which
are real files copied out of it. Tool installers append to `.zshrc`, and the
clone is third party — anything written there is unversioned and lost on update.

#### zsh

Install zsh and set default shell to zsh

Owns `$HOME/.zshrc`, loading prezto and then `myzshrc` from it

#### [abbr](https://github.com/olets/zsh-abbr)

Registers zsh-abbr abbreviations (git, kubectl, and friends)
