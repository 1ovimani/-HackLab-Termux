#!/data/data/com.termux/files/usr/bin/bash
# HACKLAB DEBIAN DESKTOP MANAGER - PREMIUM ANSI EDITION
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

RESET='\033[0m'; BOLD='\033[1m'; DIM='\033[2m'
RED='\033[1;31m'; GREEN='\033[1;32m'; YELLOW='\033[1;33m'
CYAN='\033[1;36m'; WHITE='\033[1;37m'

clear_screen(){ clear 2>/dev/null || true; }
line(){ printf "%b\n" "$CYAN━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$RESET"; }
success(){ printf "%b\n" "$GREEN  [✓] $*$RESET"; }
info(){ printf "%b\n" "$CYAN  [i] $*$RESET"; }
warning(){ printf "%b\n" "$YELLOW  [!] $*$RESET"; }
error(){ printf "%b\n" "$RED  [✗] $*$RESET"; }
pause(){ printf "\n%b" "$YELLOW  Press ENTER to continue...$RESET"; read -r _; }

confirm(){
    local answer
    printf "%b" "$YELLOW  $1 [y/N]: $RESET"
    read -r answer
    case "$answer" in y|Y|yes|YES) return 0;; *) return 1;; esac
}

logo(){
    printf "%b" "$CYAN$BOLD"
    cat <<'ART'
██╗  ██╗ █████╗  ██████╗██╗  ██╗██╗      █████╗ ██████╗
██║  ██║██╔══██╗██╔════╝██║ ██╔╝██║     ██╔══██╗██╔══██╗
███████║███████║██║     █████╗  ██║     ███████║██████╔╝
██╔══██║██╔══██║██║     ██╔═██╗ ██║     ██╔══██║██╔══██╗
██║  ██║██║  ██║╚██████╗██║  ██╗███████╗██║  ██║██████╔╝
╚═╝  ╚═╝╚═╝  ╚═╝ ╚═════╝╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝╚═════╝

          D E B I A N   D E S K T O P
ART
    printf "%b" "$RESET"
}
header(){
    clear_screen
    logo
    printf "%b\n" "$WHITE$BOLD  HACKLAB DEBIAN DESKTOP MANAGER$RESET"
    printf "%b\n" "$DIM  Premium ANSI Terminal Edition$RESET"
    line
}

need_termux(){
    if [ ! -d /data/data/com.termux/files/usr ]; then
        error "Run this script inside Termux."
        exit 1
    fi
}

install_desktop_shortcuts(){
    mkdir -p "$HOME/bin"
    local base="https://raw.githubusercontent.com/1ovimani/-HackLab-Termux/main"
    if [ ! -x "$HOME/bin/desktop-start" ]; then
        curl -fsSL "$base/desktop-start" -o "$HOME/bin/desktop-start" 2>/dev/null || warning "Could not download desktop-start."
        chmod +x "$HOME/bin/desktop-start" 2>/dev/null || true
    fi
    if [ ! -x "$HOME/bin/desktop-stop" ]; then
        curl -fsSL "$base/desktop-stop" -o "$HOME/bin/desktop-stop" 2>/dev/null || warning "Could not download desktop-stop."
        chmod +x "$HOME/bin/desktop-stop" 2>/dev/null || true
    fi
    if [ -x "$HOME/bin/desktop-start" ]; then ln -sf "$HOME/bin/desktop-start" "$HOME/bin/start-desktop"; fi
    if [ -x "$HOME/bin/desktop-stop" ]; then ln -sf "$HOME/bin/desktop-stop" "$HOME/bin/stop-desktop"; fi
    if ! grep -qxF 'export PATH="$HOME/bin:$PATH"' "$HOME/.bashrc" 2>/dev/null; then
        printf '\nexport PATH="$HOME/bin:$PATH"\n' >> "$HOME/.bashrc"
    fi
}

