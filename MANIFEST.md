# machine-bootstrap Manifest

生成时间：2026-06-09

## 入口脚本

- `bootstrap-arch.sh`
  - 交互式模块选择器。
  - 支持 `--one-shot` 全量恢复。
  - 支持 `--configs-only --yes` 只导入配置。
  - 支持 `--dry-run` 查看命令。

## 文档

- `README.md`：新机器使用流程。
- `OPTIONS.md`：模块清单、包含内容和风险说明。
- `scripts/install-status-applets.sh`：安装并启动当前 Hyprland 状态托盘小组件。
- `.gitignore`：忽略临时文件、日志和编辑器 swap 文件。

## 内置系统配置

### SDDM conf.d

- `system/sddm/sddm.conf.d/theme.conf`
  - 当前主题：`soft-astronaut-anime`
  - 当前字体：`LXGW WenKai`
  - 当前 cursor：`Adwaita`
- `system/sddm/sddm.conf.d/10-wayland.conf`
  - Wayland greeter
  - `QT_SCALE_FACTOR=1.67`
  - `weston --shell=kiosk`
- `system/sddm/sddm.conf.d/virtualkbd.conf`
  - `InputMethod=qtvirtualkeyboard`

### SDDM Theme Overlay

当前只保留启用中的 `soft-astronaut-anime` 轻量 overlay：

- `system/sddm/themes/soft-astronaut-anime/metadata.desktop`
- `system/sddm/themes/soft-astronaut-anime/Main.qml`
- `system/sddm/themes/soft-astronaut-anime/Clock.qml`
- `system/sddm/themes/soft-astronaut-anime/Input.qml`
- `system/sddm/themes/soft-astronaut-anime/LoginForm.qml`
- `system/sddm/themes/soft-astronaut-anime/SessionButton.qml`
- `system/sddm/themes/soft-astronaut-anime/SystemButtons.qml`
- `system/sddm/themes/soft-astronaut-anime/soft_anime_qihuanye.conf`

基础图片、视频、字体资源不放进本目录。`sddm` 模块会从 `https://github.com/Keyitdev/sddm-astronaut-theme.git` 安装基础资源，再覆盖这些当前自定义文件。

## 模块概览

- `core`：基础系统工具和 NetworkManager。
- `yay`：AUR helper。
- `desktop`：Hyprland 桌面栈。
- `terminal`：终端、Neovim、CLI、字体。
- `input`：Fcitx5/Rime 输入法。
- `cursor`：Bibata cursor 主题。
- `apps`：常用 GUI/AUR 应用。
- `dotfiles`：拉取并应用 chezmoi dotfiles。
- `sddm`：安装当前启用 SDDM 登录主题和系统配置。
- `status`：安装并启动当前状态托盘小组件。
- `services`：启用 SDDM、用户音频服务、zsh 登录 shell。
