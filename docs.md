# Adding a Hibernate Button to KDE Plasma Panel

This guide explains how to add a hibernate button to your KDE Plasma desktop panel for quick system hibernation.

## Overview

Hibernate suspends your system and saves its current state to disk, allowing you to completely power down while preserving your work. This setup adds a convenient button to your KDE Plasma panel for one-click hibernation.

## Prerequisites

Before starting, ensure your system supports hibernation:

```bash
# Check if hibernate is available
systemctl hibernate --dry-run
```

Check hibernation logs:
```bash
# Check hibernation configuration
grep -i hibernate /etc/systemd/sleep.conf.d/*.conf 2>/dev/null
grep -i hibernate /etc/systemd/sleep.conf
```

---

## Method 1: Automatic Setup (Recommended)

The following files have been created and configured automatically:

### 1. Hibernate Script
**Location:** `~/.local/bin/hibernate.sh`

```bash
#!/bin/bash
# Hibernate script for KDE Plasma panel button
qdbus org.kde.Solid.PowerManagement /org/kde/Solid/PowerManagement org.kde.Solid.PowerManagement.hibernate
```

### 2. Desktop Entry
**Location:** `~/.local/share/applications/hibernate.desktop`

```ini
[Desktop Entry]
Version=1.0
Type=Application
Name=Hibernate
Comment=Hibernate the computer
Icon=system-hibernate
Exec=/home/biplab/.local/bin/hibernate.sh
Terminal=false
Categories=System;
X-KDE-Username=all

[Desktop Action hibernate]
Name=Hibernate
Exec=/home/biplab/.local/bin/hibernate.sh
```

### 3. Polkit Rule (Optional - For Password-less Hibernate)
**Location:** `~/.config/polkit-1/rules.d/45-hibernate.rules`

```js
// Allow all users to hibernate without authentication
polkit.addRule(function(action, subject) {
    if (action.id == "org.freedesktop.login1.hibernate" ||
        action.id == "org.freedesktop.login1.hibernate-multiple-sessions") {
        return polkit.Result.YES;
    }
});
```

### 4. Panel Configuration

The KDE Plasma configuration file `~/.config/plasma-org.kde.plasma.desktop-appletsrc` has been updated with:

- New icon widget (ID 234) added to your main panel
- Applet order updated to include the hibernate button
- Button positioned between Firefox and lock/logout icons

---

## Method 2: Manual Setup

If you prefer to set up the hibernate button manually:

### Step 1: Create the Hibernate Script

```bash
mkdir -p ~/.local/bin

cat > ~/.local/bin/hibernate.sh << 'EOF'
#!/bin/bash
# Hibernate script for KDE Plasma panel button
qdbus org.kde.Solid.PowerManagement /org/kde/Solid/PowerManagement org.kde.Solid.PowerManagement.hibernate
EOF

chmod +x ~/.local/bin/hibernate.sh
```

### Step 2: Create the Desktop Entry

```bash
mkdir -p ~/.local/share/applications

cat > ~/.local/share/applications/hibernate.desktop << 'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=Hibernate
Comment=Hibernate the computer
Icon=system-hibernate
Exec=/home/USER/.local/bin/hibernate.sh
Terminal=false
Categories=System;
X-KDE-Username=all
EOF
```

Replace `USER` with your actual username.

### Step 3: Add Icon to Panel

1. Right-click your KDE Plasma panel
2. Select **"Add Widgets"**
3. Search for **"Icon"** and drag it to your panel
4. Right-click the new icon → **"Configure"**
5. Set the following:
   - **Icon:** `system-hibernate` (or browse to find it)
   - **Command:** `/home/USER/.local/bin/hibernate.sh`
   - **Name:** `Hibernate`

### Step 4: Make the Applet Persistent (Optional)

Edit `~/.config/plasma-org.kde.plasma.desktop-appletsrc` and add:

```ini
[Containments][YOUR_PANEL_ID][Applets][NEW_APPLET_ID]
immutability=1
plugin=org.kde.plasma.icon

[Containments][YOUR_PANEL_ID][Applets][NEW_APPLET_ID][Configuration]
url=file:///home/USER/.local/share/applications/hibernate.desktop
```

---

## Method 3: Using Built-in Lock/Logout Widget

The simplest method uses KDE's existing Lock/Logout widget:

1. Right-click your KDE Plasma panel
2. Select **"Add Widgets"**
3. Search for **"Lock Logout"** and add it to your panel
4. Right-click the widget → **"Configure..."**
5. Under **"General"** tab, enable **"Hibernate"** option

---

## Enabling Password-less Hibernate (Optional)

To hibernate without authentication prompts:

### System-wide (requires sudo)

```bash
sudo mkdir -p /etc/polkit-1/rules.d

sudo cat > /etc/polkit-1/rules.d/45-hibernate.rules << 'EOF'
// Allow all users to hibernate without authentication
polkit.addRule(function(action, subject) {
    if (action.id == "org.freedesktop.login1.hibernate" ||
        action.id == "org.freedesktop.login1.hibernate-multiple-sessions") {
        return polkit.Result.YES;
    }
});
EOF
```

### User-level

Simply create the file in your config directory:

```bash
mkdir -p ~/.config/polkit-1/rules.d

cat > ~/.config/polkit-1/rules.d/45-hibernate.rules << 'EOF'
// Allow all users to hibernate without authentication
polkit.addRule(function(action, subject) {
    if (action.id == "org.freedesktop.login1.hibernate" ||
        action.id == "org.freedesktop.login1.hibernate-multiple-sessions") {
        return polkit.Result.YES;
    }
});
EOF
```

---

## Testing Hibernate

Before relying on the button, test hibernation:

```bash
# Test via command line
~/bin/hibernate.sh

# Or use systemctl directly
systemctl hibernate
```

**Note:** Your system will completely shut down and restart from where it left off. Save any important work first.

---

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

3. Check if hibernation is disabled:
   ```bash
   cat /etc/systemd/sleep.conf.d/disable-hibernate.conf
   ```

### Button doesn't appear on panel

1. Ensure the icon widget is unlocked:
   - Right-click panel → Panel Settings → More Settings → Uncheck "Lock Widgets"

2. Restart Plasma shell:
   ```bash
   killall plasmashell && kstart5 plasmashell
   ```

### Authentication prompt appears

1. Create the polkit rule file (see above)
2. Restart polkit service:
   ```bash
   sudo systemctl restart polkit
   ```

### Hibernate fails with errors

Check journal logs:
```bash
journalctl -b | grep -i hibern
```

---

## Files Reference

| File | Purpose |
|------|---------|
| `hibernate.sh` | Script that triggers hibernation via D-Bus |
| `hibernate.desktop` | Desktop entry for the icon widget |
| `45-hibernate.rules` | Polkit rule for password-less hibernate |
| `plasma-org.kde.plasma.desktop-appletsrc` | KDE Plasma configuration |

---

## Cleanup (If Needed)

To remove the hibernate button:

1. Right-click the hibernate icon on your panel
2. Select **"Remove Applet"**

Or manually remove from configuration:
```bash
# Remove from panel config
sed -i '/Applets\/234/d' ~/.config/plasma-org.kde.plasma.desktop-appletsrc
```

---

## License

This documentation and scripts are provided as-is for personal use. Feel free to modify and share.