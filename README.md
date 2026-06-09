# machine-bootstrap

这是我的 Arch/Hyprland 新机器初始化仓库。目标是：新机器只需要先拉这个仓库，然后运行一个脚本，就能安装常用软件、拉取并应用 dotfiles、写入当前 SDDM 登录界面配置，并启用必要服务。

当前仓库：

```text
https://github.com/Qi-huanye/machine-bootstrap.git
```

dotfiles 仓库：

```text
https://github.com/Qi-huanye/chezmoi_dotfile.git
```

## 一句话说明

配置文件分两层：

- `machine-bootstrap` 仓库内置系统级配置和安装脚本，例如 SDDM、模块列表、包安装逻辑。
- 用户 home 下的 dotfiles 不重复塞进本仓库，而是由脚本的 `dotfiles` 模块自动通过 `chezmoi` 拉取并应用。

所以在新机器上不用手动再 clone 一次 chezmoi 仓库；运行本仓库脚本时选择 `dotfiles` 模块，或直接使用 `--one-shot` / `--configs-only --yes`，脚本会自动执行 `chezmoi init` 或 `chezmoi git pull`，再执行 `chezmoi diff` / `chezmoi apply`。

## 新机器快速开始

全新 Arch 上先保证联网，并用普通用户登录。这个用户需要有 sudo 权限。

如果还没有 `git`：

```sh
sudo pacman -S --needed git
```

拉取本仓库：

```sh
git clone https://github.com/Qi-huanye/machine-bootstrap.git ~/machine-bootstrap
cd ~/machine-bootstrap
```

先看会做什么：

```sh
./bootstrap-arch.sh --dry-run
```

一键尽量恢复当前系统：

```sh
./bootstrap-arch.sh --one-shot
```

只应用配置，不完整装包：

```sh
./bootstrap-arch.sh --configs-only --yes
```

## 交互选择

直接运行会进入模块选择：

```sh
./bootstrap-arch.sh
```

如果系统有 `whiptail`，会显示 checkbox；否则使用文本菜单。也可以显式选择模块：

```sh
./bootstrap-arch.sh --with core --with yay --with dotfiles
```

查看模块列表：

```sh
./bootstrap-arch.sh --list
```

## 包含哪些配置

本仓库直接包含：

- 当前启用的 SDDM 配置：`system/sddm/sddm.conf.d/*`
- 当前启用的 SDDM 主题 overlay：`system/sddm/themes/soft-astronaut-anime/*`
- 一键安装/配置脚本：`bootstrap-arch.sh`
- 状态托盘小组件安装脚本：`scripts/install-status-applets.sh`
- 模块说明：`OPTIONS.md`
- 文件清单：`MANIFEST.md`

本仓库不直接包含：

- `~/.config/hypr`、`~/.config/nvim`、`~/.zshrc` 等 home dotfiles
- SSH/GPG/keyring/API token/cookie
- 浏览器、QQ、WeChat、Clash、Pot、Obsidian 的登录状态和缓存
- SDDM 第三方主题的大图、视频、字体资源完整副本

这些 home dotfiles 在 `chezmoi_dotfile` 仓库里，脚本会自动拉取。SDDM 主题的大资源由 `sddm` 模块从上游主题仓库下载基础资源，再覆盖本仓库里的当前自定义文件。

## 模块说明

常用模块：

- `core`：基础工具、sudo、git、chezmoi、NetworkManager。
- `yay`：缺失时从 AUR 构建安装 yay。
- `desktop`：Hyprland 桌面栈、音频、截图、剪贴板、文件管理器、图标主题。
- `terminal`：Ghostty、Neovim、starship、CLI 工具、字体。
- `input`：Fcitx5 中文输入法和 Rime。
- `cursor`：安装 dotfiles 当前引用的 Bibata cursor 主题。
- `apps`：VS Code、Chrome、Edge、Obsidian、QQ、WeChat、Clash Verge、Pot、Caelestia。
- `dotfiles`：自动初始化/更新并应用 `chezmoi_dotfile`。
- `sddm`：安装当前启用的 `soft-astronaut-anime` SDDM 登录主题和 `/etc/sddm.conf.d/*`。
- `status`：安装并启动当前 Hyprland 使用的状态托盘小组件。
- `services`：启用 SDDM、用户音频服务，并设置 zsh 为登录 shell。

完整说明见 [OPTIONS.md](OPTIONS.md)。

## 如果 dotfiles 远端变了

默认 dotfiles 地址是：

```text
https://github.com/Qi-huanye/chezmoi_dotfile.git
```

如果以后仓库名或远端变了，不需要改脚本，可以临时覆盖：

```sh
DOTFILES_REPO=https://github.com/Qi-huanye/NEW_REPO.git ./bootstrap-arch.sh --configs-only --yes
```

`--one-shot` 同样支持：

```sh
DOTFILES_REPO=https://github.com/Qi-huanye/NEW_REPO.git ./bootstrap-arch.sh --one-shot
```

## 注意

- 不要用 root 直接运行包含 `dotfiles`、`yay`、`apps`、`cursor`、`input`、`status`、`services` 的模块；脚本会阻止这类 root 误用。
- 需要 root 的操作会通过 `sudo` 执行。
- 建议真实执行前先跑 `--dry-run`。
- `apps`、`cursor` 依赖 `yay`。
- `dotfiles` 模块会先显示 `chezmoi diff`；带 `--yes` 或 `--one-shot` 时会直接 apply。
- SDDM 是登录界面配置，出问题时可以从 TTY 改名或删除 `/etc/sddm.conf.d/theme.conf`，再重启 `sddm`。
