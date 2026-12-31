
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$HERE/../.." && pwd)"
MCPS_DIR="$REPO_ROOT/mcps"

ALL=(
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

targets=("$@")
if [[ ${#targets[@]} -eq 0 ]]; then
    targets=("${ALL[@]}")
fi

for name in "${targets[@]}"; do
    src="$MCPS_DIR/${name}-mcp"
    if [[ ! -d "$src" ]]; then
        echo "skip  $name (no source at $src)" >&2
        continue
    fi
    tag="localhost/shardguard-${name}:latest"
    echo "==> podman build $tag  (from $src)"
    podman build --pull=newer -t "$tag" "$src"
done

echo
echo "Images:"
podman images --filter 'reference=localhost/shardguard-*'
