#!/usr/bin/env bash

# Function to display error messages
error_message() {
    if command -v dialog &> /dev/null; then
        dialog --backtitle "Error" --msgbox "$1" 8 40
    else
        echo "Error: $1"
    fi
}

# Function to display informational messages
info_message() {
    if command -v dialog &> /dev/null; then
        dialog --backtitle "Information" --msgbox "$1" 8 40
    else
        echo "Info: $1"
    fi
}

## Update cache and install dialog (if not already present) ##
if ! command -v dialog &> /dev/null; then
    echo "Updating apt cache and installing 'dialog'..."
    sudo apt update && sudo apt install -y dialog || { echo "Failed to install 'dialog'. Exiting."; exit 1; }
fi

dialog --backtitle "Sway Debian Configuration" --infobox "Updating cache and upgrading system... Please wait." 5 60
sudo apt update && sudo apt upgrade -y || error_message "Cache update or system upgrade failed!"


# Initial general confirmation
dialog --backtitle "Sway Debian Configuration" \
       --yesno "This script will install the Sway environment and related packages. Do you want to continue?" 10 60
response=$?
if [ $response -ne 0 ]; then
    info_message "Installation cancelled by user."
    exit 0
fi

## Environment&Libraries ##
dialog --backtitle "Sway Debian Configuration" --infobox "Installing system dependencies..." 5 50
sudo apt install -y curl build-essential cmake cmake-extras meson ninja-build \
libxcb-util-dev libxkbcommon-dev bison libncurses-dev libelf-dev libcairo2-dev libpango1.0-dev \
libstartup-notification0-dev libdrm-common libwayland-cursor0 gettext flex kanshi || error_message "System dependencies installation failed!"

## Sway Wayland ##
dialog --backtitle "Sway Debian Configuration" --infobox "Installing Sway compositor..." 5 50
sudo apt install -y sway waybar swaylock swayidle swayimg swaybg  wdisplays wayland-protocols wayland-utils wlogout \
xdg-desktop-portal-wlr xdg-desktop-portal-dev wlr-randr libwayland-dev libpcre2-dev libjson-c-dev libwlroots-dev || error_message "Sway installation failed!"

## Multimedia ##
dialog --backtitle "Sway Debian Configuration" --infobox "Installing multimedia packages..." 5 50
sudo apt install -y mpv mpv-mpris pamixer ffmpeg imv ristretto pipewire pipewire-pulse \
pavucontrol pamixer wireplumber light \
libdrm-amdgpu1 libpng-dev libavutil-dev libavcodec-dev libavformat-dev || error_message "Multimedia packages installation failed!"

## Tools ##
dialog --backtitle "Sway Debian Configuration" --infobox "Installing essential tools..." 5 50
sudo apt install -y mtools tofi avahi-daemon nemo acpi ntfs-3g acpid gvfs cifs-utils grimshot upower network-manager \
efibootmgr libnotify-bin mako-notifier || error_message "Essential tools installation failed!"

sudo systemctl enable avahi-daemon
sudo systemctl enable acpid

## Printers and Bluetooth (optional with dialog) ##
dialog --backtitle "Sway Debian Configuration" \
       --checklist "Select optional components to install:" 15 60 2 \
       "Printers" "Support for printers (CUPS, scanner)" off \
       "Bluetooth" "Bluetooth support (bluez, blueman)" off 2> /tmp/dialog_choices.txt

choices=$(cat /tmp/dialog_choices.txt)
rm -f /tmp/dialog_choices.txt

if [[ " ${choices[@]} " =~ "Printers" ]]; then
    dialog --backtitle "Sway Debian Configuration" --infobox "Installing printer support..." 5 50
    sudo apt install -y cups system-config-printer simple-scan || error_message "Printer support installation failed!"
    sudo systemctl enable cups
fi

if [[ " ${choices[@]} " =~ "Bluetooth" ]]; then
    dialog --backtitle "Sway Debian Configuration" --infobox "Installing Bluetooth support..." 5 50
    sudo apt install -y bluez bluez-tools blueman || error_message "Bluetooth support installation failed!"
    sudo systemctl enable bluetooth
fi

## Fonts ##
dialog --backtitle "Sway Debian Configuration" --infobox "Installing fonts..." 5 50
sudo apt install -y fonts-recommended fonts-font-awesome fonts-terminus || error_message "Font installation failed!"

## Cleaning ##
dialog --backtitle "Sway Debian Configuration" --infobox "Cleaning system..." 5 50
sudo apt autoremove && sudo apt autoclean -y || error_message "System cleaning failed!"

# Prompt for reboot
dialog --backtitle "Sway Debian Configuration" \
       --yesno "Installation is complete. Do you want to reboot the system now?" 10 60
response=$?
if [ $response -eq 0 ]; then
    dialog --backtitle "Reboot" --infobox "Rebooting now..." 5 50
    sudo reboot
else
    info_message "Reboot cancelled. Please manually reboot your system to apply all changes."
fi
