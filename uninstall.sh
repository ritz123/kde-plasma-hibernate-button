#!/bin/bash
#
# -kde-plasma-hibernate-button
# Uninstall script for KDE Plasma Hibernate Button
#
# https://github.com/yourusername/kde-plasma-hibernate-button
#

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Detect user home
USER_HOME="${USER_HOME:-$HOME}"
BINARY_DIR="$USER_HOME/.local/bin"
APPS_DIR="$USER_HOME/.local/share/applications"
PLASMA_ICONS_DIR="$USER_HOME/.local/share/plasma_icons"
POLKIT_RULES_DIR="$USER_HOME/.config/polkit-1/rules.d"
PLASMA_CONFIG="$USER_HOME/.config/plasma-org.kde.plasma.desktop-appletsrc"

echo -e "${GREEN}=== KDE Plasma Hibernate Button Uninstaller ===${NC}"
echo ""

# Ask for confirmation
read -p "This will remove the hibernate button from your system. Continue? (y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Cancelled."
    exit 0
fi

# Remove files
echo -e "${YELLOW}Removing files...${NC}"

rm -f "$BINARY_DIR/hibernate.sh"
echo "  Removed: $BINARY_DIR/hibernate.sh"

rm -f "$APPS_DIR/hibernate.desktop"
echo "  Removed: $APPS_DIR/hibernate.desktop"

rm -f "$PLASMA_ICONS_DIR/hibernate.desktop"
echo "  Removed: $PLASMA_ICONS_DIR/hibernate.desktop"

rm -f "$POLKIT_RULES_DIR/45-hibernate.rules"
echo "  Removed: $POLKIT_RULES_DIR/45-hibernate.rules"

# Remove from plasma config
if [ -f "$PLASMA_CONFIG" ]; then
    # Find hibernate applet IDs
    HIBERNATE_IDS=$(grep -oP '(?<=Applets\[)[0-9]+(?=\]\nplugin=org\.kde\.plasma\.icon\n.*\nurl=file:///.*hibernate\.desktop)' "$PLASMA_CONFIG" 2>/dev/null || true)
    
    if [ -n "$HIBERNATE_IDS" ]; then
        for ID in $HIBERNATE_IDS; do
            # Remove the applet section
            sed -i "/\[Containments\]\[.*\]\[Applets\]\[$ID\]/,/^\[Containments/{s/.*//;}" "$PLASMA_CONFIG"
            sed -i "/url=file:\/\/.*hibernate\.desktop/d" "$PLASMA_CONFIG"
        done
        echo -e "${GREEN}  Removed hibernate applet from plasma config${NC}"
    else
        # Try to remove any remaining hibernate entries
        if grep -q "hibernate" "$PLASMA_CONFIG"; then
            echo -e "${YELLOW}  Manual cleanup may be required for plasma config${NC}"
            echo "  Please manually remove any hibernate entries from:"
            echo "  $PLASMA_CONFIG"
        fi
    fi
fi

echo ""
echo -e "${GREEN}=== Uninstallation Complete ===${NC}"
echo ""
echo "You may need to restart KDE Plasma for changes to take effect:"
echo "  killall plasmashell && kstart5 plasmashell"