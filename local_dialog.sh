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
dialog --backtitle "Local Debian Configuration" --infobox "Updating cache and upgrading system... Please wait." 5 60
sudo apt update && sudo apt upgrade -y || error_message "Cache update or system upgrade failed!"

dialog --backtitle "Local Debian Configuration" --infobox "Ensuring 'dialog' tool is installed..." 5 60
sudo apt install -y dialog lsb-release || error_message "Failed to install 'dialog' or 'lsb-release' tools. Exiting."

# Initial general confirmation
dialog --backtitle "Local Debian Configuration" \
       --yesno "This script will perform local system configuration and install essential utilities. Do you want to continue?" 10 60
response=$?
if [ $response -ne 0 ]; then
    info_message "Local configuration cancelled by user."
    exit 0
fi

releasename=$(lsb_release -c | awk '{print $2}')

## Add repo backports ##
dialog --backtitle "Local Debian Configuration" \
       --yesno "Do you want to add Debian backports repository? This provides newer software versions." 10 60
response=$?
if [ $response -eq 0 ]; then
    dialog --backtitle "Local Debian Configuration" --infobox "Adding repo backports..." 5 50
    sudo cp /etc/apt/sources.list /etc/apt/sources.list.orig || error_message "Failed to backup sources.list!"
    echo "deb http://ftp.it.debian.org/debian/ ${releasename}-backports main contrib non-free non-free-firmware" | sudo tee -a /etc/apt/sources.list || error_message "Failed to add backports!"
    dialog --backtitle "Local Debian Configuration" --infobox "Backports added. Updating apt cache with new repositories." 5 60
    sudo apt update || error_message "Failed to update apt cache after adding backports!"
else
    info_message "Adding backports skipped."
fi


## Install essential packages ##
dialog --backtitle "Local Debian Configuration" --checklist \
       "Select essential package categories to install:" 18 70 3 \
       "Utilities" "Common system utilities (dstat, btop, firefox-esr, fzf, nmap, vim, mousepad, atril)" ON \
       "Backup" "Backup tools (dar, rclone)" ON \
       "Container" "Containerization tools (podman, podman-compose, distrobox)" ON \
       "Batcat" "Install bat (cat clone with syntax highlighting)" ON \
       2> /tmp/dialog_essential_choices.txt

essential_choices=$(cat /tmp/dialog_essential_choices.txt)
rm -f /tmp/dialog_essential_choices.txt

if [[ " ${essential_choices[@]} " =~ "Utilities" ]]; then
    dialog --backtitle "Local Debian Configuration" --infobox "Installing Utilities..." 5 50
    sudo apt install -y dstat btop firefox-esr fzf nmap vim mousepad atril || error_message "Utilities installation failed!"
fi

if [[ " ${essential_choices[@]} " =~ "Backup" ]]; then
    dialog --backtitle "Local Debian Configuration" --infobox "Installing Backup tools..." 5 50
    sudo apt install -y dar rclone || error_message "Backup tools installation failed!"
fi

if [[ " ${essential_choices[@]} " =~ "Container" ]]; then
    dialog --backtitle "Local Debian Configuration" --infobox "Installing Containerization tools..." 5 50
    sudo apt install -y podman podman-compose distrobox || error_message "Container tools installation failed!"
fi

if [[ " ${essential_choices[@]} " =~ "Batcat" ]]; then
    dialog --backtitle "Local Debian Configuration" --infobox "Installing Bat (batcat)..." 5 50
    sudo apt install -y bat || error_message "Bat installation failed!"
    if [ ! -d "$HOME/.local/bin" ]; then
        mkdir -p "$HOME/.local/bin"
    fi
    ln -sf /usr/bin/batcat "$HOME/.local/bin/bat" # Use -f for force, -s for symbolic
fi

## Additional packages ##
dialog --backtitle "Local Debian Configuration" --inputbox \
       "Enter additional packages you want to install (space separated, leave empty to skip):" 10 60 "" 2> /tmp/dialog_additional_packages.txt

packages_list=$(cat /tmp/dialog_additional_packages.txt)
rm -f /tmp/dialog_additional_packages.txt

