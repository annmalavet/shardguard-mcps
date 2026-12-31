
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
QUADLET_SRC="$HERE/../quadlets"
QUADLET_DST="${XDG_CONFIG_HOME:-$HOME/.config}/containers/systemd"

mkdir -p "$QUADLET_DST"

count=0
for f in "$QUADLET_SRC"/*.container; do
    [[ -e "$f" ]] || continue
    install -m 0644 "$f" "$QUADLET_DST/$(basename "$f")"
    echo "installed $(basename "$f")"
    count=$((count + 1))
done

if [[ $count -eq 0 ]]; then
    echo "no .container files found in $QUADLET_SRC" >&2
    exit 1
fi

echo
echo "Reloading user systemd (quadlet re-renders .service units)..."
systemctl --user daemon-reload

echo
echo "Next: systemctl --user start <name>  (unit names match quadlet filenames)"
echo "Check:  systemctl --user status <name>"
