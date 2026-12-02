#!/bin/zsh
setopt errexit pipefail

usage() {
    print 'Usage: zsh extras.zsh [--preview | --apply] [--brew core|dev|apps] [--ssh-agent] [--signing]'
    print 'Preview is the default. Repeat --brew to select multiple groups.'
}

fail() {
    print -u2 -r -- "$*"
    exit 1
}

mode=preview
selected_groups=()
configure_ssh=0
check_signing=0
while (( $# )); do
    case $1 in
        --preview) mode=preview ;;
        --apply) mode=apply ;;
        --brew)
            case ${2:-} in
                core|dev|apps) selected_groups+=("$2"); shift ;;
                *) fail 'Choose core, dev, or apps after --brew.' ;;
            esac ;;
        --ssh-agent) configure_ssh=1 ;;
        --signing) check_signing=1 ;;
        --help|-h) usage; exit 0 ;;
        *) fail "Unknown option: $1" ;;
    esac
    shift
done

if (( ! ${#selected_groups} && ! configure_ssh && ! check_signing )); then
    usage
    exit 0
fi

manifest_dir=${0:A:h}/brew
ssh_config="$HOME/.ssh/config"
ssh_entry='Host github.com
  IdentityAgent "~/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"'

if (( configure_ssh )); then
    if [[ -L "$HOME/.ssh" || -L "$ssh_config" ]]; then
        fail 'SSH config uses a symlink. Add the GitHub IdentityAgent entry manually.'
    elif [[ -e "$ssh_config" ]]; then
        if [[ -f "$ssh_config" ]] && cmp -s "$ssh_config" <(print -r -- "$ssh_entry"); then
            print 'The 1Password SSH entry for github.com is already in place.'
        else
            fail 'An existing ~/.ssh/config needs a manual merge. See the README for the entry.'
        fi
    elif [[ $mode == apply ]]; then
        (umask 077; mkdir -p "$HOME/.ssh"; setopt noclobber; print -r -- "$ssh_entry" > "$ssh_config")
        print 'Configured the 1Password SSH agent for github.com.'
    else
        print 'Would create ~/.ssh/config with the 1Password SSH agent for github.com.'
    fi
fi

for group in "${(@u)selected_groups}"; do
    manifest="$manifest_dir/$group.Brewfile"
    [[ -r "$manifest" ]] || fail "Missing Brewfile for $group."
    if [[ $mode == apply ]]; then
        command -v brew >/dev/null || fail 'Install Homebrew and add it to PATH first.'
        brew bundle install --no-upgrade --file="$manifest"
    else
        print -r -- "Homebrew group $group would install missing entries from:"
        cat "$manifest"
    fi
done

if (( check_signing )); then
    if [[ $mode == preview ]]; then
        print 'Would test the configured OpenPGP key with a sample signature and enable Git commit signing if needed.'
    else
        signing_format=$(git config --global --get gpg.format || true)
        [[ -z "$signing_format" || "$signing_format" == openpgp ]] || fail 'Git uses a different signing format. OpenPGP setup was skipped.'
        signing_key=$(git config --global --get user.signingkey) || fail 'Set user.signingkey in Git after restoring or creating your GPG key.'
        [[ -n "$signing_key" ]] || fail 'Set user.signingkey in Git after restoring or creating your GPG key.'
        gpg_program=$(git config --global --get gpg.openpgp.program || git config --global --get gpg.program || print gpg)
        command -v "$gpg_program" >/dev/null || fail 'Install GnuPG first, for example with --brew dev.'
        export GPG_TTY=${GPG_TTY:-$(tty 2>/dev/null || true)}
        if ! print 'Dotfiles Git signing check' | "$gpg_program" --local-user "$signing_key" --armor --detach-sign >/dev/null 2>&1; then
            fail 'The sample signature failed. Restore or unlock the configured GPG key, then retry.'
        fi
        if [[ $(git config --global --type=bool --get commit.gpgsign || true) != true ]]; then
            git config --global commit.gpgsign true
        fi
        print 'Git commit signing is enabled and the configured key signed a sample successfully.'
    fi
fi