detect_arch(){
    TERMUX_ARCH="$(dpkg --print-architecture 2>/dev/null || uname -m)"
    case "$TERMUX_ARCH" in
        aarch64|arm64) EXPECTED_DEB_ARCH=arm64; ARCH_BITS=64;;
        arm|armhf|armv7l) EXPECTED_DEB_ARCH=armhf; ARCH_BITS=32;;
        x86_64|amd64) EXPECTED_DEB_ARCH=amd64; ARCH_BITS=64;;
        i686|i386) EXPECTED_DEB_ARCH=i386; ARCH_BITS=32;;
        *) error "Unsupported architecture: $TERMUX_ARCH"; return 1;;
    esac
    success "Termux architecture: $TERMUX_ARCH"
    success "Debian target: $EXPECTED_DEB_ARCH ($ARCH_BITS-bit)"
}

debian(){ proot-distro login "$DISTRO" --shared-tmp -- "$@"; }
# Detect the container by attempting a harmless command inside it.
# This avoids grep/BusyBox formatting differences in "proot-distro list".
debian_exists(){
    proot-distro login "$DISTRO" -- /bin/true >/dev/null 2>&1
}
debian_ready(){
    debian_exists || return 1
    proot-distro login "$DISTRO" -- dpkg --print-architecture >/dev/null 2>&1
}

verify_debian_arch(){
    local deb_arch
    deb_arch="$(debian dpkg --print-architecture 2>/dev/null)" || {
        error "Cannot read Debian architecture."
        return 1
    }
    info "Installed Debian architecture: $deb_arch"
    if [ "$deb_arch" != "$EXPECTED_DEB_ARCH" ]; then
        error "Architecture mismatch: expected $EXPECTED_DEB_ARCH, found $deb_arch."
        warning "Existing Debian rootfs was not removed. Resolve mismatch first."
        return 1
    fi
    success "Architecture verification passed."
}

format_size(){
    awk -v n="$1" 'BEGIN {
        split("B KB MB GB TB", u, " "); i=1;
        while(n>=1024 && i<5){n/=1024;i++}
        printf "%.2f %s",n,u[i]
    }'
}

storage_info(){
    local total used available percent
    read -r total used available < <(df -Pk "$HOME" | awk 'NR==2{print $2*1024,$3*1024,$4*1024}')
    echo "  Total     : $(format_size "$total")"
    echo "  Used      : $(format_size "$used")"
    echo "  Available : $(format_size "$available")"
    if [ "$total" -gt 0 ]; then
        percent=$((used*100/total))
        echo "  Usage     : $percent%"
    fi
}

system_info(){
    header
    printf "%b\n" "$GREEN$BOLD  SYSTEM INFORMATION$RESET"
    line
    echo "  Platform       : Android / Termux"
    echo "  Termux arch    : $(dpkg --print-architecture 2>/dev/null || uname -m)"
    echo "  Kernel         : $(uname -r)"
    echo "  Bash           : $BASH_VERSION"
    echo "  Display        : $DISPLAY_NUM"
    echo "  Audio endpoint : $PULSE_ADDR"
    echo
    if detect_arch >/dev/null 2>&1; then
        echo "  Debian target  : $EXPECTED_DEB_ARCH ($ARCH_BITS-bit)"
    fi
    if debian_ready; then
        success "Debian rootfs is available."
        echo "  Debian arch    : $(debian dpkg --print-architecture 2>/dev/null)"
    else
        warning "Debian rootfs is not available or not accessible."
    fi
    echo
    printf "%b\n" "$GREEN  STORAGE$RESET"
    line
    storage_info
    echo
    printf "%b\n" "$WHITE  DEVELOPER CREDIT$RESET"
    echo "  MD. SHARIFUL ISLAM | HACKLAB"
    echo "  GitHub  : github.com/1ovimani"
    echo "  YouTube : youtube.com/@kheyatori-2151"
    echo "  Facebook: facebook.com/ras.sharif"
    echo "  TikTok  : tiktok.com/@1ovimani"
    echo "  Telegram: t.me/msi_bg"
    pause
}

