#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
MAKEFILE_DIR="$ROOT/libs/openFrameworksCompiled/project/makefileCommon"
FILES=(config.shared.mk config.project.mk config.addons.mk)

keep_1="/home/of/openFrameworks/./libs/openFrameworks/types"
keep_2="/home/of/openFrameworks/libs/../libs/openFrameworks/types"
drop_1="/home/of/openFrameworks/libs/openFrameworks/.settings"
drop_2="/home/of/openFrameworks/libs/.git/config"
sample=$(printf '%s\n' "$keep_1" "$keep_2" "$drop_1" "$drop_2")

found=0
for file in "${FILES[@]}"; do
    while IFS= read -r line; do
        pattern=$(printf '%s\n' "$line" | sed -n 's/.*grep -v "\([^"]*\)".*/\1/p')
        [ -n "$pattern" ] || continue
        found=$((found + 1))
        filtered=$(printf '%s\n' "$sample" | grep -v "$pattern" || true)
        for expected in "$keep_1" "$keep_2"; do
            if ! printf '%s\n' "$filtered" | grep -Fxq "$expected"; then
                echo "FAIL: pattern '$pattern' in $file filtered ordinary path: $expected" >&2
                exit 1
            fi
        done
        for unexpected in "$drop_1" "$drop_2"; do
            if printf '%s\n' "$filtered" | grep -Fxq "$unexpected"; then
                echo "FAIL: pattern '$pattern' in $file kept hidden path: $unexpected" >&2
                exit 1
            fi
        done
    done < <(grep -F 'grep -v "/\' "$MAKEFILE_DIR/$file" | grep -v '^[[:space:]]*#')
done

if [ "$found" -eq 0 ]; then
    echo "FAIL: no hidden-path grep filters found in makefileCommon" >&2
    exit 1
fi

echo "PASS: $found hidden-path makefile filters keep . and .. path segments and drop hidden entries"
