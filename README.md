# 🐧 Debian Sway Config

[![Debian](https://img.shields.io/badge/Debian-A81D33?style=for-the-badge&logo=debian&logoColor=white)]()
[![Sway](https://img.shields.io/badge/Sway-5288D1?style=for-the-badge&logo=sway&logoColor=white)]()
[![Ansible](https://img.shields.io/badge/Ansible-EE0000?style=for-the-badge&logo=ansible&logoColor=white)]()

Welcome! This repository provides a set of scripts and Ansible playbooks to automate the installation and configuration of a minimal, easily-adaptable Sway environment on a fresh Debian system. 🚀

## ✨ Features

*   **⚡️ Automated Setup:** Quickly install Sway and its ecosystem.
*   **🔧 Customizable:** Easily extend the configuration with your own settings and packages.
*   **✌️ Two Ways to Play:** Choose between simple shell scripts or powerful Ansible playbooks.
*   **📦 Essential Packages:** Installs a curated list of useful tools and applications.

## ⚙️ Installation

First, clone this repository to your local machine:

```bash
git clone https://github.com/redclimb/debian-sway-config.git
cd debian-sway-config
chmod +x *.sh
```

## 🚀 Usage

You can choose one of two methods to apply the configuration.

### 1. Shell Scripts

This is the straightforward way. Just run the scripts in order.

```bash
# 1. Install Sway and the core environment
./sway.sh

# 2. Install basic settings and additional packages
./local.sh

# 3. Apply your personal customizations
./customization.sh
```

### 2. Ansible Playbooks

If you're familiar with Ansible, you can use the provided playbooks for a more declarative approach.

```bash
# Make sure you have ansible installed: sudo apt install ansible -y

# 1. Install Sway and the core environment
ansible-playbook --ask-become-pass -i localhost, -c local sway.yml

# 2. Install basic settings and additional packages
ansible-playbook --ask-become-pass -i localhost, -c local local.yml

# 3. Apply your personal customizations
ansible-playbook --ask-become-pass -i localhost, -c local customization.yml
```

## Important Note

📍 **Please be aware:** These configurations are pre-set for an **Italian keyboard layout and language**. You will need to modify the files in the `config/sway/` directory to match your own locale and keyboard settings.


![screenshot1](https://github.com/redclimb/debian-sway-config/assets/170079621/d5ad25b4-41ed-4e68-8e7f-30f6d0dcdc28)
