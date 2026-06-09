#!/usr/bin/env bash
set -euo pipefail

root_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
dotfiles_repo="${DOTFILES_REPO:-https://github.com/Qi-huanye/chezmoi_dotfile.git}"

dry_run=false
assume_yes=false
list_only=false
all_modules=false
interactive=true
declare -a selected_modules=()

module_ids=(core yay desktop terminal input cursor apps dotfiles sddm status services)
module_names=(
  "基础系统工具"
  "AUR helper: yay"
  "Hyprland 桌面环境"
  "终端与 CLI 工具"
  "Fcitx5 输入法"
  "Bibata 当前光标主题"
  "常用图形应用/AUR 应用"
  "chezmoi dotfiles"
  "当前启用 SDDM 登录主题"
  "状态栏辅助托盘小组件"
  "服务启用/登录 shell"
)
module_defaults=(yes yes yes yes yes yes yes yes yes yes)

usage() {
  cat <<'EOF'
Usage:
  ./bootstrap-arch.sh
  ./bootstrap-arch.sh --one-shot
  ./bootstrap-arch.sh --dry-run
  ./bootstrap-arch.sh --list
  ./bootstrap-arch.sh --all [--dry-run] [--yes]
  ./bootstrap-arch.sh --configs-only [--dry-run] [--yes]
  ./bootstrap-arch.sh --with MODULE [--with MODULE...] [--dry-run] [--yes]

Modules:
  core       Install base packages needed by this setup.
  yay        Install yay if missing.
  desktop    Install Hyprland desktop stack and desktop utilities.
  terminal   Install terminal, shell, editor, CLI tools, fonts/themes.
  input      Install Fcitx5 and Chinese input packages.
  cursor     Install Bibata cursor theme used by current dotfiles.
  apps       Install browser/editor/chat/translation/proxy apps via yay.
  dotfiles   Install chezmoi and apply the dotfiles repo.
  sddm       Install current SDDM soft-astronaut-anime setup.
  status     Install and start current status tray helper applets.
  services   Enable selected system/user services and zsh login shell.

Options:
  --dry-run       Print commands without executing them.
  --yes           Do not prompt for confirmations.
  --one-shot      Select all modules and skip confirmations.
  --all           Select all modules.
  --configs-only  Select only dotfiles and SDDM config/theme modules.
  --list          Show available modules.
  --with MODULE   Enable one module. Can be repeated.
  --no-interactive
                  Require explicit --all or --with. Do not show selector.
  -h, --help      Show this help.
EOF
}

module_index() {
  local needle="$1"
  local i
  for i in "${!module_ids[@]}"; do
    if [[ "${module_ids[$i]}" == "$needle" ]]; then
      printf '%s\n' "$i"
      return 0
    fi
  done
  return 1
}

is_selected() {
  local needle="$1"
  local module
  for module in "${selected_modules[@]}"; do
    [[ "$module" == "$needle" ]] && return 0
  done
  return 1
}

add_module() {
  local module="$1"
  if ! module_index "$module" >/dev/null; then
    printf 'Unknown module: %s\n\n' "$module" >&2
    usage >&2
    exit 2
  fi
  is_selected "$module" || selected_modules+=("$module")
}

remove_module() {
  local needle="$1"
  local next=()
  local module
  for module in "${selected_modules[@]}"; do
    [[ "$module" == "$needle" ]] || next+=("$module")
  done
  selected_modules=("${next[@]}")
}

select_default_modules() {
  local i
  selected_modules=()
  for i in "${!module_ids[@]}"; do
    if [[ "${module_defaults[$i]}" == "yes" ]]; then
      selected_modules+=("${module_ids[$i]}")
    fi
  done
}

select_all_modules() {
  selected_modules=("${module_ids[@]}")
}

select_config_modules() {
  selected_modules=(dotfiles sddm)
}

selection_needs_user_home() {
  is_selected dotfiles || is_selected status || is_selected services
}

selection_must_not_run_as_root() {
  selection_needs_user_home || is_selected yay || is_selected input || is_selected cursor || is_selected apps
}

