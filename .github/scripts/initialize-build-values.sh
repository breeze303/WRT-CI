#!/bin/bash
set -euo pipefail

CONFIG_FILE="./Config/$WRT_CONFIG.txt"
test -f "$CONFIG_FILE"

WRT_TARGET=$(grep -m1 -oP '^CONFIG_TARGET_\K[^=_]+(?==y)' "$CONFIG_FILE")
WRT_SUBTARGET=$(grep -m1 -oP "^CONFIG_TARGET_${WRT_TARGET}_\K[^=_]+(?==y)" "$CONFIG_FILE" || true)
WRT_WIFI=$(grep -oE 'WIFI-(YES|NO)$' <<< "${WRT_CONFIG^^}" || true)
WRT_WIFI=${WRT_WIFI:-none}

mapfile -d '' BUILD_INPUTS < <(find Scripts .github/scripts Config -type f -print0 | sort -z)
if ((${#BUILD_INPUTS[@]})); then
    WRT_BUILD_SIGNATURE=$(sha256sum "${BUILD_INPUTS[@]}" | sha256sum | cut -c1-16)
else
    WRT_BUILD_SIGNATURE=none
fi

{
    echo "WRT_DATE=$(TZ=Asia/Shanghai date +'%y.%m.%d-%H.%M.%S')"
    echo "WRT_MARK=${GITHUB_REPOSITORY%%/*}"
    echo "WRT_INFO=${WRT_SOURCE%%/*}"
    echo "WRT_TARGET=$WRT_TARGET"
    echo "WRT_SUBTARGET=$WRT_SUBTARGET"
    echo "WRT_WIFI=$WRT_WIFI"
    echo "WRT_BUILD_SIGNATURE=$WRT_BUILD_SIGNATURE"
    echo "WRT_KVER=none"
    echo "WRT_LIST=none"
} >> "$GITHUB_ENV"