host_packages(){
    info "Updating Termux package lists..."
    pkg update -y || return 1
    info "Installing Termux dependencies..."
    pkg install -y proot-distro pulseaudio termux-tools wget curl nano procps coreutils
}

install_x11_package(){
    header
    printf "%b\n" "$GREEN$BOLD  TERMUX:X11 INSTALLER$RESET"
    line
    warning "The Termux:X11 Android APK must also be installed separately."
    confirm "Install the Termux:X11 Termux package?" || return 0
    pkg install -y x11-repo || return 1
    pkg install -y termux-x11-nightly || { error "Could not install termux-x11-nightly."; return 1; }
    success "Termux:X11 package installed."
    pause
}

install_optional(){
    local package
    for package in "$@"; do
        printf "\n%b\n" "$CYAN  Installing: $package$RESET"
        if debian env DEBIAN_FRONTEND=noninteractive apt-get install -y "$package" >/dev/null 2>&1; then
            success "Installed: $package"
        else
            warning "Skipped (unavailable or failed): $package"
        fi
    done
}

debian_install(){
    info "Preparing Debian 12 rootfs..."
    if ! debian_exists; then
        proot-distro install debian || return 1
    else
        success "Existing Debian installation detected; keeping it."
    fi
    verify_debian_arch || return 1
    debian apt-get update || return 1

    info "Installing XFCE, X11, audio and core fonts..."
    debian env DEBIAN_FRONTEND=noninteractive apt-get install -y \
        xfce4 xfce4-goodies dbus-x11 x11-xserver-utils xauth xfonts-base \
        pulseaudio pulseaudio-utils pavucontrol locales \
        fonts-noto fonts-noto-core fonts-noto-cjk fonts-noto-color-emoji \
        fonts-liberation fonts-dejavu-core fonts-freefont-ttf || return 1

    info "Installing optional desktop applications and developer tools..."
    install_optional firefox-esr thunar thunar-volman file-roller mousepad ristretto \
        xfce4-terminal htop btop git curl wget nano vim less unzip zip p7zip-full \
        build-essential python3 python3-pip python3-venv php-cli python-is-python3 \
        fonts-noto-extra fonts-kacst fonts-khmeros fonts-sil-gentium

    info "Configuring locales and font cache..."
    debian bash -lc '
        sed -i "s/^# *en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/" /etc/locale.gen
        sed -i "s/^# *bn_BD.UTF-8 UTF-8/bn_BD.UTF-8 UTF-8/" /etc/locale.gen
        locale-gen || true
        fc-cache -f || true
    '

    info "Configuring desktop environment defaults..."
    debian bash -lc 'cat > /etc/profile.d/hacklab-desktop.sh <<'"'"'EOF'"'"'
export DISPLAY=:1
export PULSE_SERVER=tcp:127.0.0.1:4713
export XDG_RUNTIME_DIR=/tmp/runtime-root
EOF
chmod 644 /etc/profile.d/hacklab-desktop.sh'
    success "Debian Desktop package setup completed."
}

audio_start(){
    if ! command -v pulseaudio >/dev/null 2>&1; then
        warning "PulseAudio is not installed in Termux."
        return 1
    fi
    pulseaudio --check >/dev/null 2>&1 ||
        pulseaudio --start --exit-idle-time=-1 \
        --load="module-native-protocol-tcp auth-ip-acl=127.0.0.1" >/dev/null 2>&1
    success "PulseAudio start command issued."
}

audio_test(){
    header
    printf "%b\n" "$GREEN$BOLD  AUDIO CONNECTION TEST$RESET"
    line
    audio_start || true
    if debian_ready; then
        debian env PULSE_SERVER="$PULSE_ADDR" pactl info || warning "Audio connection failed."
    else
        warning "Debian is not available."
    fi
    pause
}

