#!/usr/bin/env bash
set -euo pipefail

project=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
godot=${GODOT_BIN:-godot}
import=false
audit=false

for arg in "$@"; do
    case "$arg" in
        --import) import=true ;;
        --audit) audit=true ;;
        *) printf 'Unknown option: %s\nUsage: %s [--import] [--audit]\n' "$arg" "$0" >&2; exit 2 ;;
    esac
done

if ! command -v "$godot" >/dev/null 2>&1; then
    printf 'Godot not found. Set GODOT_BIN to a Godot 4.7 executable.\n' >&2
    exit 1
fi

cache="$project/.godot"
test_home="$cache/check-user"
mkdir -p "$test_home/cache" "$test_home/config" "$test_home/data"
export XDG_CACHE_HOME="$test_home/cache"
export XDG_CONFIG_HOME="$test_home/config"
export XDG_DATA_HOME="$test_home/data"

version=$("$godot" --headless --version)
if [[ ! $version =~ ^4\.7\. ]]; then
    printf 'Expected Godot 4.7.x. Found %s. Set GODOT_BIN to choose the executable.\n' "$version" >&2
    exit 1
fi

run_check() {
    local name=$1
    shift
    local log="$cache/$name.log"
    if ! "$godot" --headless --path "$project" --log-file "$log" "$@"; then
        printf 'Godot failed. See %s\n' "$log" >&2
        return 1
    fi
    if grep -Eq '^(SCRIPT |SHADER )?ERROR:' "$log"; then
        printf 'Godot reported errors. See %s\n' "$log" >&2
        return 1
    fi
}

if "$import" || [[ ! -f "$cache/global_script_class_cache.cfg" ]]; then
    run_check check-import --import
fi

playtest=(--fixed-fps 60 --quit-after 38000 --script res://tools/playtest.gd)
if "$audit"; then
    playtest+=(-- --audit)
fi
run_check check-playtest "${playtest[@]}"
if ! grep -q '^PLAYTEST COMPLETE' "$cache/check-playtest.log"; then
    printf 'Playtest exited before the last check.\n' >&2
    exit 1
fi
