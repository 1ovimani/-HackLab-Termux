#!/data/data/com.termux/files/usr/bin/bash
# HackLab-Termux installer
set -u

if [ -z "${HOME:-}" ] || [ ! -d "$HOME" ]; then
  echo "ERROR: HOME directory not found."
  exit 1
fi

clear 2>/dev/null || true
printf '\033[1;36m'
cat <<'LOGO'
 _   _   _    ____ _  __ _        _
| | | | /   / ___| |/ /| |      / \
| |_| |/ _ \| |   | ' / | |     / _ \
|  _  / ___ \ |___| . \ | |___ / ___ \
|_| |_/_/   \_\____|_|\_\|_____/_/   \_\
             TERMUX DASHBOARD
LOGO
printf '\033[0m\n'
echo "Welcome to HackLab-Termux setup!"
echo

DEFAULT_NAME="${USER:-Termux User}"
read -r -p "Enter your display name / Apnar nam likhun [$DEFAULT_NAME]: " HACKLAB_NAME
HACKLAB_NAME="${HACKLAB_NAME:-$DEFAULT_NAME}"

mkdir -p "$HOME"
printf 'HACKLAB_NAME=%q\n' "$HACKLAB_NAME" > "$HOME/.hacklab.conf"

cat > "$HOME/.hacklab-dashboard.sh" <<'DASHBOARD'
# HackLab-Termux dashboard (user-editable)
[ -f "$HOME/.hacklab.conf" ] && . "$HOME/.hacklab.conf"
HACKLAB_NAME="${HACKLAB_NAME:-Termux User}"

hacklab_prompt() {
  PS1="\[\e[1;36m\]┌─[\[\e[1;32m\]${HACKLAB_NAME}@HACKLAB\[\e[1;36m\]]─[\[\e[1;33m\]\w\[\e[1;36m\]]\n└──╼ \[\e[1;32m\]\$ \[\e[0m\]"
}

hacklab-name() {
  local new_name
  read -r -p "New display name: " new_name
  if [ -n "$new_name" ]; then
    printf 'HACKLAB_NAME=%q\n' "$new_name" > "$HOME/.hacklab.conf"
    HACKLAB_NAME="$new_name"
    hacklab_prompt
    echo "HackLab name updated. / Nam update hoyeche."
  else
    echo "Name unchanged."
  fi
}

hacklab_dashboard() {
  local model android arch storage now
  model="$(getprop ro.product.model 2>/dev/null || true)"
  android="$(getprop ro.build.version.release 2>/dev/null || true)"
  arch="$(uname -m 2>/dev/null || echo Unknown)"
  storage="$(df -h "$HOME" 2>/dev/null | awk 'NR==2 {print $4 " free / " $2}')"
  now="$(date '+%d-%m-%Y | %I:%M:%S %p')"

  printf '\n\033[1;36m'
  cat <<'ART'
 _   _   _    ____ _  __ _        _
| | | | / \  / ___| |/ /| |      / \
| |_| |/ _ \| |   | ' / | |     / _ \
|  _  / ___ \ |___| . \ | |___ / ___ \
|_| |_/_/   \_\____|_|\_\_____|/_/   \_\
ART
  printf '\033[0m'
  printf '\033[1;32m       PERSONAL HACKLAB TERMINAL\033[0m\n'
  printf '\033[1;33m       Welcome, %s\033[0m\n\n' "$HACKLAB_NAME"
  printf '\033[1;36m  [ SYSTEM INFORMATION ]\033[0m\n'
  printf '  Device       : %s\n' "${model:-Unknown}"
  printf '  Android      : %s\n' "${android:-Unknown}"
  printf '  Architecture : %s\n' "$arch"
  printf '  Storage      : %s\n' "${storage:-Unknown}"
  printf '  Date         : %s\n' "$now"
  printf '\n\033[1;35m  [ QUICK COMMANDS ]\033[0m\n'
  printf '  hacklab-name       Change display name / Nam poriborton\n'
  printf '  pkg update         Update Termux packages\n'
  printf '  termux-info        Termux information\n'
  printf '  htop               System monitor (if installed)\n'
  printf '  df -h              Storage information\n'
  printf '  ls -lah            List files\n'
  printf '\n\033[1;36m  ============================================\033[0m\n\n'
}

hacklab_dashboard
hacklab_prompt
DASHBOARD

# Append managed startup block once; preserve existing user configuration.
if [ -f "$HOME/.bashrc" ]; then
  cp -n "$HOME/.bashrc" "$HOME/.bashrc.hacklab-backup" 2>/dev/null || true
else
  : > "$HOME/.bashrc"
fi

if ! grep -qF '# >>> HACKLAB-TERMUX START >>>' "$HOME/.bashrc"; then
cat >> "$HOME/.bashrc" <<'BASHRC'

# >>> HACKLAB-TERMUX START >>>
if [[ $- == *i* ]] && [ -f "$HOME/.hacklab-dashboard.sh" ]; then
  . "$HOME/.hacklab-dashboard.sh"
fi
# <<< HACKLAB-TERMUX END <<<
BASHRC
fi

# Termux normally starts Bash as a login shell. Preserve existing profile.
PROFILE_FILE="$HOME/.bash_profile"
if [ ! -f "$PROFILE_FILE" ]; then
  PROFILE_FILE="$HOME/.profile"
fi
if [ ! -f "$PROFILE_FILE" ]; then
  PROFILE_FILE="$HOME/.bash_profile"
  : > "$PROFILE_FILE"
fi

if ! grep -qF '# >>> HACKLAB-TERMUX LOGIN START >>>' "$PROFILE_FILE"; then
cat >> "$PROFILE_FILE" <<'PROFILE'

# >>> HACKLAB-TERMUX LOGIN START >>>
if [ -f "$HOME/.bashrc" ]; then
  . "$HOME/.bashrc"
fi
# <<< HACKLAB-TERMUX LOGIN END <<<
PROFILE
fi

# Hide Termux login message where supported.
touch "$HOME/.hushlogin"

echo
echo "=========================================="
echo " INSTALLATION COMPLETE / INSTALL SHESH!"
echo "=========================================="
echo "Name: $HACKLAB_NAME"
echo "Restart Termux to see your dashboard."
echo "Change name: hacklab-name"
echo "=========================================="
