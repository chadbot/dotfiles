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

### Optional packages, Git signing, SSH, and VS Code

After checking out the dotfiles, preview the package groups and GitHub SSH setup:

```zsh
zsh -f ~/.config/install/extras.zsh --brew core --brew dev --brew apps --ssh-agent
```

Pick any groups you want and add `--apply` to install them. `core` includes tmux, iTerm2, Git, Git LFS, and command-line tools. `dev` adds GnuPG, VS Code, AWS CLI, and pipx. `apps` includes 1Password, browsers, and a few everyday apps. You can edit the lists in `.config/install/brew/` before applying. Homebrew Bundle skips routine upgrades in this mode.

**1Password SSH.** Sign in to the 1Password desktop app and turn on **Settings → Developer → Use the SSH agent**. `--apply --ssh-agent` creates the GitHub SSH entry on a fresh Mac. If you already have an SSH config, add this entry yourself, before any matching `Host *` block that sets `IdentityAgent`. The dotfiles already include the agent’s key-selection config at `~/.config/1Password/ssh/agent.toml`. [1Password SSH setup](https://www.1password.dev/ssh/get-started)

```sshconfig
Host github.com
  IdentityAgent "~/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"
```

Test with `ssh -T git@github.com`. To use the agent when pushing this repo, switch its remote from the installer’s HTTPS URL to SSH:

```zsh
dotfiles remote set-url origin git@github.com:chadbot/dotfiles.git
```

**Git signing.** Import your existing GPG signing key from your private backup. If you choose a new key, update `user.signingkey` in your local Git config and register the new public key with GitHub. Then run `zsh -f ~/.config/install/extras.zsh --apply --signing` to test a sample signature and enable signing if needed. If you use a different key, keep the local `.gitconfig` change out of unrelated commits.

**VS Code.** Enable **Settings Sync** on the old Mac and select the settings, keyboard shortcuts, snippets, and extensions you want. Open VS Code on the new Mac and enable sync using the same account. Review local paths in your settings and tasks before syncing. [VS Code Settings Sync](https://code.visualstudio.com/docs/configure/settings-sync)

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
