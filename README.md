# machine-bootstrap

这个目录用于从全新的 Arch 系统恢复接近当前机器的系统环境。它和 chezmoi 分工如下：

- `chezmoi`：只管理用户 home 下的 dotfiles。
- `machine-bootstrap`：管理包安装、AUR 应用、系统服务、状态小组件、SDDM 登录主题等需要显式选择的内容。

## 快速使用

直接运行会进入模块选择界面：

```sh
./bootstrap-arch.sh
```

如果系统有 `whiptail`，会显示 checkbox；否则使用编号菜单，输入数字切换选择，回车确认。

一键全量恢复，包含装包、拉取 dotfiles、应用配置、安装当前 SDDM 登录主题：

```sh
./bootstrap-arch.sh --one-shot
```

只把配置导入新机器，不做完整装包：

```sh
./bootstrap-arch.sh --configs-only --yes
```

先看有哪些模块：

```sh
./bootstrap-arch.sh --list
```

先 dry-run 看会执行什么：

```sh
./bootstrap-arch.sh --dry-run
```

全选并 dry-run：

```sh
./bootstrap-arch.sh --dry-run --all
```

只安装某几个模块：

```sh
./bootstrap-arch.sh --with core --with yay --with dotfiles
```

跳过确认：

```sh
./bootstrap-arch.sh --all --yes
```

`--one-shot` 等价于 `--all --yes`。

## 全新系统建议顺序

1. 安装 Arch 基础系统并能联网。
2. 登录普通用户，确保用户有 sudo 权限。
3. 准备 `git`，然后拉取或复制这个目录到 `~/machine-bootstrap`。

全新 Arch 如果还没有 `git`：

```sh
sudo pacman -S --needed git
```

如果已经上传为独立 GitHub 仓库，推荐新机器这样开始：

```sh
git clone https://github.com/Qi-huanye/machine-bootstrap.git ~/machine-bootstrap
cd ~/machine-bootstrap
```

如果还没有单独建仓库，也可以先把这个目录复制到新机器同一路径。

4. 先运行：

```sh
./bootstrap-arch.sh --dry-run
```

5. 确认模块后运行：

```sh
./bootstrap-arch.sh
```

## 配置文件来源

脚本会把配置分两类处理：

- 用户 dotfiles：通过 `dotfiles` 模块从 `https://github.com/Qi-huanye/chezmoi_dotfile.git` 拉取，并执行 `chezmoi diff` / `chezmoi apply`。
- 系统级配置：本目录内置当前 SDDM 配置，路径在 `system/sddm/`，由 `sddm` 模块写入 `/etc/sddm.conf.d` 和 `/usr/share/sddm/themes/soft-astronaut-anime`。

所以新机器运行 `./bootstrap-arch.sh --one-shot` 时，会同时安装软件和把这两类配置落到对应位置。

最小配置导入路径：

```sh
git clone https://github.com/Qi-huanye/machine-bootstrap.git ~/machine-bootstrap
cd ~/machine-bootstrap
./bootstrap-arch.sh --configs-only --yes
```

## 当前模块

详见 [OPTIONS.md](OPTIONS.md)。

- `core`：基础工具、sudo、git、chezmoi、NetworkManager。
- `yay`：缺失时从 AUR 构建安装 yay。
- `desktop`：Hyprland 桌面栈、音频、截图、剪贴板、文件管理器、图标主题。
- `terminal`：Ghostty、Neovim、starship、CLI 工具、字体。
- `input`：Fcitx5 中文输入法和 Rime。
- `cursor`：安装 dotfiles 当前引用的 Bibata cursor 主题。
- `apps`：VS Code、Chrome、Edge、Obsidian、QQ、WeChat、Clash Verge、Pot、Caelestia。
- `dotfiles`：初始化并应用 `https://github.com/Qi-huanye/chezmoi_dotfile.git`。
- `sddm`：安装当前启用的 `soft-astronaut-anime` SDDM 登录主题和 `/etc/sddm.conf.d/*`。
- `status`：安装并启动当前 Hyprland 使用的状态托盘小组件。
- `services`：启用 SDDM、用户音频服务，并设置 zsh 为登录 shell。

## 注意

- 需要 root 的操作会通过 `sudo` 执行。
- 建议先 dry-run，再执行真实安装。
- `apps` 依赖 `yay`；如果没有安装 yay，会提示先选择 `yay` 模块。
- `cursor` 依赖 `yay`；不会把本机 28M 的 Bibata 光标目录直接打包进仓库。
- SDDM 模块只包含当前启用主题，不包含其它未启用主题。
- SDDM 基础主题资源来自 `https://github.com/Keyitdev/sddm-astronaut-theme.git`，本目录只保存你的当前轻量自定义 overlay 和当前 `/etc/sddm.conf.d` 配置。
- Dotfiles 模块会先显示 `chezmoi diff`，再确认是否 `chezmoi apply`。
