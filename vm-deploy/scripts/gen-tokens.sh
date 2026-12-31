set -euo pipefail

MCPS=(
    financial-records
    notification
    audit-log
    approval
    car-service
    crm
    customer-records
    exfiltration
    hr-records
    identity-verification
    insurance
    legal-records
    medical-records
    multi-lookup
    payment
    travel
)

CONF_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/shardguard-mcps"
mkdir -p "$CONF_DIR"
chmod 700 "$CONF_DIR"

force=0
targets=()

for arg in "$@"; do
    case "$arg" in
        --force) force=1 ;;
        -h|--help)
            sed -n '2,12p' "$0"
            exit 0 ;;
        *) targets+=("$arg") ;;
    esac
done

if [[ ${#targets[@]} -eq 0 ]]; then
    targets=("${MCPS[@]}")
fi

gen_token() {
    # 256 random bits → 64 hex chars. Prefer openssl, fall back to /dev/urandom.
    if command -v openssl >/dev/null 2>&1; then
        openssl rand -hex 32
    else
        head -c 32 /dev/urandom | od -An -tx1 | tr -d ' \n'
    fi
}

for name in "${targets[@]}"; do
    f="$CONF_DIR/$name.env"
    if [[ -f "$f" && $force -eq 0 ]]; then
        echo "keep  $f (exists; use --force to rotate)"
        continue
    fi
    token="$(gen_token)"
    umask 077
    printf 'MCP_BEARER_TOKEN=%s\n' "$token" > "$f"
    chmod 600 "$f"
    echo "wrote $f"
done

echo
echo "Tokens live in $CONF_DIR (mode 0600)."
echo "Copy each one into the matching entry on the ShardGuard client side."
