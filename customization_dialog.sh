#!/usr/bin/env bash

# Function to display error messages
error_message() {
    dialog --backtitle "Error" --msgbox "$1" 8 40
}

# Function to display informational messages
info_message() {
    dialog --backtitle "Information" --msgbox "$1" 8 40
}

## Update cache and install dialog (if not already present) ##
dialog --backtitle "System Customization" --infobox "Updating cache and upgrading system... Please wait." 5 60
sudo apt update && sudo apt upgrade -y || error_message "Cache update or system upgrade failed!"

dialog --backtitle "System Customization" --infobox "Ensuring 'dialog' tool is installed..." 5 60
sudo apt install -y dialog || error_message "Failed to install 'dialog' tool. Exiting."

# Initial general confirmation
dialog --backtitle "System Customization" \
       --yesno "This script will apply personal configurations and install customization tools. Do you want to continue?" 10 60
response=$?
if [ $response -ne 0 ]; then
    info_message "Customization cancelled by user."
    exit 0
fi

## Apply config ##
dialog --backtitle "System Customization" \
       --yesno "Do you want to apply default configurations (dotfiles and backgrounds)? This will copy files to your home directory." 10 60
response=$?
if [ $response -eq 0 ]; then
    dialog --backtitle "System Customization" --infobox "Applying configurations..." 5 50
    if [ ! -d "$HOME/.config" ]; then
        mkdir -p "$HOME/.config" || error_message "Failed to create ~/.config directory!"
    fi
    cp -r config/* "$HOME/.config/" || error_message "Failed to copy config files!"
    cp -r backgrounds/ "$HOME/.local/" || error_message "Failed to copy backgrounds!"

    mv "$HOME/.bashrc" "$HOME/.bashrc.orig" 2>/dev/null # Move old .bashrc, suppress error if not exists
    cp files/bashrc.ans "$HOME/.bashrc" || error_message "Failed to copy .bashrc!"
    cp files/fzf_bash.ans "$HOME/.fzf_bash" || error_message "Failed to copy .fzf_bash!"
else
    info_message "Applying configurations skipped."
fi


## Create Git folder ##
dialog --backtitle "System Customization" \
       --yesno "Do you want to ensure the '$HOME/Git' folder exists? (Recommended for Git projects)" 10 60
response=$?
if [ $response -eq 0 ]; then
    dialog --backtitle "System Customization" --infobox "Ensuring Git folder exists..." 5 50
    xdg-user-dirs-update # Ensure XDG user directories are up-to-date
    mkdir -p "$HOME/Git" || error_message "Failed to create ~/Git directory!"
else
    info_message "Creating Git folder skipped."
fi


## nwg-look Appearance ##
dialog --backtitle "System Customization" \
       --yesno "Do you want to install 'nwg-look' for GTK theme management?" 10 60
response=$?
if [ $response -eq 0 ]; then
    if command -v nwg-look &> /dev/null; then
        info_message "nwg-look is already installed. Skipping installation."
    else
        dialog --backtitle "System Customization" --infobox "Installing nwg-look dependencies..." 5 50
        sudo apt install -y golang libgtk-3-dev libcairo2-dev libglib2.0-bin zip || error_message "nwg-look dependencies installation failed!"
        
        dialog --backtitle "System Customization" --infobox "Fetching latest nwg-look release..." 5 50
        latest_release_url=$(curl -s "https://api.github.com/repos/nwg-piotr/nwg-look/releases/latest" | grep "zipball_url" | awk -F '"' '{print $4}')
        
        if [ -z "$latest_release_url" ]; then
            error_message "Could not fetch the latest release of nwg-look. Skipping installation."
        else
            cd /tmp || error_message "Failed to change directory to /tmp!"
            wget -O nwg-look.zip "$latest_release_url" || error_message "Failed to download nwg-look!"
            unzip nwg-look.zip || error_message "Failed to unzip nwg-look!"
            
            # The unzipped directory name is not predictable, find it
            unzipped_dir=$(unzip -l nwg-look.zip | awk 'NR==4{print $4}' | sed 's|/||')
            
            if [ -d "$unzipped_dir" ]; then
                cd "$unzipped_dir" || error_message "Failed to change directory to unzipped nwg-look folder!"
                dialog --backtitle "System Customization" --infobox "Building nwg-look..." 5 50
                make build || error_message "Failed to build nwg-look!"
                dialog --backtitle "System Customization" --infobox "Installing nwg-look..." 5 50
                sudo make install || error_message "Failed to install nwg-look!"
                cd /tmp
                rm -rf "$unzipped_dir" nwg-look.zip || error_message "Failed to clean up nwg-look temporary files!"
            else
                error_message "Unzipped nwg-look directory not found. Skipping installation."
            fi
        fi
    fi
else
    info_message "nwg-look installation skipped."
fi

dialog --backtitle "System Customization" --infobox "Installing Yaru GTK/Icon themes..." 5 50
sudo apt install -y yaru-theme-gtk yaru-theme-icon || error_message "Yaru themes installation failed!"

info_message "System customization script completed."
