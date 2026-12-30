#!/data/data/com.termux/files/usr/bin/bash
# HackLab Debian Desktop Setup | Developer: Md. Shariful Islam
# GitHub: https://github.com/1ovimani
# YouTube: https://youtube.com/@kheyatori-2151
# Facebook: https://www.facebook.com/ras.sharif
# TikTok: https://www.tiktok.com/@1ovimani
# Telegram: https://t.me/msi_bg
set -u
DISTRO=debian
DISPLAY_NUM=:1
PULSE_ADDR=tcp:127.0.0.1:4713
CYAN='\033[1;36m'; GREEN='\033[1;32m'; YELLOW='\033[1;33m'
RED='\033[1;31m'; MAGENTA='\033[1;35m'; WHITE='\033[1;37m'; RESET='\033[0m'
line(){ printf "%b\n" "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"; }
ok(){ printf "%b\n" "${GREEN}[✓] $* ${RESET}"; }
info(){ printf "%b\n" "${CYAN}[i] $* ${RESET}"; }
warn(){ printf "%b\n" "${YELLOW}[!] $* ${RESET}"; }
fail(){ printf "%b\n" "${RED}[✗] $* ${RESET}"; }
pause(){ printf "\n%b" "${YELLOW}Enter চাপুন...${RESET}"; read -r _; }
banner(){
 clear 2>/dev/null || true
 printf "%b\n" "$MAGENTA"
 cat <<'ART'
+--------------------------------------------------+
|                                                  |
|  H   H   AAAAA   CCCCC  K   K  L      AAAAA  B   |
|  H   H   A   A  C      K  K   L      A   A  B   |
|  HHHHH   AAAAA  C      KKK    L      AAAAA  BBB |
|  H   H   A   A  C      K  K   L      A   A  B   |
|  H   H   A   A   CCCCC K   K  LLLLL  A   A  BBB |
|                                                  |
|              DEBIAN DESKTOP EDITION              |
+--------------------------------------------------+
ART
 printf "%b\n" "${RESET}${WHITE}Developer: Md. Shariful Islam | HackLab${RESET}"
 line
}
need_termux(){
 [ -d /data/data/com.termux/files/usr ] || { fail "Termux-এর ভিতরে চালাও।"; exit 1; }
}
detect_arch(){
 TERMUX_ARCH="$(dpkg --print-architecture 2>/dev/null || uname -m)"
 case "$TERMUX_ARCH" in
  aarch64|arm64) EXPECTED_DEB_ARCH=arm64; ARCH_BITS=64;;
  arm|armhf|armv7l) EXPECTED_DEB_ARCH=armhf; ARCH_BITS=32;;
  x86_64|amd64) EXPECTED_DEB_ARCH=amd64; ARCH_BITS=64;;
  i686|i386) EXPECTED_DEB_ARCH=i386; ARCH_BITS=32;;
  *) fail "Unsupported Termux architecture: $TERMUX_ARCH"; return 1;;
 esac
 info "Detected Termux architecture: $TERMUX_ARCH ($ARCH_BITS-bit)"
}
debian(){ proot-distro login "$DISTRO" --shared-tmp -- "$@"; }
verify_debian_arch(){
 DEB_ARCH="$(debian dpkg --print-architecture 2>/dev/null)" || return 1
 info "Debian architecture: $DEB_ARCH"
 if [ "$DEB_ARCH" != "$EXPECTED_DEB_ARCH" ]; then
  fail "Architecture mismatch! Termux=$EXPECTED_DEB_ARCH, Debian=$DEB_ARCH"
  warn "এই Debian rootfs মুছে না ফেলে আগে architecture mismatch সমাধান করো।"
  return 1
 fi
 ok "Architecture verified: $DEB_ARCH ($ARCH_BITS-bit)"
}
host_packages(){
 info "Termux packages প্রস্তুত..."
 pkg update -y && pkg install -y proot-distro pulseaudio termux-tools wget curl nano
}
install_x11_package(){
 info "Termux:X11 package ইনস্টল..."
 pkg install -y x11-repo && pkg install -y termux-x11-nightly || {
  warn "Termux:X11 Android APK আলাদাভাবে ইনস্টল করতে হবে।"; return 1;
 }
}
install_optional(){
 for p in "$@"; do
  debian env DEBIAN_FRONTEND=noninteractive apt-get install -y "$p" >/dev/null 2>&1    && ok "Installed: $p" || warn "Skipped (not available): $p"
 done
}
debian_install(){
 info "Debian 12 rootfs প্রস্তুত..."
 if ! proot-distro list 2>/dev/null | grep -qi debian; then
  proot-distro install debian || return 1
 fi
 verify_debian_arch || return 1
 debian apt-get update || return 1
 info "Core XFCE, audio ও fonts install হচ্ছে..."
 debian env DEBIAN_FRONTEND=noninteractive apt-get install -y   xfce4 xfce4-goodies dbus-x11 x11-xserver-utils xauth xfonts-base   pulseaudio pulseaudio-utils pavucontrol locales   fonts-noto fonts-noto-core fonts-noto-cjk fonts-noto-color-emoji   fonts-liberation fonts-dejavu-core fonts-freefont-ttf || return 1
 info "Optional apps ও utilities architecture অনুযায়ী একে একে install হচ্ছে..."
 install_optional firefox-esr thunar thunar-volman file-roller mousepad ristretto \
  xfce4-terminal htop btop git curl wget nano vim less unzip zip p7zip-full \
  build-essential python3 python3-pip python3-venv php-cli python-is-python3 \
  fonts-noto-extra fonts-kacst fonts-khmeros fonts-sil-gentium
 debian bash -lc "sed -i 's/^# *en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen; sed -i 's/^# *bn_BD.UTF-8 UTF-8/bn_BD.UTF-8 UTF-8/' /etc/locale.gen; locale-gen || true; fc-cache -f || true"
 debian bash -lc "cat > /etc/profile.d/hacklab-desktop.sh <<'EOF'
export DISPLAY=:1
export PULSE_SERVER=tcp:127.0.0.1:4713
export XDG_RUNTIME_DIR=/tmp/runtime-root
EOF
chmod 644 /etc/profile.d/hacklab-desktop.sh"
 ok "Debian Desktop package setup সম্পন্ন।"
}
audio_start(){
 if command -v pulseaudio >/dev/null 2>&1; then
  pulseaudio --check >/dev/null 2>&1 || pulseaudio --start --exit-idle-time=-1 --load="module-native-protocol-tcp auth-ip-acl=127.0.0.1" >/dev/null 2>&1
  ok "PulseAudio চালুর চেষ্টা করা হয়েছে।"
 else warn "Termux pulseaudio নেই।"; fi
}
start_desktop(){
 banner
 command -v termux-x11 >/dev/null 2>&1 || { warn "termux-x11 command নেই; X11 APK ও package install করো।"; pause; return; }
 audio_start
 info "Termux:X11 display $DISPLAY_NUM চালু হচ্ছে..."
 termux-x11 "$DISPLAY_NUM" >/dev/null 2>&1 &
 sleep 2
 debian env DISPLAY="$DISPLAY_NUM" PULSE_SERVER="$PULSE_ADDR" XDG_RUNTIME_DIR=/tmp/runtime-root \
  bash -lc 'mkdir -p "$XDG_RUNTIME_DIR"; chmod 700 "$XDG_RUNTIME_DIR"; dbus-launch --exit-with-session startxfce4'
}
stop_desktop(){
 pkill -f 'startxfce4|xfce4-session' 2>/dev/null || true
 pkill -f 'termux-x11 :1' 2>/dev/null || true
 ok "Desktop বন্ধ করার command পাঠানো হয়েছে।"
}
audio_test(){ banner; audio_start; debian env PULSE_SERVER="$PULSE_ADDR" pactl info || warn "Audio connection হয়নি।"; pause; }
repair(){
 banner; debian apt-get update && debian env DEBIAN_FRONTEND=noninteractive apt-get install -f -y
 debian bash -lc 'dpkg --configure -a || true; fc-cache -f'
 ok "Repair ধাপ শেষ।"; pause
}
update_all(){
 banner; host_packages || warn "Termux update-এ সমস্যা হয়েছে।"
 debian apt-get update && debian env DEBIAN_FRONTEND=noninteractive apt-get upgrade -y
 ok "Update ধাপ শেষ।"; pause
}
full_setup(){
 banner
 detect_arch || { pause; return; }
 warn "কয়েক GB storage ও ইন্টারনেট প্রয়োজন হতে পারে।"
 printf "%b" "${WHITE}Detected: $TERMUX_ARCH / $EXPECTED_DEB_ARCH ($ARCH_BITS-bit). Continue? [y/N]: ${RESET}"
 read -r answer
 case "$answer" in y|Y|yes|YES) ;; *) info "বাতিল।"; pause; return;; esac
 host_packages || { fail "Termux dependency install ব্যর্থ।"; pause; return; }
 debian_install || { fail "Setup সম্পূর্ণ হয়নি। Repair অপশন চালাও।"; pause; return; }
 ok "FULL SETUP COMPLETE!"
 info "Termux:X11 Android APK আলাদাভাবে ইনস্টল থাকতে হবে।"
 pause
}
main_menu(){
 need_termux
 while true; do
  banner
  printf "%b\n" "${GREEN}[1]${WHITE} Full Auto Debian Desktop Setup (32/64-bit detect)"
  printf "%b\n" "${GREEN}[2]${WHITE} Start XFCE Desktop + Audio"
  printf "%b\n" "${GREEN}[3]${WHITE} Stop Desktop"
  printf "%b\n" "${GREEN}[4]${WHITE} Audio Connection Test"
  printf "%b\n" "${GREEN}[5]${WHITE} Repair Desktop Packages"
  printf "%b\n" "${GREEN}[6]${WHITE} Update Termux + Debian"
  printf "%b\n" "${GREEN}[7]${WHITE} Install/Update Termux:X11 Package"
  printf "%b\n" "${GREEN}[8]${WHITE} Show Architecture / Setup Info"
  printf "%b\n" "${RED}[0]${WHITE} Exit"
  line
  printf "%b" "${CYAN}Select option [0-8]: ${RESET}"; read -r choice
  case "$choice" in
   1) full_setup;; 2) start_desktop;; 3) stop_desktop; pause;;
   4) audio_test;; 5) repair;; 6) update_all;;
   7) banner; install_x11_package; pause;;
   8) banner; detect_arch || true; debian dpkg --print-architecture 2>/dev/null || true; printf "Developer: Md. Shariful Islam\n"; pause;;
   0) ok "HackLab-এর সঙ্গে থাকার জন্য ধন্যবাদ!"; exit 0;;
   *) warn "সঠিক option নির্বাচন করো।"; sleep 1;;
  esac
 done
}
main_menu
