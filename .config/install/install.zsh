
# Move any existing dotfiles files into backup directory.
DATE=`date +"%Y%m%d"`
DOTFILES_DIR=$HOME/.dotfiles
BACKUP_DIR=$HOME/dotfiles_backup_$DATE

# Configure preferences while iTerm2 is closed so it loads them on launch.
if pgrep -u "$(id -u)" -x iTerm2 >/dev/null; then
    echo "Quit iTerm2 and run setup from macOS Terminal."
    return 1
fi

# Check if dotfiles folder already exists, and quit if it does.
if [ -d "$DOTFILES_DIR" ];
then
    echo ".dotfiles directory already exists. Rename or move directory and try again."
    return
fi 

if [ -d "$BACKUP_DIR" ];
then
    echo "Can't backup dotfiles. $BACKUP_DIR directory already exists." 
    echo "Rename or move this directory and try installing again."
    return
else
    mkdir $BACKUP_DIR
fi

# Clone bare repo.
git clone --bare https://github.com/chadbot/dotfiles.git $DOTFILES_DIR

# Copy existing files. Rsync preserves paths.
for file in $(git -C $DOTFILES_DIR ls-tree -r --full-name --name-only HEAD)
    do 
        if [ -f $file ];
            then
                echo "Backing up $file to $BACKUP_DIR"
                rsync -RW $file $BACKUP_DIR
                rm $file;
        fi
done

# Define dotfiles alias.
alias dotfiles="git --git-dir=$DOTFILES_DIR --work-tree=$HOME"

# Checkout files.
dotfiles checkout || return 1

# Set repo to ignore most files...
dotfiles config --local status.showUntrackedFiles no


# Install all four MesloLGS NF styles used by the iTerm2 profile.
install_meslo_fonts() {
    local fonts_dir="$HOME/Library/Fonts"
    local style filename encoded_filename
    mkdir -p "$fonts_dir" || return 1

    for style in Regular Bold Italic "Bold Italic"; do
        filename="MesloLGS NF ${style}.ttf"
        if [[ -s "$fonts_dir/$filename" ]]; then
            echo "Font already installed: $filename"
            continue
        fi
        encoded_filename="${filename// /%20}"
        echo "Installing $filename..."
        curl --fail --location --silent --show-error \
            --output "$fonts_dir/$filename.download" \
            "https://github.com/romkatv/powerlevel10k-media/raw/master/$encoded_filename" || return 1
        mv "$fonts_dir/$filename.download" "$fonts_dir/$filename" || return 1
    done
}

if ! install_meslo_fonts; then
    echo "MesloLGS NF installation failed. Check your connection and retry."
    return 1
fi

# Load the checked-out iTerm2 preferences on first launch.
defaults write com.googlecode.iterm2 PrefsCustomFolder -string "$HOME/.config/iterm2" &&
    defaults write com.googlecode.iterm2 LoadPrefsFromCustomFolder -bool true || {
        echo "Could not configure iTerm2 to load the dotfiles preferences."
        return 1
    }

echo "Dotfiles installed! Restart shell now to finish."
