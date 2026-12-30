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

R='\033[0m'; G='\033[1;32m'; Y='\033[1;33m'; C='\033[1;36m'; RED='\033[1;31m'
step=0; failed=0; skipped=0
say(){ printf "%b\n" "$C[HACKLAB]$R $*"; }
ok(){ printf "%b\n" "$G[ OK ]$R $*"; }
warn(){ printf "%b\n" "$Y[WARN]$R $*"; }
bad(){ printf "%b\\n" "$RED[FAIL]$R $*"; }
run_step(){
  step=$((step+1)); printf "\n%b\n" "$C━━━━━━━━ STEP $step: $* ━━━━━━━━$R"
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
need_termux
clear 2>/dev/null || true
printf "%b\n" "$C"
cat <<'ART'
 _   _    _    ____ _  __ _        _
| | | |  / \  / ___| |/ /| |      / \
| |_| | / _ \| |   | ' / | |     / _ \
|  _  |/ ___ \ |___| . \ | |___ / ___ \
|_| |_/_/   \_\____|_|\_\|_____/_/   \_\
       A-to-Z LINUX WORKSTATION INSTALLER
ART
printf "%b\n" "$R"
echo "Developer: MD. SHARIFUL ISLAM | HACKLAB"
echo "Log file: $LOG_FILE"
echo
warn "This installs a large desktop and development suite; several GB and stable internet are recommended."
warn "Termux:X11 Android APK must be installed separately from the official project release."
printf "Continue? [y/N]: "; read -r answer
case "$answer" in y|Y|yes|YES) ;; *) echo "Cancelled."; exit 0;; esac

run_step "Detect architecture and prepare Termux"
detect_arch
pkg update -y || { echo "Termux package update failed."; exit 1; }
pkg upgrade -y || warn "Termux upgrade reported errors."
host_pkg proot-distro pulseaudio termux-tools wget curl git nano procps coreutils openssh
pkg install -y x11-repo || warn "Could not enable x11-repo."
host_pkg termux-x11-nightly

run_step "Install or reuse Debian rootfs"
if proot-distro login "$DISTRO" -- /bin/true >/dev/null 2>&1; then
  ok "Existing Debian detected; preserving it."
else
  proot-distro install "$DISTRO" || { echo "Debian installation failed."; exit 1; }
fi
actual="$(debian dpkg --print-architecture 2>/dev/null)" || { echo "Cannot access Debian."; exit 1; }
if [ "$actual" != "$EXPECTED" ]; then
  echo "Architecture mismatch: Termux target=$EXPECTED, Debian=$actual. Existing rootfs preserved; stopping."
  exit 1
fi
ok "Debian architecture verified: $actual"

run_step "Update Debian and install XFCE desktop"
debian apt-get update || { echo "Debian apt update failed."; exit 1; }
debian env DEBIAN_FRONTEND=noninteractive apt-get upgrade -y || warn "Debian upgrade reported errors."
install_group "XFCE and X11 desktop" xfce4 xfce4-goodies dbus-x11 dbus-x11 x11-xserver-utils xauth xfonts-base xfce4-terminal thunar thunar-volman file-roller mousepad ristretto pavucontrol
install_group "Fonts and locale support" locales fonts-noto fonts-noto-core fonts-noto-cjk fonts-noto-color-emoji fonts-liberation fonts-dejavu-core fonts-freefont-ttf fonts-noto-extra fonts-kacst fonts-khmeros fonts-sil-gentium

run_step "Install browser, office and document tools"
install_group "Browser and office suite" firefox-esr libreoffice libreoffice-gtk3 evince atril

run_step "Install graphics, media and creative tools"
install_group "Graphics and image tools" gimp inkscape imagemagick
install_group "Audio and video tools" vlc ffmpeg audacity

run_step "Install programming and developer toolchain"
install_group "Build and source tools" build-essential gcc g++ make cmake pkg-config git gdb
install_group "Python environment" python3 python3-pip python3-venv python3-dev
install_group "Web development runtimes" php-cli php-common php-curl php-gd php-mbstring php-xml php-zip php-mysql php-sqlite3 php-intl composer nodejs npm
install_group "Network and admin utilities" openssh-client rsync wget curl unzip zip p7zip-full htop btop tree jq net-tools dnsutils

run_step "Install Apache, MariaDB and database tools"
install_group "Web server and database" apache2 mariadb-server mariadb-client
install_group "Database browser and PHP tooling" phpmyadmin

run_step "Configure locale, desktop environment and audio"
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

run_step "Start and verify services"
debian service mariadb start || warn "MariaDB could not start automatically in PRoot; start it from the manager when needed."
debian service apache2 start || warn "Apache could not start automatically in PRoot; start it from the manager when needed."
if command -v pulseaudio >/dev/null 2>&1; then
  pulseaudio --check >/dev/null 2>&1 || pulseaudio --start --exit-idle-time=-1 --load="module-native-protocol-tcp auth-ip-acl=127.0.0.1" || warn "PulseAudio start failed."
fi
debian dpkg --print-architecture
debian bash -lc 'command -v startxfce4; php -v 2>/dev/null | head -n 1; python3 --version; apache2 -v 2>/dev/null | head -n 1; mariadb --version 2>/dev/null | head -n 1'

echo
printf "%b\n" "$G━━━━━━━━ INSTALLATION FINISHED ━━━━━━━━$R"
echo "Steps completed: $step"
echo "Package groups with errors: $failed"
echo "Full log: $LOG_FILE"
echo
warn "Install/open the Termux:X11 Android APK separately if not already installed."
echo "To start XFCE later:"
echo "  pulseaudio --start --exit-idle-time=-1"
echo "  termux-x11 :1 &"
echo "  proot-distro login debian --shared-tmp -- bash -lc 'export DISPLAY=:1 PULSE_SERVER=tcp:127.0.0.1:4713; mkdir -p /tmp/runtime-root; chmod 700 /tmp/runtime-root; dbus-launch --exit-with-session startxfce4'"
echo
echo "Developer: MD. SHARIFUL ISLAM | github.com/1ovimani"
