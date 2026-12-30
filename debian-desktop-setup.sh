#!/data/data/com.termux/files/usr/bin/bash
# HackLab Debian Desktop Setup
# Developer: Md. Shariful Islam
# GitHub: https://github.com/1ovimani
# YouTube: https://youtube.com/@kheyatori-2151
# Facebook: https://www.facebook.com/ras.sharif
# TikTok: https://www.tiktok.com/@1ovimani
# Telegram: https://t.me/msi_bg
set -u
DISTRO="debian"; DISPLAY_NUM=":1"; PULSE_ADDR="tcp:127.0.0.1:4713"
BLUE='\033[1;34m'; CYAN='\033[1;36m'; GREEN='\033[1;32m'
YELLOW='\033[1;33m'; RED='\033[1;31m'; MAGENTA='\033[1;35m'
WHITE='\033[1;37m'; RESET='\033[0m'
line(){ printf "\${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\${RESET}\n"; }
ok(){ printf "\${GREEN}[✓] %s\${RESET}\n" "$*"; }
info(){ printf "\${CYAN}[i] %s\${RESET}\n" "$*"; }
warn(){ printf "\${YELLOW}[!] %s\${RESET}\n" "$*"; }
fail(){ printf "\${RED}[✗] %s\${RESET}\n" "$*"; }
pause(){ printf "\n\${YELLOW}Enter চাপুন...\${RESET}"; read -r _; }
banner(){
 clear 2>/dev/null || true
 printf "\${MAGENTA}"
 cat <<'ART'
 _   _   _    ____ _  __    _    ____  
| | | | / \  / ___| |/ /   / \  | __ ) 
| |_| |/ _ \| |   | ' /   / _ \ |  _ \ 
|  _  / ___ \ |___| . \  / ___ \| |_) |
|_| |_/_/   \_\____|_|\_\/_/   \_\____/
          DEBIAN DESKTOP EDITION
