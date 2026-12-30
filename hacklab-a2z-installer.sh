#!/data/data/com.termux/files/usr/bin/bash
# HACKLAB A-to-Z ONE-CLICK LINUX WORKSTATION INSTALLER
# Developer: MD. SHARIFUL ISLAM
# GitHub: https://github.com/1ovimani
# YouTube: https://youtube.com/@kheyatori-2151
# Facebook: https://www.facebook.com/ras.sharif
# TikTok: https://www.tiktok.com/@1ovimani
# Telegram: https://t.me/msi_bg

set -u
DISTRO=debian
DISPLAY_NUM=:1
PULSE_ADDR=tcp:127.0.0.1:4713
LOG_DIR="$HOME/hacklab-logs"
mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/install-$(date +%Y%m%d-%H%M%S).log"
exec > >(tee -a "$LOG_FILE") 2>&1

R='\033[0m'; G='\033[1;32m'; Y='\033[1;33m'; C='\033[1;36m'; RED='\033[1;31m'; DIM='\033[2m'
step=0; failed=0; skipped=0
say(){ printf "%b\n" "$C[HACKLAB]$R $*"; }
ok(){ printf "%b\n" "$G[ OK ]$R $*"; }
warn(){ printf "%b\n" "$Y[WARN]$R $*"; }
bad(){ printf "%b\n" "$RED[FAIL]$R $*"; }
run_step(){
  step=$((step+1)); printf "\n%b\n" "$C━━━━━━━━ STEP $step: $* ━━━━━━━━$R"
}
storage_bytes(){
  df -Pk "$HOME" 2>/dev/null | awk 'NR==2 {print $4*1024; exit}'
}
human_size(){
  awk -v n="$1" 'BEGIN {split("B KB MB GB TB",u," ");i=1;while(n>=1024&&i<5){n/=1024;i++}printf "%.1f %s",n,u[i]}'
}
storage_panel(){
  local avail total used pct bar filled i
  read -r total used avail < <(df -Pk "$HOME" 2>/dev/null | awk 'NR==2 {print $2*1024,$3*1024,$4*1024}')
  [ -n "${avail:-}" ] || { warn "Storage information unavailable."; return; }
  pct=$(( used*100/(total>0?total:1) ))
  filled=$(( (total-avail)*20/(total>0?total:1) ))
  bar=""
  for ((i=0;i<20;i++)); do if [ "$i" -lt "$filled" ]; then bar+="█"; else bar+="░"; fi; done
  printf "%b\n" "$C┌────────────── LIVE INTERNAL STORAGE ──────────────┐$R"
  printf "  Total: %s | Used: %s | Free: %s\n" "$(human_size "$total")" "$(human_size "$used")" "$(human_size "$avail")"
  printf "  Usage: [%s] %s%%\n" "$bar" "$pct"
  printf "%b\n" "$C└───────────────────────────────────────────────────┘$R"
}
storage_check(){
  local required="$1" available
  available="$(storage_bytes)"
  storage_panel
  printf "  Recommended minimum free: %s\n" "$(human_size "$required")"
  if [ "$available" -lt "$required" ]; then
    warn "Free storage is below the recommended minimum."
    printf "Continue anyway? [y/N]: "; read -r answer
    case "$answer" in y|Y|yes|YES) return 0;; *) return 1;; esac
  fi
}
need_termux(){
  if [ ! -d /data/data/com.termux/files/usr ]; then
    echo "Run this installer inside Termux."; exit 1
  fi
  if [ "$(id -u)" = 0 ]; then warn "Do not run as root."; fi
}
detect_arch(){
  local a; a="$(dpkg --print-architecture 2>/dev/null || uname -m)"
  case "$a" in
    arm|armhf|armv7l) EXPECTED=armhf;;
    aarch64|arm64) EXPECTED=arm64;;
    i686|i386) EXPECTED=i386;;
    x86_64|amd64) EXPECTED=amd64;;
    *) echo "Unsupported Termux architecture: $a"; exit 1;;
  esac
  ok "Termux architecture $a; Debian target $EXPECTED"
}
host_pkg(){
  local p
  for p in "$@"; do
    if pkg install -y "$p"; then ok "Termux: $p"; else warn "Termux package failed: $p"; failed=$((failed+1)); fi
  done
}
debian(){ proot-distro login "$DISTRO" --shared-tmp -- "$@"; }
install_group(){
  local label="$1"; shift
  say "Installing $label"
  if debian env DEBIAN_FRONTEND=noninteractive apt-get install -y "$@"; then
    ok "$label completed"
  else
    warn "$label had package errors; continuing and recording them."
    failed=$((failed+1))
  fi
}
system_setup(){
  run_step "Detect architecture and prepare Termux"
  storage_panel
  detect_arch
  pkg update -y || { echo "Termux package update failed."; return 1; }
  pkg upgrade -y || warn "Termux upgrade reported errors."
  host_pkg proot-distro pulseaudio termux-tools wget curl git nano procps coreutils openssh
  pkg install -y x11-repo || warn "Could not enable x11-repo."
  host_pkg termux-x11-nightly

  run_step "Install or reuse Debian rootfs"
  storage_panel
  if proot-distro login "$DISTRO" -- /bin/true >/dev/null 2>&1; then
    ok "Existing Debian detected; preserving it."
  else
    proot-distro install "$DISTRO" || return 1
  fi
  actual="$(debian dpkg --print-architecture 2>/dev/null)" || return 1
  if [ "$actual" != "$EXPECTED" ]; then
    echo "Architecture mismatch: target=$EXPECTED, Debian=$actual. Existing rootfs preserved."
    return 1
  fi
  ok "Debian architecture verified: $actual"

  run_step "Install base system, XFCE, fonts and utilities"
  storage_panel
  debian apt-get update || return 1
  debian env DEBIAN_FRONTEND=noninteractive apt-get upgrade -y || warn "Debian upgrade reported errors."
  install_group "XFCE and X11 desktop" xfce4 xfce4-goodies dbus-x11 x11-xserver-utils xauth xfonts-base xfce4-terminal thunar thunar-volman file-roller mousepad ristretto pavucontrol
  install_group "Fonts and locale support" locales fonts-noto fonts-noto-core fonts-noto-cjk fonts-noto-color-emoji fonts-liberation fonts-dejavu-core fonts-freefont-ttf
  install_group "Core utilities" htop btop git curl wget nano vim less unzip zip p7zip-full tree jq net-tools dnsutils openssh-client rsync
  configure_system
}
configure_system(){
  run_step "Configure locale, desktop and audio"
  storage_panel
  debian bash -lc '
  set +e
  sed -i "s/^# *en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/" /etc/locale.gen
  sed -i "s/^# *bn_BD.UTF-8 UTF-8/bn_BD.UTF-8 UTF-8/" /etc/locale.gen
  locale-gen
  fc-cache -f
  mkdir -p /tmp/runtime-root
  chmod 700 /tmp/runtime-root
  cat > /etc/profile.d/hacklab-desktop.sh <<EOF
export DISPLAY=:1
export PULSE_SERVER=tcp:127.0.0.1:4713
export XDG_RUNTIME_DIR=/tmp/runtime-root
EOF
  chmod 644 /etc/profile.d/hacklab-desktop.sh
  ' || warn "Some configuration commands reported errors."
}
install_apps(){
  local choice
  clear 2>/dev/null || true
  printf "%b\n" "$C"
  cat <<'APP'
╔══════════════════════════════════════════════════════════════╗
║                    HACKLAB APP CENTER                       ║
╠══════════════════════════════════════════════════════════════╣
║  [01] Browser, Office & PDF                                 ║
║  [02] Graphics: GIMP, Inkscape, ImageMagick                 ║
║  [03] Multimedia: VLC, FFmpeg, Audacity                     ║
║  [04] Programming: GCC, CMake, Python, GDB                  ║
║  [05] Web Development: PHP, Composer, Node.js               ║
║  [06] Web Server: Apache, MariaDB, phpMyAdmin               ║
║  [07] Extra Fonts                                           ║
║  [08] Install ALL App Groups                                ║
║  [00] Back / Skip                                           ║
╚══════════════════════════════════════════════════════════════╝
APP
  printf "%b" "$Y Select groups (comma separated, e.g. 01,03,05): $R"
  read -r choice
  case "$choice" in 8|08|all|ALL) choice="01,02,03,04,05,06,07";; 0|00|"") return 0;; esac
  case ",$choice," in *,01,*) install_group "Browser, Office and PDF" firefox-esr libreoffice libreoffice-gtk3 evince atril;; esac
  case ",$choice," in *,02,*) install_group "Graphics" gimp inkscape imagemagick;; esac
  case ",$choice," in *,03,*) install_group "Multimedia" vlc ffmpeg audacity;; esac
  case ",$choice," in *,04,*) install_group "Programming toolchain" build-essential gcc g++ make cmake pkg-config gdb python3 python3-pip python3-venv python3-dev;; esac
  case ",$choice," in *,05,*) install_group "Web development runtimes" php-cli php-common php-curl php-gd php-mbstring php-xml php-zip php-mysql php-sqlite3 php-intl composer nodejs npm;; esac
  case ",$choice," in *,06,*) install_group "Web server and database" apache2 mariadb-server mariadb-client phpmyadmin;; esac
  case ",$choice," in *,07,*) install_group "Extra fonts" fonts-noto-extra fonts-kacst fonts-khmeros fonts-sil-gentium;; esac
}
full_apps(){
  install_group "Browser, Office and PDF" firefox-esr libreoffice libreoffice-gtk3 evince atril
  install_group "Graphics" gimp inkscape imagemagick
  install_group "Multimedia" vlc ffmpeg audacity
  install_group "Programming toolchain" build-essential gcc g++ make cmake pkg-config gdb python3 python3-pip python3-venv python3-dev
  install_group "Web development runtimes" php-cli php-common php-curl php-gd php-mbstring php-xml php-zip php-mysql php-sqlite3 php-intl composer nodejs npm
  install_group "Web server and database" apache2 mariadb-server mariadb-client phpmyadmin
  install_group "Extra fonts" fonts-noto-extra fonts-kacst fonts-khmeros fonts-sil-gentium
}
install_desktop_commands(){
  run_step "Install desktop start/stop commands"
  local bin="$HOME/bin"
  local base="https://raw.githubusercontent.com/1ovimani/-HackLab-Termux/main"
  mkdir -p "$bin"
  if curl -fsSL "$base/desktop-start" -o "$bin/desktop-start"; then
    chmod +x "$bin/desktop-start"
    ln -sf "$bin/desktop-start" "$bin/start-desktop"
    ok "start-desktop command installed"
  else
    warn "Could not download desktop-start."
    failed=$((failed+1))
  fi
  if curl -fsSL "$base/desktop-stop" -o "$bin/desktop-stop"; then
    chmod +x "$bin/desktop-stop"
    ln -sf "$bin/desktop-stop" "$bin/stop-desktop"
    ok "stop-desktop command installed"
  else
    warn "Could not download desktop-stop."
    failed=$((failed+1))
  fi
  if ! grep -qxF 'export PATH="$HOME/bin:$PATH"' "$HOME/.bashrc" 2>/dev/null; then
    printf '\nexport PATH="$HOME/bin:$PATH"\n' >> "$HOME/.bashrc"
  fi
  export PATH="$bin:$PATH"
  ok "Desktop command shortcuts are ready."
}
finish(){
  run_step "Final configuration and checks"
  install_desktop_commands
  storage_panel
  if command -v pulseaudio >/dev/null 2>&1; then
    pulseaudio --check >/dev/null 2>&1 || pulseaudio --start --exit-idle-time=-1 --load="module-native-protocol-tcp auth-ip-acl=127.0.0.1" || warn "PulseAudio start failed."
  fi
  debian dpkg --print-architecture
  debian bash -lc 'command -v startxfce4; python3 --version 2>/dev/null; php -v 2>/dev/null | head -n 1; apache2 -v 2>/dev/null | head -n 1; mariadb --version 2>/dev/null | head -n 1'
  echo
  printf "%b\n" "$G━━━━━━━━ INSTALLATION FINISHED ━━━━━━━━$R"
  echo "Package groups with errors: $failed"
  echo "Full log: $LOG_FILE"
  warn "Install/open the Termux:X11 Android APK separately if not already installed."
  echo "Quick commands are installed:"
  echo "  start-desktop  - Start Debian XFCE + Termux:X11"
  echo "  stop-desktop   - Stop XFCE + Termux:X11"
  echo
  printf "%b\\n" "$G Launching HACKLAB Debian Desktop Manager...$R"
  local manager="$HOME/debian-desktop-setup.sh"
  if [ ! -f "$manager" ]; then
    info "Downloading Debian Desktop Manager..."
    curl -fsSL "https://raw.githubusercontent.com/1ovimani/-HackLab-Termux/main/debian-desktop-setup.sh" -o "$manager" || {
      warn "Could not download Debian Desktop Manager. Run it manually later."
      return 0
    }
  fi
  chmod +x "$manager"
  bash "$manager"
}
box_row(){
  local color="$1" value="$2" inner="$3"
  printf "%b║%b%-*.*s%b║%b\n" "$C" "$color" "$inner" "$inner" "$value" "$R" "$C"
}
main(){
  local mode cols width inner border
  clear 2>/dev/null || true
  cols="$(tput cols 2>/dev/null || printf '48')"
  [[ "$cols" =~ ^[0-9]+$ ]] || cols=48
  width=$((cols-2)); [ "$width" -gt 58 ] && width=58; [ "$width" -lt 32 ] && width=32
  inner=$((width-2))
  border=""; for ((i=0;i<inner;i++)); do border+="═"; done
  printf "%b\n" "$C"
  cat <<'BANNER'
██╗  ██╗ █████╗  ██████╗██╗  ██╗██╗      █████╗ ██████╗
██║  ██║██╔══██╗██╔════╝██║ ██╔╝██║     ██╔══██╗██╔══██╗
███████║███████║██║     █████╗  ██║     ███████║██████╔╝
██╔══██║██╔══██║██║     ██║  ██╗██║     ██╔══██╗██╔══██╗
██║  ██║██║  ██║╚██████╗██║  ██╗███████╗██║  ██║██████╔╝
╚═╝  ╚═╝╚═╝  ╚═╝ ╚═════╝╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝╚═════╝
BANNER
  printf "%b\n" "$C       A - T O - Z   L I N U X   W O R K S T A T I O N$R"
  printf "%b\n" "$C╔${border}╗$R"
  box_row "$G" " HACKLAB PREMIUM INSTALLATION CONTROL CENTER" "$inner"
  printf "%b\n" "$C╠${border}╣$R"
  box_row "$G" " [01] SYSTEM ONLY" "$inner"
  box_row "$C" "      Debian + XFCE + X11 + Audio + Core Utilities" "$inner"
  box_row "$G" " [02] FULL FEATURES" "$inner"
  box_row "$C" "      System + All Applications" "$inner"
  box_row "$G" " [03] SYSTEM + CHOOSE APPS" "$inner"
  box_row "$C" "      Install system, then select app categories" "$inner"
  box_row "$G" " [04] APP CENTER" "$inner"
  box_row "$C" "      Add applications later to existing Debian" "$inner"
  box_row "$RED" " [00] EXIT" "$inner"
  printf "%b\n" "$C╚${border}╝$R"
  printf "%b\n" "$Y Developer: MD. SHARIFUL ISLAM | HACKLAB$R"
  printf "%b\n" "$C Log: $LOG_FILE$R"
  storage_panel
  printf "%b" "$C HACKLAB >> $R"
  read -r mode
  case "$mode" in
    0|00) exit 0;;
    1|01|2|02|3|03)
      printf "%b" "$Y Continue? [y/N]: $R"; read -r answer
      case "$answer" in y|Y|yes|YES) ;; *) echo "Cancelled."; exit 0;; esac
      case "$mode" in 1|01) required=$((4*1024*1024*1024));; *) required=$((12*1024*1024*1024));; esac
      storage_check "$required" || { warn "Cancelled: insufficient storage."; exit 0; }
      system_setup || { echo "System installation failed. Log: $LOG_FILE"; exit 1; }
      case "$mode" in 2|02) full_apps;; esac
      case "$mode" in 3|03) install_apps;; esac
      finish;;
    4|04)
      if ! proot-distro login "$DISTRO" -- /bin/true >/dev/null 2>&1; then
        echo "Debian is not installed. Run System Only first."; exit 1
      fi
      install_apps
      finish;;
    *) warn "Invalid selection."; sleep 1; main;;
  esac
}
main
