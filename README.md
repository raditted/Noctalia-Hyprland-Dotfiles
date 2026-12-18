# Noctalia Hyprland Dotfiles

```bash
# Hyprland
mkdir -p ~/.config/hypr
ln -sf ~/dotfiles/hypr/* ~/.config/hypr/

# Hyprland session scripts
mkdir -p ~/.local/bin
cp ~/dotfiles/local-bin/* ~/.local/bin/
chmod +x ~/.local/bin/hypr-save-power.sh ~/.local/bin/hypr-restore-oneshot.sh

# Noctalia
mkdir -p ~/.local/state/noctalia/plugins/data/kenn/keybind-cheatsheet
mkdir -p ~/.local/state/noctalia/plugins/data/hakanct/saved-desktop-widgets
mkdir -p ~/.config/noctalia
cp ~/dotfiles/noctalia/settings.toml ~/.local/state/noctalia/
cp ~/dotfiles/noctalia/state.toml ~/.local/state/noctalia/
cp ~/dotfiles/noctalia/plugins/data/kenn/keybind-cheatsheet/preferences.json ~/.local/state/noctalia/plugins/data/kenn/keybind-cheatsheet/
cp ~/dotfiles/noctalia/plugins/data/hakanct/saved-desktop-widgets/layouts.json ~/.local/state/noctalia/plugins/data/hakanct/saved-desktop-widgets/
cp -r ~/dotfiles/noctalia/config/* ~/.config/noctalia/

# Luciole (FileChooser portal & FileManager1 D-Bus)
mkdir -p ~/.config/xdg-desktop-portal ~/.local/share/dbus-1/services
cp ~/dotfiles/xdg-desktop-portal/hyprland-portals.conf ~/.config/xdg-desktop-portal/
cp ~/dotfiles/dbus-1/services/org.freedesktop.FileManager1.service ~/.local/share/dbus-1/services/

# Kitty
mkdir -p ~/.config/kitty
ln -sf ~/dotfiles/kitty/kitty.conf ~/.config/kitty/

# Zsh & Bat
ln -sf ~/dotfiles/zsh/.zshrc ~/.zshrc
mkdir -p ~/.config/bat
cp ~/dotfiles/bat/config ~/.config/bat/

# Cava & Btop
mkdir -p ~/.config/cava ~/.config/btop
cp -r ~/dotfiles/cava/* ~/.config/cava/ 2>/dev/null || true
cp -r ~/dotfiles/btop/* ~/.config/btop/ 2>/dev/null || true

# Wallpapers
mkdir -p ~/Pictures/Wallpapers
cp ~/dotfiles/wallpapers/* ~/Pictures/Wallpapers/
```
