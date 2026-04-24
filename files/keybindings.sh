#!/usr/bin/env bash

# Configuration paths
SWAY_CONFIG="$HOME/.config/sway/config"
SWAY_CONFIG_D="$HOME/.config/sway/config.d"

# Colors
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m' # No Color

# Create a temporary file to collect bindings
TMP_FILE=$(mktemp)

# Generate Header with Figlet
figlet -f slant "Sway Bindings" > "$TMP_FILE"
echo -e "${YELLOW}==============================================================${NC}" >> "$TMP_FILE"
echo "" >> "$TMP_FILE"

# Function to extract and format bindings
extract_bindings() {
    local file=$1
    local title=$2
    if [ -e "$file" ]; then
        echo -e "${CYAN}--- $title ---${NC}" >> "$TMP_FILE"
        grep "^bindsym" "$file" | sed 's/bindsym //' | while read -r line; do
            # Highlight the key combination
            key=$(echo "$line" | awk '{print $1}')
            cmd=$(echo "$line" | cut -d' ' -f2-)
            echo -e "${GREEN}$key${NC} ${YELLOW}→${NC} $cmd" >> "$TMP_FILE"
        done
        echo "" >> "$TMP_FILE"
    fi
}

# Extract from main config
extract_bindings "$SWAY_CONFIG" "Main Configuration"

# Extract from included configs
if [ -d "$SWAY_CONFIG_D" ]; then
    for f in "$SWAY_CONFIG_D"/*; do
        [ -e "$f" ] && extract_bindings "$f" "Included: $(basename "$f")"
    done
fi

# Show the results using less (supporting ANSI colors)
less -R "$TMP_FILE"

# Cleanup
rm "$TMP_FILE"
