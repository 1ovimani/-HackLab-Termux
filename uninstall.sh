#!/data/data/com.termux/files/usr/bin/bash
set -u

echo "HackLab-Termux Uninstaller"
echo "This removes HackLab-managed files and startup blocks only."
read -r -p "Continue? [y/N]: " answer
case "$answer" in
  y|Y|yes|YES) ;;
  *) echo "Cancelled."; exit 0 ;;
esac

remove_block() {
  local file="$1" start="$2" end="$3" tmp
  [ -f "$file" ] || return 0
  tmp="$(mktemp)"
  awk -v start="$start" -v end="$end" '
    $0 == start { skip=1; next }
    $0 == end { skip=0; next }
    !skip { print }
  ' "$file" > "$tmp"
  cat "$tmp" > "$file"
  rm -f "$tmp"
}

remove_block "$HOME/.bashrc" "# >>> HACKLAB-TERMUX START >>>" "# <<< HACKLAB-TERMUX END <<<"
remove_block "$HOME/.bash_profile" "# >>> HACKLAB-TERMUX LOGIN START >>>" "# <<< HACKLAB-TERMUX LOGIN END <<<"
remove_block "$HOME/.profile" "# >>> HACKLAB-TERMUX LOGIN START >>>" "# <<< HACKLAB-TERMUX LOGIN END <<<"

rm -f "$HOME/.hacklab.conf" "$HOME/.hacklab-dashboard.sh" "$HOME/.hushlogin"

echo "HackLab-Termux has been removed."
echo "Your personal files and .bashrc.hacklab-backup were kept."
echo "Restart Termux."
