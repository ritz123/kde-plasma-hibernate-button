#!/bin/bash
#
# -kde-plasma-hibernate-button
# Install script for KDE Plasma Hibernate Button
#
# https://github.com/yourusername/kde-plasma-hibernate-button
#

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Detect user home
USER_HOME="${USER_HOME:-$HOME}"
BINARY_DIR="$USER_HOME/.local/bin"
APPS_DIR="$USER_HOME/.local/share/applications"
PLASMA_ICONS_DIR="$USER_HOME/.local/share/plasma_icons"
POLKIT_RULES_DIR="$USER_HOME/.config/polkit-1/rules.d"
PLASMA_CONFIG="$USER_HOME/.config/plasma-org.kde.plasma.desktop-appletsrc"

echo -e "${GREEN}=== KDE Plasma Hibernate Button Installer ===${NC}"
echo ""

# Check if KDE Plasma is installed
if ! command -v plasmashell &> /dev/null; then
    echo -e "${YELLOW}Warning: plasmashell not found. This script is designed for KDE Plasma.${NC}"
    read -p "Continue anyway? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Create directories
echo -e "${YELLOW}Creating directories...${NC}"
mkdir -p "$BINARY_DIR"
mkdir -p "$APPS_DIR"
mkdir -p "$PLASMA_ICONS_DIR"
mkdir -p "$POLKIT_RULES_DIR"

# Create hibernate script
echo -e "${YELLOW}Installing hibernate script...${NC}"
cat > "$BINARY_DIR/hibernate.sh" << EOF
#!/bin/bash
# Hibernate script for KDE Plasma panel button
# Uses KDE's Solid PowerManagement via D-Bus
qdbus org.kde.Solid.PowerManagement /org/kde/Solid/PowerManagement org.kde.Solid.PowerManagement.hibernate
EOF
chmod +x "$BINARY_DIR/hibernate.sh"

# Create desktop entry
echo -e "${YELLOW}Installing desktop entry...${NC}"
cat > "$APPS_DIR/hibernate.desktop" << EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=Hibernate
Comment=Hibernate the computer
Icon=system-hibernate
Exec=$BINARY_DIR/hibernate.sh
Terminal=false
Categories=System;
X-KDE-Username=all

[Desktop Action hibernate]
Name=Hibernate
Exec=$BINARY_DIR/hibernate.sh
EOF

# Create symlink for plasma_icons
echo -e "${YELLOW}Creating plasma icon symlink...${NC}"
ln -sf "$APPS_DIR/hibernate.desktop" "$PLASMA_ICONS_DIR/hibernate.desktop"

echo -e "${GREEN}Installed files:${NC}"
echo "  $BINARY_DIR/hibernate.sh"
echo "  $APPS_DIR/hibernate.desktop"
echo "  $PLASMA_ICONS_DIR/hibernate.desktop -> $APPS_DIR/hibernate.desktop"

# Function to add applet to plasma config
add_to_plasma_config() {
    local panel_id="$1"
    local next_applet_id
    
    # Find next available applet ID
    if [ -f "$PLASMA_CONFIG" ]; then
        next_applet_id=$(grep -oP 'Applets\]\K[0-9]+' "$PLASMA_CONFIG" 2>/dev/null | sort -n | tail -1)
        next_applet_id=$((next_applet_id + 1))
    else
        next_applet_id=234
    fi
    
    # Add new containment for hibernate button
    cat >> "$PLASMA_CONFIG" << EOF

[Containments][$panel_id][Applets][$next_applet_id]
immutability=1
plugin=org.kde.plasma.icon

[Containments][$panel_id][Applets][$next_applet_id][Configuration]
url=file:///$APPS_DIR/hibernate.desktop
EOF
    
    # Update AppletOrder if it exists
    if grep -q "AppletOrder=" "$PLASMA_CONFIG"; then
        sed -i "s/AppletOrder=.*$/AppletOrder=$(echo $(grep "AppletOrder=" "$PLASMA_CONFIG" | cut -d= -f2);$next_applet_id)/" "$PLASMA_CONFIG"
    fi
    
    echo -e "${GREEN}Added hibernate button as applet ID $next_applet_id${NC}"
    echo "$next_applet_id"
}

# Try to add to plasma config automatically
if [ -f "$PLASMA_CONFIG" ]; then
    echo -e "${YELLOW}Attempting to add hibernate button to your panel...${NC}"
    
    # Find main panel (the one with lock_logout)
    MAIN_PANEL=$(grep -B5 "plugin=org.kde.plasma.lock_logout" "$PLASMA_CONFIG" | grep "plugin=org.kde.panel" | head -1 | cut -d'[' -f2 | cut -d']' -f1)
    
    if [ -n "$MAIN_PANEL" ]; then
        add_to_plasma_config "$MAIN_PANEL"
        echo ""
        echo -e "${GREEN}Automatically added hibernate button to panel $MAIN_PANEL!${NC}"
    else
        echo -e "${YELLOW}Could not auto-detect main panel.${NC}"
        echo "You can manually add the widget:"
        echo "  1. Right-click your panel → Add Widgets"
        echo "  2. Add 'Icon' widget to your panel"
        echo "  3. Configure it to use: $APPS_DIR/hibernate.desktop"
    fi
else
    echo -e "${YELLOW}No existing plasma config found.${NC}"
    echo "After logging into KDE Plasma, you can add the widget manually:"
    echo "  1. Right-click your panel → Add Widgets"
    echo "  2. Add 'Icon' widget to your panel"
    echo "  3. Configure it to use: $APPS_DIR/hibernate.desktop"
fi

echo ""
echo -e "${GREEN}=== Installation Complete ===${NC}"
echo ""
echo "Next steps:"
echo "  1. Restart KDE Plasma: killall plasmashell && kstart5 plasmashell"
echo "  2. Or log out and log back in"
echo "  3. The hibernate button should appear on your panel"
echo ""
echo -e "${YELLOW}Note: Your system must support hibernation for this to work.${NC}"
echo "Test hibernation with: $BINARY_DIR/hibernate.sh"