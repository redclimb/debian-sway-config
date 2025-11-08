#!/usr/bin/env bash

## Apply config ##
printf "\033[1;35m Apply config... \033[0m\n"
if [ ! -d $HOME/.config ]; then
    mkdir $HOME/.config
fi
cp -r config/* $HOME/.config/
cp -r backgrounds/ $HOME/.local/

mv $HOME/.bashrc $HOME/.bashrc.orig
cp files/bashrc.ans $HOME/.bashrc
cp files/fzf_bash.ans $HOME/.fzf_bash

## Create Git folder ##
xdg-user-dirs-update
mkdir $HOME/Git

## nwg-look Appearance ##
if command -v nwg-look &> /dev/null; then
    printf "\033[1;32m nwg-look is already installed. Skipping installation. \033[0m\n"
else
    printf "\033[1;35m Installing nwg-look... \033[0m\n"
    sudo apt install -y golang libgtk-3-dev libcairo2-dev libglib2.0-bin zip
    
    # Fetch the latest release URL from GitHub API
    latest_release_url=$(curl -s "https://api.github.com/repos/nwg-piotr/nwg-look/releases/latest" | grep "zipball_url" | awk -F '"' '{print $4}')
    
    if [ -z "$latest_release_url" ]; then
        printf "\033[1;31m Could not fetch the latest release of nwg-look. Exiting. \033[0m\n"
        exit 1
    fi
    
    cd /tmp
    wget -O nwg-look.zip "$latest_release_url"
    unzip nwg-look.zip
    
    # The unzipped directory name is not predictable, find it
    unzipped_dir=$(unzip -l nwg-look.zip | awk 'NR==4{print $4}' | sed 's|/||')
    
    cd "$unzipped_dir"
    make build
    sudo make install
    cd /tmp
    rm -rf "$unzipped_dir" nwg-look.zip
fi

sudo apt install -y yaru-theme-gtk yaru-theme-icon