if [ -n "$packages_list" ]; then
    dialog --backtitle "Local Debian Configuration" --infobox "Installing additional packages: $packages_list..." 5 50
    sudo apt install $packages_list -y || error_message "Additional packages installation failed!"
else
    info_message "No additional packages specified."
fi


## Configure journal service ##
dialog --backtitle "Local Debian Configuration" \
       --yesno "Do you want to configure journal service on tty8 (Ctrl+Alt+F8 for quick error overview)? Recommended." 10 60
response=$?
if [ $response -eq 0 ]; then
    dialog --backtitle "Local Debian Configuration" --infobox "Configuring journal service..." 5 50
cat << EOF_JOURNAL > "$HOME/journal-tty8.service"
[Unit]
Description=Journalctl on tty8

[Service]
ExecStart=/usr/bin/journalctl -f -p err
StandardOutput=tty
TTYPath=/dev/tty8
Restart=always

[Install]
WantedBy=multi-user.target
EOF_JOURNAL

    sudo mv "$HOME/journal-tty8.service" /etc/systemd/system/journal-tty8.service && sudo systemctl daemon-reload && sudo systemctl enable --now journal-tty8.service || error_message "Journal service configuration failed!"
else
    info_message "Journal service configuration skipped."
fi


#######################
### OPTIONAL PACKAGES
#######################
dialog --backtitle "Local Debian Configuration" --checklist \
       "Select optional tools to install:" 18 70 3 \
       "Rust" "Install Rust programming language toolchain" OFF \
       "Broot" "Install Broot file manager (requires build-essential and libxcb libs)" OFF \
       "Flatpak" "Install Flatpak and Flathub repository" OFF \
       "Superfile_FM" "Install Superfile File Manager (requires nerd-font)" OFF \
       2> /tmp/dialog_optional_choices.txt

optional_choices=$(cat /tmp/dialog_optional_choices.txt)
rm -f /tmp/dialog_optional_choices.txt

if [[ " ${optional_choices[@]} " =~ "Rust" ]]; then
    dialog --backtitle "Local Debian Configuration" --infobox "Installing Rust toolchain..." 5 50
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh || error_message "Rust installation failed!"
fi

if [[ " ${optional_choices[@]} " =~ "Broot" ]]; then
    dialog --backtitle "Local Debian Configuration" --infobox "Installing Broot File Manager dependencies..." 5 50
    sudo apt install -y build-essential libxcb1-dev libxcb-render0-dev libxcb-shape0-dev libxcb-xfixes0-dev || error_message "Broot dependencies installation failed!"
    dialog --backtitle "Local Debian Configuration" --infobox "Installing Broot File Manager..." 5 50
    curl -o "$HOME/broot" -L https://dystroy.org/broot/download/x86_64-linux/broot || error_message "Broot download failed!"
    sudo mv "$HOME/broot" /usr/local/bin || error_message "Failed to move Broot to /usr/local/bin!"
    sudo chmod +x /usr/local/bin/broot || error_message "Failed to make Broot executable!"
fi

if [[ " ${optional_choices[@]} " =~ "Flatpak" ]]; then
    dialog --backtitle "Local Debian Configuration" --infobox "Installing Flatpak..." 5 50
    sudo apt install -y flatpak || error_message "Flatpak installation failed!"
    dialog --backtitle "Local Debian Configuration" --infobox "Adding Flathub repository..." 5 50
    flatpak remote-add --if-not-exists --subset=verified flathub-verified https://flathub.org/repo/flathub.flatpakrepo || error_message "Flathub repository addition failed!"
fi

if [[ " ${optional_choices[@]} " =~ "Superfile_FM" ]]; then
    dialog --backtitle "Local Debian Configuration" --infobox "Installing Superfile FM (requires Nerd Font)..." 5 50
    bash -c "$(curl -sLo- https://superfile.netlify.app/install.sh)" || error_message "Superfile FM installation failed!"
fi

## Cleaning ##
dialog --backtitle "Local Debian Configuration" --infobox "Cleaning system..." 5 50
sudo apt autoremove && sudo apt autoclean -y || error_message "System cleaning failed!"

info_message "Local system configuration script completed."