ART
 printf "\${RESET}\${WHITE}Developer: Md. Shariful Islam  |  HackLab Project\${RESET}\n"
 line
}
need_termux(){
 [ -d "/data/data/com.termux/files/usr" ] || { fail "এই স্ক্রিপ্টটি Android Termux-এর ভিতরে চালাতে হবে।"; exit 1; }
}
debian(){ proot-distro login "$DISTRO" --shared-tmp -- "$@"; }
host_packages(){
 info "Termux packages প্রস্তুত করা হচ্ছে..."
 pkg update -y && pkg install -y proot-distro pulseaudio termux-tools wget curl nano
}
install_x11_package(){
 info "Termux:X11 package ইনস্টল করার চেষ্টা..."
 pkg install -y x11-repo && pkg install -y termux-x11-nightly || {
  warn "Termux:X11 APK আলাদাভাবে ইনস্টল করে আবার চেষ্টা করো।"; return 1;
 }
}
debian_install(){
 info "Debian 12 ইনস্টল/প্রস্তুত করা হচ্ছে..."
 if ! proot-distro list 2>/dev/null | grep -qi 'debian'; then proot-distro install debian || return 1; fi
 debian apt-get update || return 1
 info "Desktop, audio, font ও utility packages ইনস্টল হচ্ছে..."
 debian env DEBIAN_FRONTEND=noninteractive apt-get install -y \
  xfce4 xfce4-goodies dbus-x11 x11-xserver-utils xauth xfonts-base \
  pulseaudio pulseaudio-utils pavucontrol \
  fonts-noto fonts-noto-core fonts-noto-extra fonts-noto-cjk fonts-noto-color-emoji \
  fonts-liberation fonts-dejavu-core fonts-freefont-ttf fonts-kacst fonts-khmeros \
  fonts-sil-gentium locales || return 1
 debian env DEBIAN_FRONTEND=noninteractive apt-get install -y \
  firefox-esr thunar thunar-volman file-roller mousepad ristretto xfce4-terminal \
  htop btop git curl wget nano vim less unzip zip p7zip-full \
  build-essential python3 python3-pip python3-venv php-cli python-is-python3 || warn "কিছু অতিরিক্ত utility install হয়নি।"
 debian bash -lc "sed -i 's/^# *en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen; sed -i 's/^# *bn_BD.UTF-8 UTF-8/bn_BD.UTF-8 UTF-8/' /etc/locale.gen; locale-gen || true; fc-cache -f || true"
 debian bash -lc "cat > /etc/profile.d/hacklab-desktop.sh <<'EOF'
export DISPLAY=:1
export PULSE_SERVER=tcp:127.0.0.1:4713
export XDG_RUNTIME_DIR=/tmp/runtime-root
EOF
chmod 644 /etc/profile.d/hacklab-desktop.sh"
 ok "Debian Desktop packages install সম্পন্ন।"
}
audio_start(){
 if command -v pulseaudio >/dev/null 2>&1; then
  pulseaudio --check >/dev/null 2>&1 || pulseaudio --start --exit-idle-time=-1 --load="module-native-protocol-tcp auth-ip-acl=127.0.0.1" >/dev/null 2>&1
  ok "Termux PulseAudio চালু করার চেষ্টা করা হয়েছে।"
 else warn "Termux-এ pulseaudio নেই।"; fi
}
start_desktop(){
 banner
 if ! command -v termux-x11 >/dev/null 2>&1; then
  warn "Termux:X11 command পাওয়া যায়নি। APK ও package ইনস্টল করে আবার চেষ্টা করো।"; pause; return
 fi
 audio_start
 info "Termux:X11 display \${DISPLAY_NUM} চালু হচ্ছে..."
 termux-x11 "$DISPLAY_NUM" >/dev/null 2>&1 &
 sleep 2
 info "XFCE Desktop চালু হচ্ছে..."
 debian env DISPLAY="$DISPLAY_NUM" PULSE_SERVER="$PULSE_ADDR" XDG_RUNTIME_DIR=/tmp/runtime-root \
  bash -lc 'mkdir -p "$XDG_RUNTIME_DIR"; chmod 700 "$XDG_RUNTIME_DIR"; dbus-launch --exit-with-session startxfce4'
}
stop_desktop(){
 pkill -f 'startxfce4|xfce4-session' 2>/dev/null || true
 pkill -f 'termux-x11 :1' 2>/dev/null || true
 ok "Desktop বন্ধ করার command পাঠানো হয়েছে।"
}
audio_test(){
 banner; audio_start
 info "PulseAudio connection পরীক্ষা..."
 debian env PULSE_SERVER="$PULSE_ADDR" pactl info || warn "Audio server-এ সংযোগ হয়নি।"
 pause
}
repair(){
 banner; info "Desktop package repair..."
 debian apt-get update && debian env DEBIAN_FRONTEND=noninteractive apt-get install -f -y
 debian bash -lc 'fc-cache -f; dpkg --configure -a || true'
 ok "Repair ধাপ শেষ।"; pause
}
update_all(){
 banner; host_packages || warn "Termux update-এ সমস্যা হয়েছে।"
 debian apt-get update && debian env DEBIAN_FRONTEND=noninteractive apt-get upgrade -y
 ok "Update ধাপ শেষ।"; pause
}
full_setup(){
 banner
 warn "ইন্টারনেট ও পর্যাপ্ত storage দরকার; Desktop, Firefox ও fonts-এর জন্য কয়েক GB লাগতে পারে।"
 printf "\${WHITE}Full setup শুরু করব? [y/N]: \${RESET}"; read -r answer
 case "$answer" in y|Y|yes|YES) ;; *) info "বাতিল করা হয়েছে।"; pause; return;; esac
 host_packages || { fail "Termux dependency install ব্যর্থ।"; pause; return; }
 debian_install || { fail "Debian Desktop setup সম্পূর্ণ হয়নি। Repair অপশন চালাও।"; pause; return; }
 ok "FULL SETUP COMPLETE!"
 info "Termux:X11 Android app ইনস্টল থাকা প্রয়োজন।"
 info "Desktop চালু করতে Main Menu থেকে Start Desktop বেছে নাও।"; pause
}
main_menu(){
 need_termux
 while true; do
  banner
  printf "\${GREEN} [1]\${WHITE} Full Debian Desktop Setup\n"
  printf "\${GREEN} [2]\${WHITE} Start XFCE Desktop + Audio\n"
  printf "\${GREEN} [3]\${WHITE} Stop Desktop\n"
  printf "\${GREEN} [4]\${WHITE} Audio Connection Test\n"
  printf "\${GREEN} [5]\${WHITE} Repair Desktop Packages\n"
  printf "\${GREEN} [6]\${WHITE} Update Termux + Debian\n"
  printf "\${GREEN} [7]\${WHITE} Install/Update Termux:X11 Package\n"
  printf "\${GREEN} [8]\${WHITE} Show Setup Information\n"
  printf "\${RED} [0]\${WHITE} Exit\n"; line
  printf "\${CYAN}Select option [0-8]: \${RESET}"; read -r choice
  case "$choice" in
   1) full_setup;; 2) start_desktop;; 3) stop_desktop; pause;;
   4) audio_test;; 5) repair;; 6) update_all;;
   7) banner; install_x11_package; pause;;
   8) banner; printf "Distro: Debian 12 (proot-distro)\nDisplay: %s\nAudio: %s\nDeveloper: Md. Shariful Islam\nGitHub: https://github.com/1ovimani\n" "$DISPLAY_NUM" "$PULSE_ADDR"; pause;;
   0) printf "\${GREEN}HackLab-এর সঙ্গে থাকার জন্য ধন্যবাদ!\${RESET}\n"; exit 0;;
   *) warn "সঠিক option নির্বাচন করো।"; sleep 1;;
  esac
 done
}
main_menu
