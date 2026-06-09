# machine-bootstrap 可选项清单

## core

用途：让全新 Arch 系统具备后续安装和 dotfiles 管理的基础能力。

包含：

- `base`、`base-devel`
- `sudo`
- `git`、`curl`、`wget`、`rsync`、`unzip`、`tar`
- `openssh`、`gnupg`、证书
- `zsh`
- `chezmoi`
- `NetworkManager`

会启用：

- `NetworkManager.service`

## yay

用途：安装 AUR helper。

行为：

- 如果已有 `yay`，跳过。
- 如果没有，克隆 `https://aur.archlinux.org/yay.git` 到 `/tmp/yay` 并执行 `makepkg -si --noconfirm`。

## desktop

用途：恢复当前 Hyprland 桌面基础环境。

包含：

- Hyprland、hyprlock、xdg-desktop-portal-hyprland
- PipeWire、WirePlumber、PulseAudio 兼容层
- Thunar、engrampa、mousepad、imv、mpv
- grim、slurp、wl-clipboard、cliphist、rofimoji、wtype
- brightnessctl、volumeicon、cbatticon、playerctl、pavucontrol
- Papirus、adw-gtk

## terminal

用途：恢复终端、编辑器、常用 CLI 和字体。

包含：

- Ghostty
- Neovim
- starship
- fzf、direnv、bat、lsd、fastfetch、btop、yazi、zoxide
- ripgrep、fd、jq、eza、git-delta
- Stylua、Lua language server
- Noto 字体、JetBrainsMono Nerd Font、LXGW WenKai

## input

用途：恢复 Fcitx5 中文输入环境。

包含：

- Fcitx5
- Fcitx5 Chinese addons
- Fcitx5 GTK/Qt 支持
- Fcitx5 Rime
- `rime-ice-git`，如果 `yay` 已安装

## cursor

用途：安装当前 dotfiles 引用的 `Bibata-Modern-Ice` 光标主题。

依赖：

- `yay`

行为：

- 优先安装 `bibata-cursor-theme-bin`。
- 如果失败，尝试安装 `bibata-cursor-theme`。

说明：

- 当前本机的 `~/.local/share/icons/Bibata-Modern-Ice` 约 28M，不直接放进 `machine-bootstrap`。
- dotfiles 中的 Hyprland 和 icon inheritance 已引用 `Bibata-Modern-Ice`，所以新机器需要通过该模块或手动安装同名光标主题。

## apps

用途：安装当前常用图形应用和 AUR 应用。

依赖：

- `yay`

包含：

- VS Code
- Google Chrome
- Microsoft Edge
- Obsidian
- QQ
- WeChat
- Clash Verge Rev
- Pot
- Caelestia CLI / shell
- awww

## dotfiles

用途：拉取并应用 chezmoi dotfiles。

仓库：

```text
https://github.com/Qi-huanye/chezmoi_dotfile.git
```

如果 dotfiles 远端变了，可以运行时覆盖：

```sh
DOTFILES_REPO=https://github.com/Qi-huanye/NEW_REPO.git ./bootstrap-arch.sh --configs-only --yes
```

行为：

- 如果 `~/.local/share/chezmoi` 已存在，执行 `chezmoi git pull -- --ff-only`。
- 否则执行 `chezmoi init`。
- 先显示 `chezmoi diff`。
- 再确认是否 `chezmoi apply`。

如果脚本使用 `--yes` 或 `--one-shot`，会直接执行 `chezmoi apply`。

## sddm

用途：恢复当前启用的 SDDM 登录界面。

包含：

- `/etc/sddm.conf.d/theme.conf`
  - `Current=soft-astronaut-anime`
  - `CursorTheme=Adwaita`
  - `CursorSize=24`
  - `Font=LXGW WenKai`
- `/etc/sddm.conf.d/10-wayland.conf`
  - SDDM greeter 使用 Wayland。
  - 缩放为 `QT_SCALE_FACTOR=1.67`。
  - greeter compositor 使用 `weston --shell=kiosk`。
- `/etc/sddm.conf.d/virtualkbd.conf`
  - 启用 `qtvirtualkeyboard`。
- 当前启用主题 `soft-astronaut-anime`
  - 基础资源从 `Keyitdev/sddm-astronaut-theme` 安装。
  - 覆盖当前自定义的 `metadata.desktop`、`Main.qml`、组件 QML 和 `Themes/soft_anime_qihuanye.conf`。

不包含：

- `elarun`
- `maldives`
- `maya`
- 未启用的 `sddm-astronaut-theme` 目录
- 主题仓库的大图、视频、字体资源副本

预览：

```sh
sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/soft-astronaut-anime
```

风险：

- SDDM 是登录界面，错误配置可能影响图形登录。
- 如果应用后登录界面异常，可以从 TTY 删除或改名 `/etc/sddm.conf.d/theme.conf`，再重启 `sddm`。

## status

用途：安装并启动当前 Hyprland 配置会调用的状态托盘小组件。

包含：

- `volumeicon`
- `cbatticon`
- `nwg-bar`

行为：

- 使用 `sudo pacman -S --needed` 安装包。
- 如果存在 `~/.config/waybar/config.jsonc`，移除当前已不用的 `pulseaudio` waybar 模块引用。
- 执行 `~/.config/hypr/scripts/start-status-applets.sh`。
- 如果 waybar 正在运行，发送 `SIGUSR2` 触发刷新。

限制：

- 必须以目标桌面普通用户运行，不能用 root 直接运行。

## services

用途：启用当前桌面需要的服务和 shell。

包含：

- 启用 `sddm.service`
- 启用用户级 `pipewire.service`、`pipewire-pulse.service`、`wireplumber.service`
- 将当前用户登录 shell 设为 zsh

不自动执行：

- 不自动重启 SDDM。
- 不自动 mask `mako.service` 或 `swaync.service`，脚本只打印提醒。
