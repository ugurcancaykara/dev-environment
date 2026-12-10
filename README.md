# Development environment

My macOS setup, managed with [chezmoi](https://www.chezmoi.io): dotfiles, the Neovim and Rex configs, Homebrew packages, gcloud components and Oh My Zsh.

## What's inside

| Path | Goes to | Notes |
|---|---|---|
| `dot_config/nvim/` | `~/.config/nvim/` | Neovim config, based on Kickstart. `lazy-lock.json` is not tracked. |
| `dot_config/rex/` | `~/.config/rex/` | Rex terminal config, its plugin lockfile and `update.sh`. Its [README](dot_config/rex/README.md) lists the steps chezmoi can't do. `init.lua` is only created when missing, because leaf rewrites it. |
| `dot_zshrc` | `~/.zshrc` | Oh My Zsh, PATH, completions, direnv, nvm, powerlevel10k, and the fzf-tab, autosuggestions, syntax highlighting and you-should-use plugins from Homebrew |
| `dot_zshenv.tmpl` | `~/.zshenv` | XDG paths, EDITOR, FZF, less, and `AI_CLI` from `.chezmoidata.toml` |
| `dot_zprofile` | `~/.zprofile` | `brew shellenv` |
| `dot_gitconfig.tmpl` | `~/.gitconfig` | Name, email and signing key come from `chezmoi.toml`. Includes `~/.gitconfig.local` if it exists. |
| `dot_config/lazygit/config.yml` | `~/.config/lazygit/config.yml` | delta for diffs, and `C` to commit and to open pull requests with AI |
| `Brewfile` | not copied | 234 entries in groups: taps, formulas, casks, and the Go, npm, uv and cargo tools that have no formula |
| `run_once_before_install-oh-my-zsh.sh.tmpl` | once, before the dotfiles | Installs Oh My Zsh |
| `run_onchange_after_install-brew-packages.sh.tmpl` | after the dotfiles, and again when `Brewfile` changes | Installs Rust with rustup if it's missing, then runs `brew bundle` |
| `run_onchange_after_install-gcloud-components.sh.tmpl` | after brew, and again when its list changes | Installs 32 gcloud components (Kustomize, Skaffold, Minikube, the Cloud SQL and Cloud Run proxies, emulators, gke-gcloud-auth-plugin, kpt, kubectl-oidc, ...). `gcloud` itself is the `gcloud-cli` cask. |
| `run_onchange_after_install-other-tools.sh.tmpl` | last, until everything is installed | Claude Code, neorex and Peek (through `~/.config/rex/update.sh`). Skips what is already there. |
| `run_onchange_after_install-copilot.sh.tmpl` | after the dotfiles, when `ai_cli` is `copilot` | Installs Copilot CLI to `~/.local/bin`. Log in once with `copilot login`. |
| `.chezmoidata.toml` | template data | `ai_cli`: the AI CLI that `ai-commit` and `ai-pr` run, `claude` or `copilot` |
| `.chezmoi.toml.tmpl` | creates `~/.config/chezmoi/chezmoi.toml` | Asks for `name`, `email` and `signingkey` on a new machine. Also records where the repo is and turns off the diff pager, which would otherwise hold the keyboard during `chezmoi apply -v`. |
| `.chezmoiignore` | | Keeps `README.md` and `Brewfile` out of `~`, and keeps `chezmoi add` away from the files Rex, leaf and lazy.nvim write on each machine |

Not in the repo: `~/.ssh/config` and the private keys; `~/.gitignore`, the global excludes file that `.gitconfig` points to; and `~/.gitconfig.local`, for settings that only make sense on one machine, such as `insteadOf` rules that send some GitHub orgs over SSH.

## Setting up a new Mac

The files assume Apple Silicon, with Homebrew in `/opt/homebrew`. Expect 30 to 60 minutes, most of it Homebrew and gcloud downloads.

### Before you start

- An Apple Silicon Mac with macOS 26 or newer. The `container` formula needs macOS 26; nothing else in the Brewfile needs more than macOS 15.
- Xcode from the App Store. Install it first, since it's the biggest download, then accept its license with `sudo xcodebuild -license accept` or by opening Xcode once. Until you do, Homebrew stops with "You have not agreed to the Xcode license". `swiftlint` and `idb-companion` (Xcode 26 or newer) don't install without Xcode: `brew bundle` installs everything else, reports those two as failed, and the next `chezmoi apply` tries them again.
- The Command Line Tools. The Homebrew installer in step 1 installs them. After a macOS update, update them in System Settings > Software Update: Homebrew can't build anything from source with tools older than the macOS version.

### 1. Install Homebrew

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

Add Homebrew to `PATH` as the installer says (usually `echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile`) and open a new shell.

### 2. Install chezmoi and apply

```bash
brew install chezmoi
chezmoi init --apply ugurcancaykara/dev-environment
```

This clones the repo into `~/.local/share/chezmoi/` and asks for:

- your full name, for git commits
- your git email
- your GPG signing key ID, the 16-character ID from `gpg --list-secret-keys --keyid-format=long` (leave it empty if you don't sign commits)

The answers go to `~/.config/chezmoi/chezmoi.toml`. Then chezmoi installs Oh My Zsh, writes the dotfiles, installs Rust and runs `brew bundle`, installs the gcloud components, and last installs Claude Code, neorex and Peek. After those three questions it runs without stopping, except that `brew bundle` asks for your password when it installs or upgrades a cask that comes as a `.pkg` (Google Drive, Tailscale, the AWS Session Manager plugin). If `brew bundle` or a later script fails, the dotfiles are already in place: fix the problem and run `chezmoi apply -v` again. neorex and Peek need `gh auth login`; until then the script reports them as not installed, and the next apply tries again.

### 3. By hand

```bash
# SSH: restore ~/.ssh/config and ~/.ssh/id_* from your backup
mkdir -p ~/.ssh && chmod 700 ~/.ssh

# GPG key for signing commits
gpg --import /path/to/backup/private.key

# GitHub login, which neorex and Peek need
gh auth login
```

macOS settings and app logins are manual too. After `gh auth login`, run `chezmoi apply -v` once more to install neorex and Peek.

### 4. Check

```bash
exec zsh                                    # restart shell to load new ~/.zshrc
chezmoi doctor                              # 'ok' or 'info', and a warning that it can't read doppler's version
chezmoi status                              # empty; R next to other-tools means that script still has work to do
git --version && nvim --version | head -1   # core tools work
brew bundle check --no-upgrade --file="$(chezmoi source-path)/Brewfile"   # everything in the Brewfile is installed
gcloud --version | head -1                  # gcloud
```

## Using this repo on your own machine

It's my setup, so read it before you apply it.

- chezmoi writes `~/.zshrc`, `~/.zshenv`, `~/.zprofile`, `~/.gitconfig`, `~/.config/nvim` and `~/.config/rex`. It overwrites the files you have without asking. To look first, run `chezmoi init <repo url>` without `--apply` and read `chezmoi diff`.
- `brew bundle` installs all 234 entries and upgrades the packages you already have. Delete the lines you don't want from `Brewfile` first. Lines with `trusted:` make your Homebrew trust those third-party taps, formulas and casks. The gcloud script downloads 32 more components.
- `/opt/homebrew` is hard-coded, so the shell config breaks on an Intel Mac or Linux.
- The other-tools script exits with an error until Claude Code, neorex and Peek are all installed, so every `chezmoi apply` ends in an error if you don't want them. Take out the parts you don't need.
- `.gitconfig` turns on `pull.rebase`, forces HTTP/1.1 with a 500 MB `postBuffer`, and sets difftastic as the diff tool and git-lfs filters.
- `.zshrc` maps `gp` to `git pull` (Oh My Zsh's git plugin has it as `git push`). It also sets `BAT_THEME=tokyonight_night`, a theme that isn't in the repo, so bat warns until you install it or change the variable.
- `~/.p10k.zsh` isn't in the repo, so powerlevel10k opens its configuration wizard on the first shell.
- `lazy-lock.json` isn't tracked, so Neovim installs the newest version of every plugin.
- `~/.config/rex` only matters if you use Rex.

## Daily workflow

| Need | Command |
|---|---|
| Edit a managed dotfile | `chezmoi edit ~/.zshrc` |
| Edit and apply on save | `chezmoi edit --watch ~/.zshrc` |
| See what would change in `~/` | `chezmoi diff` |
| See one file | `chezmoi diff ~/.zshrc` |
| Apply | `chezmoi apply -v` |
| Apply one file | `chezmoi apply -v ~/.zshrc` |
| Apply over files you edited by hand (otherwise chezmoi stops and asks) | `chezmoi apply --force -v` |
| Apply without the run scripts | `chezmoi apply --exclude=scripts -v` |
| Pull from git and apply | `chezmoi update` |
| Open a shell in the source dir | `chezmoi cd` |
| Add a new dotfile | `chezmoi add ~/.newconfig` |
| Add a file as a template | `chezmoi add --template ~/.someconfig` |
| Stop managing a file | `chezmoi forget ~/.something` |
| List ignored files | `chezmoi ignored` |
| Show template data | `chezmoi data` |
| Recreate the local config | `chezmoi init` |
| Health check | `chezmoi doctor` |
| Dry run | add `--dry-run` (or `-n`) |

### Committing

`autoCommit` and `autoPush` are off, so commit and push by hand:

```bash
chezmoi cd                                  # land in the repo
git status
git add -A
git commit -m "feat: add ~/.tmux.conf"
git push
exit                                        # back to where you were
```

### Updating everything

Update macOS, Xcode and the Command Line Tools first. Homebrew expects them to be current, and anything it has to build from source fails when they're too old.

```bash
brew update && brew upgrade                                  # formulas and casks
gcloud components update                                     # brew upgrade skips gcloud-cli: it updates itself
brew bundle --file="$(chezmoi source-path)/Brewfile"         # also upgrades the go, npm, uv and cargo tools
~/.config/rex/update.sh --apply                              # neorex, Peek and the Rex plugins
```

Claude Code updates itself. `rustup update` updates Rust.

### Adding a tool

Add a line to the right group in `Brewfile`, with a short comment. Prefer a formula or cask, and fall back to the other kinds:

```ruby
brew "name"                          # a formula, or cask "name"
go "github.com/owner/repo/cmd/name"  # also npm "name", uv "name", cargo "name"
```

Commit and push. The next `chezmoi apply` on any machine sees that `Brewfile` changed and runs `brew bundle`. Edit the file by hand: `brew bundle dump --force` would drop the lines for packages this Mac doesn't have and for taps Homebrew doesn't trust.

### Adding a gcloud component

Add its ID to the `components=` list in `run_onchange_after_install-gcloud-components.sh.tmpl`. `gcloud components list` shows the IDs.

## Templates

Files ending in `.tmpl` are rendered with the values in `~/.config/chezmoi/chezmoi.toml`, which stays on the machine. `dot_gitconfig.tmpl` takes `name`, `email` and `signingkey` from there, so a work machine and a personal one can use different identities.

`.chezmoidata.toml` holds the values that come with the branch instead: `ai_cli` picks the AI CLI for `ai-commit` and `ai-pr`. Set to `copilot`, it goes to `AI_CLI` in `~/.zshenv` and `chezmoi apply` installs Copilot CLI.

`.chezmoi.toml.tmpl` writes that file on the first `chezmoi init`. It uses `promptStringOnce`, so a later `chezmoi init` only asks for values that are missing.

To add a value:

1. Ask for it in `.chezmoi.toml.tmpl`:
   ```
   {{- $my_new_secret := promptStringOnce . "my_new_secret" "My new secret" -}}
   [data]
       my_new_secret = {{ $my_new_secret | quote }}
   ```
2. Run `chezmoi init`. It asks only for the new value and rewrites `~/.config/chezmoi/chezmoi.toml`.
3. Use `{{ .my_new_secret }}` in a template, run `chezmoi apply` and commit. The value itself stays on the machine.

## Local config

`~/.config/chezmoi/chezmoi.toml` holds `data.name`, `data.email` and `data.signingkey`, `sourceDir`, `git.autoCommit = false`, `git.autoPush = false` and `diff.pager = ""`.

If you keep the repo somewhere other than `~/.local/share/chezmoi/`, run `chezmoi -S <path> init` once. The template writes that path to `sourceDir`, so the other commands find the repo without `-S`. Don't edit `chezmoi.toml` by hand: `chezmoi init` rewrites it from the template.

## Troubleshooting

### `chezmoi: warning: config file template has changed, run chezmoi init to regenerate config file`

`.chezmoi.toml.tmpl` changed since your last `chezmoi init`. Run `chezmoi init` (or `chezmoi update --init`): it rewrites `~/.config/chezmoi/chezmoi.toml` and asks only for values that are missing. Don't ignore it, because a template that reads a value the old file doesn't have fails.

### Apply takes a long time

The run scripts do most of the work: `brew bundle` (234 entries), the other tools and `gcloud components install` (32 components). Each can take minutes on a slow network. To apply only the dotfiles:

```bash
chezmoi apply --exclude=scripts -v
```

Run the scripts later, by hand.

### An install script failed

chezmoi only records a script that exits 0, so a failed one runs again on the next `chezmoi apply`. A `run_onchange_` script also runs again when its content changes. To run them again on this machine anyway:

```bash
chezmoi state delete-bucket --bucket=entryState    # run_onchange_ scripts (scriptState for run_once_)
chezmoi apply -v
```

### `chezmoi diff` shows changes I didn't make

The file in `~` no longer matches the repo. Pick one:

- `chezmoi apply` writes the repo version to `~`.
- `chezmoi add ~/.thefile` copies the home version into the repo.
- `chezmoi merge ~/.thefile` opens a three-way merge in vimdiff.

### Undoing a change

The source directory is a git repo. `git checkout -- <file>` restores the file there, and `chezmoi apply` writes it to `~`.

### Starting over

```bash
chezmoi purge                               # removes ~/.local/share/chezmoi and chezmoi config
# Then run step 2 of the new Mac setup again
```
