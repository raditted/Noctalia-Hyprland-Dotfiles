# Noctalia Hyprland Dotfiles

```bash
# Hyprland
mkdir -p ~/.config/hypr
ln -sf ~/dotfiles/hypr/* ~/.config/hypr/

# Noctalia
mkdir -p ~/.local/state/noctalia/plugins/data/kenn/keybind-cheatsheet
cp ~/dotfiles/noctalia/settings.toml ~/.local/state/noctalia/
cp ~/dotfiles/noctalia/state.toml ~/.local/state/noctalia/
cp ~/dotfiles/noctalia/plugins/data/kenn/keybind-cheatsheet/preferences.json ~/.local/state/noctalia/plugins/data/kenn/keybind-cheatsheet/

# Kitty
mkdir -p ~/.config/kitty
ln -sf ~/dotfiles/kitty/kitty.conf ~/.config/kitty/

# Zsh
ln -sf ~/dotfiles/zsh/.zshrc ~/.zshrc

# Cava & Btop
mkdir -p ~/.config/cava ~/.config/btop
cp -r ~/dotfiles/cava/* ~/.config/cava/ 2>/dev/null || true
cp -r ~/dotfiles/btop/* ~/.config/btop/ 2>/dev/null || true
```
