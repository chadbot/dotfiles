# Dotfiles

My basic configuration files. Nothing fancy, but it's convenient.

## Getting started on a new machine

### Run the installer on a new Mac

1. Install [Homebrew](https://brew.sh/) and follow its instructions to add `brew` to your shell. In macOS Terminal, run:

   ```zsh
   brew install tmux
   brew install --cask iterm2
   ```

2. Keep iTerm2 closed and run the installer from your home directory using macOS Terminal. The repo is public, so this step needs no GitHub login.

   ```zsh
   cd "$HOME" &&
     dotfiles_installer=$(mktemp -t dotfiles-install) &&
     curl -fsSL https://raw.githubusercontent.com/chadbot/dotfiles/main/.config/install/install.zsh \
       -o "$dotfiles_installer" &&
     /bin/zsh "$dotfiles_installer"
   ```

   The installer clones the repo, backs up existing dotfiles, checks out the tracked files, installs MesloLGS NF, and points iTerm2 at `~/.config/iterm2`.

3. Open iTerm2, then run `tmux`. A new tmux server reads `~/.tmux.conf` automatically.

### The slightly more manual way

The step-by-step method is also pretty straightforward:

1. Clone the bare repo to the local machine:

```bash
git clone --bare https://github.com/chadbot/dotfiles.git $HOME/.dotfiles
```

2. Define a `dotfiles` command to easily work with the repo:

```bash
alias dotfiles="git --git-dir=$HOME/.dotfiles/ --work-tree=$HOME"
````

1. Checkout the files. Note that this step may fail if files already exist. In that case, just move or rename existing files and retry.

```bash
dotfiles checkout
````

4. Configure the local dotfiles repo to ignore untracked files:

```bash
dotfiles config --local status.showUntrackedFiles no
```

That's it. Next time you open a ZSH prompt, it should download ZIM and configure everything automatically.

### iTerm2 settings after a manual checkout

iTerm2 settings are tracked as the subset it exports to a custom folder. After a manual checkout, open iTerm2 → Settings → General → Settings, enable **Load settings from a custom folder or URL**, and point it at `~/.config/iterm2`. Restart iTerm2 to load the tracked settings.

## Updating or adding files

Use the `dotfiles` command to add files, commit, and push changes to the repo. For example:

```bash
dotfiles add .zprofile
dofiles commit -m "Added .zprofile."
dotfiles push
```

Pretty simple, really.
