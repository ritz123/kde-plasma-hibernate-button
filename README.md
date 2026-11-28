# KDE Plasma Hibernate Button ⚡

A simple script to add a hibernate button to your KDE Plasma desktop panel for quick system hibernation.

[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-Linux-brightgreen.svg)](https://linux.org)
[![Desktop](https://img.shields.io/badge/desktop-KDE%20Plasma-0099e5.svg)](https://kde.org)

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [Usage](#usage)
- [Configuration](#configuration)
- [Troubleshooting](#troubleshooting)
- [Uninstall](#uninstall)
- [Contributing](#contributing)
- [License](#license)

## Overview

Hibernate suspends your system and saves its current state to disk, allowing you to completely power down while preserving your work. This project adds a convenient button to your KDE Plasma panel for one-click hibernation.

## Features

- ✅ One-click hibernate button on your panel
- ✅ Password-less hibernation (optional)
- ✅ No additional software dependencies
- ✅ Works with KDE Plasma 5 and 6
- ✅ Auto-detection of your panel configuration
- ✅ Proper systemd integration

## Prerequisites

Before starting, ensure your system supports hibernation:

```bash
# Check if hibernate is available
systemctl hibernate --dry-run

# Check hibernation states
cat /sys/power/state
# Should show: freeze standby mem disk
```

## Installation

### Quick Install (Recommended)

```bash
# Clone the repository
git clone https://github.com/yourusername/kde-plasma-hibernate-button.git
cd kde-plasma-hibernate-button

# Run the installer
chmod +x install.sh
./install.sh
```

### Manual Install

1. **Create the hibernate script:**

```bash
mkdir -p ~/.local/bin

cat > ~/.local/bin/hibernate.sh << 'EOF'
#!/bin/bash
qdbus org.kde.Solid.PowerManagement /org/kde/Solid/PowerManagement org.kde.Solid.PowerManagement.hibernate
EOF

chmod +x ~/.local/bin/hibernate.sh
```

2. **Create the desktop entry:**

```bash
mkdir -p ~/.local/share/applications

cat > ~/.local/share/applications/hibernate.desktop << 'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=Hibernate
Comment=Hibernate the computer
Icon=system-hibernate
Exec=/home/$(whoami)/.local/bin/hibernate.sh
Terminal=false
Categories=System;
X-KDE-Username=all

[Desktop Action hibernate]
Name=Hibernate
Exec=/home/$(whoami)/.local/bin/hibernate.sh
EOF
```

3. **Add to panel:**

- Right-click your KDE Plasma panel
- Select **Add Widgets** → **Icon** → Add to panel
- Right-click the icon → **Configure**
- Set **Command** to: `/home/$(whoami)/.local/bin/hibernate.sh`

## Usage

Simply click the hibernate button on your panel to suspend your system.

### Test hibernation

```bash
/home/$(whoami)/.local/bin/hibernate.sh
```

## Configuration

### Password-less Hibernate (Optional)

To hibernate without authentication prompts:

```bash
mkdir -p ~/.config/polkit-1/rules.d

cat > ~/.config/polkit-1/rules.d/45-hibernate.rules << 'EOF'
polkit.addRule(function(action, subject) {
    if (action.id == "org.freedesktop.login1.hibernate" ||
        action.id == "org.freedesktop.login1.hibernate-multiple-sessions") {
        return polkit.Result.YES;
    }
});
EOF
```

Then restart polkit:
```bash
sudo systemctl restart polkit
```

### System-wide Password-less Hibernate (Requires sudo)

```bash
sudo mkdir -p /etc/polkit-1/rules.d

sudo cat > /etc/polkit-1/rules.d/45-hibernate.rules << 'EOF'
polkit.addRule(function(action, subject) {
    if (action.id == "org.freedesktop.login1.hibernate" ||
        action.id == "org.freedesktop.login1.hibernate-multiple-sessions") {
        return polkit.Result.YES;
    }
});
EOF
```

## Troubleshooting

### Button doesn't hibernate

1. Check if hibernate is supported:
   ```bash
   cat /sys/power/state
   # Should show: freeze standby mem disk
   ```

2. Test manually:
   ```bash
   systemctl hibernate
   ```

### Button doesn't appear on panel

1. Enable widget editing:
   - Right-click panel → Panel Settings → More Settings → Uncheck "Lock Widgets"

2. Restart Plasma shell:
   ```bash
   killall plasmashell && kstart5 plasmashell
   ```

### Authentication prompt appears

1. Install the polkit rule (see Configuration section)
2. Restart polkit: `sudo systemctl restart polkit`

### Hibernate fails with errors

Check journal logs:
```bash
journalctl -b | grep -i hibern
```

## Uninstall

### Quick Uninstall

```bash
./uninstall.sh
```

### Manual Uninstall

```bash
# Remove files
rm ~/.local/bin/hibernate.sh
rm ~/.local/share/applications/hibernate.desktop
rm ~/.local/share/plasma_icons/hibernate.desktop
rm ~/.config/polkit-1/rules.d/45-hibernate.rules

# Remove from panel config
# Edit ~/.config/plasma-org.kde.plasma.desktop-appletsrc manually
# to remove the hibernate applet entry
```

## Alternatives

You can also use KDE's built-in Lock/Logout widget:

1. Right-click your KDE Plasma panel
2. Select **Add Widgets**
3. Add **Lock Logout** widget
4. Right-click → **Configure** → Enable **Hibernate**

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

Distributed under the MIT License. See `LICENSE` for more information.

## Acknowledgments

- Inspired by KDE Plasma's excellent widget system
- Uses KDE's Solid PowerManagement D-Bus API