run() {
  if "$dry_run"; then
    printf 'DRY-RUN:'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

run_root() {
  if [[ "${EUID}" -eq 0 ]]; then
    run "$@"
  else
    run sudo "$@"
  fi
}

run_shell() {
  if "$dry_run"; then
    printf 'DRY-RUN: bash -lc %q\n' "$*"
  else
    bash -lc "$*"
  fi
}

confirm() {
  local prompt="$1"
  local reply
  if "$assume_yes" || "$dry_run"; then
    return 0
  fi
  read -r -p "$prompt [y/N] " reply
  [[ "$reply" == "y" || "$reply" == "Y" || "$reply" == "yes" || "$reply" == "YES" ]]
}

list_modules() {
  local i
  echo "Available modules:"
  echo
  for i in "${!module_ids[@]}"; do
    printf '  %-10s %s\n' "${module_ids[$i]}" "${module_names[$i]}"
  done
}

print_selection() {
  local i mark
  echo "Selected modules:"
  for i in "${!module_ids[@]}"; do
    mark="[ ]"
    is_selected "${module_ids[$i]}" && mark="[x]"
    printf '  %s %-10s %s\n' "$mark" "${module_ids[$i]}" "${module_names[$i]}"
  done
}

select_with_whiptail() {
  local args=()
  local i state output
  for i in "${!module_ids[@]}"; do
    state="OFF"
    [[ "${module_defaults[$i]}" == "yes" ]] && state="ON"
    args+=("${module_ids[$i]}" "${module_names[$i]}" "$state")
  done
  if output="$(whiptail --title "machine-bootstrap" --checklist "选择要安装/配置的模块" 24 88 12 "${args[@]}" 3>&1 1>&2 2>&3)"; then
    selected_modules=()
    for module in $output; do
      module="${module%\"}"
      module="${module#\"}"
      add_module "$module"
    done
  else
    echo "Cancelled." >&2
    exit 1
  fi
}

select_with_text_menu() {
  local reply choice idx module
  select_default_modules
  while true; do
    echo
    echo "选择模块：输入编号切换，a 全选，n 全不选，回车确认。"
    local i mark
    for i in "${!module_ids[@]}"; do
      mark="[ ]"
      is_selected "${module_ids[$i]}" && mark="[x]"
      printf '  %s %2d. %-10s %s\n' "$mark" "$((i + 1))" "${module_ids[$i]}" "${module_names[$i]}"
    done
    read -r -p "> " reply
    if [[ -z "$reply" ]]; then
      break
    fi
    for choice in $reply; do
      case "$choice" in
        a|A)
          select_all_modules
          ;;
        n|N)
          selected_modules=()
          ;;
        '' )
          ;;
        * )
          if [[ "$choice" =~ ^[0-9]+$ ]] && (( choice >= 1 && choice <= ${#module_ids[@]} )); then
            idx=$((choice - 1))
            module="${module_ids[$idx]}"
            if is_selected "$module"; then
              remove_module "$module"
            else
              add_module "$module"
            fi
          else
            printf '忽略无效输入: %s\n' "$choice" >&2
          fi
          ;;
      esac
    done
  done
}

interactive_select_modules() {
  if command -v whiptail >/dev/null 2>&1 && [[ -t 0 && -t 1 ]]; then
    select_with_whiptail
  else
    select_with_text_menu
  fi
}

pacman_install() {
  run_root pacman -S --needed "$@"
}

yay_install() {
  if "$dry_run"; then
    run yay -S --needed "$@"
    return 0
  fi
  if command -v yay >/dev/null 2>&1; then
    run yay -S --needed "$@"
  else
    echo "yay is required for: $*" >&2
    echo "Select the 'yay' module first, or install these manually." >&2
    return 1
  fi
}

require_module_file() {
  local path="$1"
  if [[ ! -e "$path" ]]; then
    printf 'Missing required bootstrap file: %s\n' "$path" >&2
    exit 1
  fi
}

install_core() {
  echo "==> [core] Installing base packages"
  pacman_install \
    base base-devel linux-firmware sudo git curl wget openssh rsync unzip tar \
    ca-certificates gnupg man-db man-pages reflector networkmanager \
    zsh chezmoi

  echo "==> [core] Enabling NetworkManager"
  run_root systemctl enable --now NetworkManager.service
}

install_yay() {
  if command -v yay >/dev/null 2>&1; then
    echo "==> [yay] yay already installed"
    return 0
  fi

  echo "==> [yay] Installing yay from AUR"
  pacman_install base-devel git
  if [[ ! -d /tmp/yay ]]; then
    run git clone https://aur.archlinux.org/yay.git /tmp/yay
  else
    run git -C /tmp/yay pull --ff-only
  fi
  run_shell "cd /tmp/yay && makepkg -si --noconfirm"
}

install_desktop() {
  echo "==> [desktop] Installing Hyprland desktop stack"
  pacman_install \
    hyprland hyprlock xdg-desktop-portal xdg-desktop-portal-hyprland \
    qt5-wayland qt6-wayland polkit-gnome \
    pipewire pipewire-alsa pipewire-pulse wireplumber \
    thunar thunar-archive-plugin file-roller mousepad imv mpv engrampa \
    grim slurp wl-clipboard cliphist rofimoji wtype brightnessctl \
    volumeicon cbatticon playerctl pavucontrol network-manager-applet \
    papirus-icon-theme adw-gtk-theme
}

install_terminal() {
  echo "==> [terminal] Installing terminal/editor/CLI tools"
  pacman_install \
    ghostty neovim starship fzf direnv bat lsd fastfetch btop yazi zoxide \
    ripgrep fd jq eza git-delta stylua lua-language-server \
    noto-fonts noto-fonts-cjk noto-fonts-emoji ttf-jetbrains-mono-nerd \
    ttf-lxgw-wenkai
}

install_input() {
  echo "==> [input] Installing Fcitx5 Chinese input stack"
  pacman_install \
    fcitx5 fcitx5-chinese-addons fcitx5-configtool fcitx5-gtk fcitx5-qt \
    fcitx5-rime
  if "$dry_run" || command -v yay >/dev/null 2>&1; then
    yay_install rime-ice-git
  else
    echo "rime-ice-git skipped because yay is missing."
  fi
}

install_cursor() {
  echo "==> [cursor] Installing Bibata cursor theme"
  if ! "$dry_run" && ! command -v yay >/dev/null 2>&1; then
    echo "cursor module requires yay. Run with --with yay or install Bibata manually." >&2
    return 1
  fi

  if "$dry_run"; then
    echo "DRY-RUN: yay -S --needed bibata-cursor-theme-bin || yay -S --needed bibata-cursor-theme"
  else
    yay -S --needed bibata-cursor-theme-bin || yay -S --needed bibata-cursor-theme
  fi
}

install_apps() {
  echo "==> [apps] Installing current GUI/AUR application set"
  if ! "$dry_run" && ! command -v yay >/dev/null 2>&1; then
    echo "apps module requires yay. Run with --with yay or install apps manually." >&2
    return 1
  fi
  yay_install \
    visual-studio-code-bin google-chrome microsoft-edge-stable-bin obsidian \
    linuxqq wechat clash-verge-rev pot-translation \
    caelestia-cli caelestia-shell awww
}

install_dotfiles() {
  echo "==> [dotfiles] Installing/applying chezmoi dotfiles"
  pacman_install chezmoi git

  if [[ -d "$HOME/.local/share/chezmoi/.git" ]]; then
    echo "chezmoi source already exists: $HOME/.local/share/chezmoi"
    run chezmoi git pull -- --ff-only
  else
    run chezmoi init "$dotfiles_repo"
  fi

  echo "==> [dotfiles] Previewing diff"
  run chezmoi diff

  if confirm "Apply chezmoi dotfiles now?"; then
    run chezmoi apply
  else
    echo "Skipped chezmoi apply. Run later: chezmoi diff && chezmoi apply"
  fi
}

install_sddm() {
  local theme_dir="/usr/share/sddm/themes/soft-astronaut-anime"
  local theme_src="$root_dir/system/sddm/themes/soft-astronaut-anime"
  local conf_src="$root_dir/system/sddm/sddm.conf.d"

  require_module_file "$conf_src/theme.conf"
  require_module_file "$conf_src/10-wayland.conf"
  require_module_file "$conf_src/virtualkbd.conf"
  require_module_file "$theme_src/metadata.desktop"
  require_module_file "$theme_src/Main.qml"
  require_module_file "$theme_src/soft_anime_qihuanye.conf"

  echo "==> [sddm] Installing SDDM dependencies"
  pacman_install sddm qt6-svg qt6-virtualkeyboard qt6-multimedia-ffmpeg weston git

  echo "==> [sddm] Installing base soft-astronaut-anime theme resources"
  if [[ ! -d "$theme_dir" ]]; then
    run_root git clone --depth 1 https://github.com/Keyitdev/sddm-astronaut-theme.git "$theme_dir"
  else
    echo "Theme directory already exists: $theme_dir"
  fi

  echo "==> [sddm] Installing theme fonts"
  run_root install -d /usr/share/fonts
  run_root cp -a "$theme_dir/Fonts/." /usr/share/fonts/

  echo "==> [sddm] Installing SDDM conf.d files"
  run_root install -D -m 0644 "$conf_src/theme.conf" /etc/sddm.conf.d/theme.conf
  run_root install -D -m 0644 "$conf_src/10-wayland.conf" /etc/sddm.conf.d/10-wayland.conf
  run_root install -D -m 0644 "$conf_src/virtualkbd.conf" /etc/sddm.conf.d/virtualkbd.conf

  echo "==> [sddm] Installing current soft-astronaut-anime overlay"
  run_root install -D -m 0644 "$theme_src/metadata.desktop" "$theme_dir/metadata.desktop"
  run_root install -D -m 0644 "$theme_src/Main.qml" "$theme_dir/Main.qml"
  run_root install -D -m 0644 "$theme_src/soft_anime_qihuanye.conf" "$theme_dir/Themes/soft_anime_qihuanye.conf"
  run_root install -D -m 0644 "$theme_src/Clock.qml" "$theme_dir/Components/Clock.qml"
  run_root install -D -m 0644 "$theme_src/Input.qml" "$theme_dir/Components/Input.qml"
  run_root install -D -m 0644 "$theme_src/LoginForm.qml" "$theme_dir/Components/LoginForm.qml"
  run_root install -D -m 0644 "$theme_src/SessionButton.qml" "$theme_dir/Components/SessionButton.qml"
  run_root install -D -m 0644 "$theme_src/SystemButtons.qml" "$theme_dir/Components/SystemButtons.qml"

  echo "Preview with: sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/soft-astronaut-anime"
}

install_status() {
  echo "==> [status] Installing and starting status applets"
  if "$dry_run"; then
    DRY_RUN=true bash "$root_dir/scripts/install-status-applets.sh"
  else
    run "$root_dir/scripts/install-status-applets.sh"
  fi
}

install_services() {
  echo "==> [services] Enabling services and shell"
  local target_user="${SUDO_USER:-$USER}"
  run_root systemctl enable sddm.service

  if [[ "${EUID}" -eq 0 ]]; then
    echo "Skip user services while running as root. Run as the target user later:"
    echo "  systemctl --user enable --now pipewire.service pipewire-pulse.service wireplumber.service"
  else
    run systemctl --user enable --now pipewire.service pipewire-pulse.service wireplumber.service
  fi

  if command -v zsh >/dev/null 2>&1; then
    run_root chsh -s "$(command -v zsh)" "$target_user"
  fi

  echo "Review manually if needed:"
  echo "  systemctl --user mask mako.service swaync.service"
  echo "  sudo systemctl restart sddm"
}

run_module() {
  case "$1" in
    core) install_core ;;
    yay) install_yay ;;
    desktop) install_desktop ;;
    terminal) install_terminal ;;
    input) install_input ;;
    cursor) install_cursor ;;
    apps) install_apps ;;
    dotfiles) install_dotfiles ;;
    sddm) install_sddm ;;
    status) install_status ;;
    services) install_services ;;
    *) printf 'Internal error: unknown module %s\n' "$1" >&2; exit 2 ;;
  esac
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      dry_run=true
      shift
      ;;
    --yes|-y)
      assume_yes=true
      shift
      ;;
    --one-shot)
      all_modules=true
      assume_yes=true
      interactive=false
      shift
      ;;
    --all)
      all_modules=true
      interactive=false
      shift
      ;;
    --configs-only)
      select_config_modules
      interactive=false
      shift
      ;;
    --list)
      list_only=true
      shift
      ;;
    --with)
      if [[ $# -lt 2 ]]; then
        printf '--with requires a module name\n' >&2
        exit 2
      fi
      interactive=false
      add_module "$2"
      shift 2
      ;;
    --no-interactive)
      interactive=false
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'Unknown argument: %s\n\n' "$1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if "$list_only"; then
  list_modules
  exit 0
fi

if "$all_modules"; then
  select_all_modules
elif "$interactive" && [[ "${#selected_modules[@]}" -eq 0 ]]; then
  interactive_select_modules
fi

if [[ "${#selected_modules[@]}" -eq 0 ]]; then
  usage >&2
  exit 2
fi

if [[ "${EUID}" -eq 0 ]] && selection_must_not_run_as_root; then
  cat >&2 <<'EOF'
Do not run these modules as root.

Create/login as the target user with sudo access, then run this script again.
Root execution can apply dotfiles to /root or run AUR/user-session actions as root.
EOF
  exit 2
fi

print_selection
echo

if ! confirm "Continue with selected modules?"; then
  echo "Cancelled."
  exit 1
fi

for module in "${module_ids[@]}"; do
  if is_selected "$module"; then
    echo
    run_module "$module"
  fi
done

echo
echo "Bootstrap finished."
