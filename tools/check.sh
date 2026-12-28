#!/usr/bin/env bash
set -euo pipefail

project=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
import=false
audit=false
for arg in "$@"; do
    case "$arg" in
        --import) import=true ;;
        --audit) audit=true ;;
        *) echo "Usage: tools/check.sh [--import] [--audit]" >&2; exit 2 ;;
    esac
done

workspace_godot="$project/../godot-4.8/Godot_v4.8-stable_linux.x86_64"
if [[ -n ${GODOT_BIN:-} ]]; then
    godot=$GODOT_BIN
elif [[ -x $workspace_godot ]]; then
    godot=$workspace_godot
else
    godot=$(command -v godot || true)
fi
if [[ -z $godot || ! -x $godot ]]; then
    echo 'Godot 4.8 was not found. Set GODOT_BIN to its executable.' >&2
    exit 1
fi
version=$("$godot" --headless --version)
if [[ ! $version =~ ^4\.8\. ]]; then
    echo "Expected Godot 4.8.x. Found $version. Set GODOT_BIN to the correct executable." >&2
    exit 1
fi
echo "Using Godot $version"

cache="$project/.godot"
mkdir -p "$cache/check-user/data" "$cache/check-user/config" "$cache/check-user/cache"
export XDG_DATA_HOME="$cache/check-user/data"
export XDG_CONFIG_HOME="$cache/check-user/config"
export XDG_CACHE_HOME="$cache/check-user/cache"

run_check() {
    local name=$1
    shift
    local log="$cache/$name.log"
    if ! "$godot" --headless --path "$project" --log-file "$log" "$@"; then
        echo "Godot failed. See $log" >&2
        return 1
    fi
    if grep -Eq '^(SCRIPT |SHADER )?ERROR:' "$log"; then
        echo "Godot reported errors. See $log" >&2
        return 1
    fi
}

if $import || [[ ! -f $cache/global_script_class_cache.cfg ]]; then
    run_check check-import --import
fi
flags=(--fixed-fps 60 --quit-after 38000 --script res://tools/playtest.gd)
if $audit; then flags+=(-- --audit); fi
run_check check-playtest "${flags[@]}"
if ! grep -q '^PLAYTEST COMPLETE, 0 failed assertions' "$cache/check-playtest.log"; then
    echo "Playtest failed or did not complete. See $cache/check-playtest.log" >&2
    exit 1
fi