start_desktop(){
    header
    printf "%b\n" "$GREEN$BOLD  START XFCE DESKTOP$RESET"
    line
    if ! debian_ready; then
        error "Debian is not installed or not accessible."
        pause
        return
    fi
    if ! command -v termux-x11 >/dev/null 2>&1; then
        warning "Install the Termux:X11 package and Android APK first."
        pause
        return
    fi
    audio_start || true
    info "Starting Termux:X11 display $DISPLAY_NUM..."
    termux-x11 "$DISPLAY_NUM" >/dev/null 2>&1 &
    sleep 3
    info "Launching XFCE session..."
    debian env DISPLAY="$DISPLAY_NUM" PULSE_SERVER="$PULSE_ADDR" XDG_RUNTIME_DIR=/tmp/runtime-root \
        bash -lc 'mkdir -p "$XDG_RUNTIME_DIR"; chmod 700 "$XDG_RUNTIME_DIR"; dbus-launch --exit-with-session startxfce4'
    pause
}

stop_desktop(){
    header
    info "Stopping Debian XFCE Desktop..."
    if debian_ready; then
        debian bash -lc '
            pkill -TERM xfce4-session 2>/dev/null || true
            pkill -TERM xfwm4 2>/dev/null || true
            pkill -TERM xfce4-panel 2>/dev/null || true
            pkill -TERM xfdesktop 2>/dev/null || true
            pkill -TERM xfconfd 2>/dev/null || true
        '
    else
        warning "Debian is not available; skipping XFCE cleanup."
    fi

    info "Stopping Termux:X11..."
    pkill -TERM termux-x11 2>/dev/null || true
    sleep 2

    if pgrep -a termux-x11 >/dev/null 2>&1; then
        warning "Termux:X11 is still running; forcing shutdown..."
        pkill -KILL termux-x11 2>/dev/null || true
        sleep 1
    fi

    if pgrep -a termux-x11 >/dev/null 2>&1; then
        warning "Termux:X11 process is still detected."
    else
        success "Termux:X11 stopped."
    fi
    success "Desktop stopped. PulseAudio was left running."
    pause
}

repair(){
    header
    printf "%b\n" "$GREEN$BOLD  DEBIAN REPAIR MANAGER$RESET"
    line
    if ! debian_ready; then error "Debian is not available."; pause; return; fi
    confirm "Repair Debian packages?" || return 0
    debian apt-get update || warning "Repository update failed."
    debian env DEBIAN_FRONTEND=noninteractive apt-get install -f -y || warning "apt repair reported an error."
    debian bash -lc 'dpkg --configure -a || true; fc-cache -f || true'
    success "Repair process finished."
    pause
}

update_all(){
    header
    printf "%b\n" "$GREEN$BOLD  SYSTEM UPDATE MANAGER$RESET"
    line
    confirm "Update Termux and Debian packages?" || return 0
    info "Updating Termux..."
    pkg update -y && pkg upgrade -y || warning "Termux update encountered an error."
    if debian_ready; then
        info "Updating Debian..."
        debian apt-get update && debian env DEBIAN_FRONTEND=noninteractive apt-get upgrade -y
    else
        warning "Debian is not available; skipped Debian update."
    fi
    success "Update process finished."
    pause
}

full_setup(){
    header
    printf "%b\n" "$GREEN$BOLD  FULL AUTOMATIC SETUP$RESET"
    line
    detect_arch || { pause; return; }
    warning "Several GB of free storage and a stable internet connection may be required."
    warning "Existing Debian rootfs will be preserved; architecture mismatch stops setup."
    confirm "Continue with Debian Desktop setup?" || { info "Setup cancelled."; pause; return; }
    host_packages || { error "Termux dependency installation failed."; pause; return; }
    debian_install || { error "Setup did not complete. Check the error above or use Repair."; pause; return; }
    line
    success "FULL SETUP COMPLETED!"
    warning "Install the Termux:X11 Android APK separately, then open the app."
    pause
}

setup_status(){
    header
    printf "%b\n" "$GREEN$BOLD  DESKTOP SETUP STATUS$RESET"
    line
    if debian_ready; then
        success "Debian rootfs: available"
        echo "  Architecture: $(debian dpkg --print-architecture 2>/dev/null)"
        if debian bash -lc 'dpkg -s xfce4 2>/dev/null | grep -q "^Status: install ok installed$"'; then
            success "XFCE4: installed"
        else
            warning "XFCE4: not detected"
        fi
        if debian bash -lc 'command -v startxfce4 >/dev/null 2>&1'; then
            success "XFCE launcher: available"
        else
            warning "XFCE launcher: not found"
        fi
    else
        warning "Debian rootfs: not available"
    fi
    if command -v termux-x11 >/dev/null 2>&1; then success "Termux:X11 command: available"; else warning "Termux:X11 command: missing"; fi
    if command -v pulseaudio >/dev/null 2>&1; then success "PulseAudio: installed"; else warning "PulseAudio: missing"; fi
    pause
}

main_menu(){
    need_termux
    install_desktop_shortcuts
    while true; do
        header
        printf "%b\n" "$WHITE$BOLD  SYSTEM OVERVIEW$RESET"
        if debian_ready; then
            printf "  Debian status : %b\n" "$GREEN INSTALLED$RESET"
        else
            printf "  Debian status : %b\n" "$YELLOW NOT AVAILABLE$RESET"
        fi
        printf "  Architecture  : %s\n" "$(dpkg --print-architecture 2>/dev/null || uname -m)"
        printf "  Desktop       : XFCE4\n  Display       : %s\n  Audio         : %s\n" "$DISPLAY_NUM" "$PULSE_ADDR"
        line
        printf "%b\n\n" "$GREEN$BOLD  MAIN CONTROL PANEL$RESET"
        printf "  %b A-to-Z Linux Workstation Installer\n" "$GREEN[01]$RESET"
        printf "  %b Start XFCE Desktop + Audio\n" "$GREEN[02]$RESET"
        printf "  %b Stop Desktop\n" "$GREEN[03]$RESET"
        printf "  %b Audio Connection Test\n" "$GREEN[04]$RESET"
        printf "  %b Repair Debian Packages\n" "$GREEN[05]$RESET"
        printf "  %b Update Termux + Debian\n" "$GREEN[06]$RESET"
        printf "  %b Install Termux:X11 Package\n" "$GREEN[07]$RESET"
        printf "  %b System Information\n" "$GREEN[08]$RESET"
        printf "  %b Setup Status Checker\n" "$GREEN[09]$RESET"
        printf "  %b Exit\n" "$RED[00]$RESET"
        printf "%b\n" "$DIM  Quick commands: start-desktop | stop-desktop$RESET"
        line
        printf "%b" "$CYAN$BOLD  HACKLAB@DEBIAN >> $RESET"
        read -r choice
        case "$choice" in
            1|01)
                local installer="$HOME/hacklab-a2z-installer.sh"
                if [ ! -f "$installer" ]; then
                    info "Downloading HACKLAB A-to-Z Installer..."
                    curl -fL "https://raw.githubusercontent.com/1ovimani/-HackLab-Termux/main/hacklab-a2z-installer.sh" -o "$installer" || {
                        error "Could not download A-to-Z Installer."
                        pause
                        continue
                    }
                    chmod +x "$installer"
                fi
                bash "$installer"
                ;;
            2|02) start_desktop ;;
            3|03) stop_desktop ;;
            4|04) audio_test ;;
            5|05) repair ;;
            6|06) update_all ;;
            7|07) install_x11_package ;;
            8|08) system_info ;;
            9|09) setup_status ;;
            0|00)
                clear_screen
                success "Thank you for using HackLab!"
                printf "%b\n\n" "$CYAN  Developed by MD. SHARIFUL ISLAM$RESET"
                exit 0
                ;;
            *) warning "Invalid selection."; sleep 1 ;;
        esac
    done
}

main_menu
