#!/bin/bash
set -euo pipefail

MIRRORS_FILE=${1:?mirror file is required}
test -f "$MIRRORS_FILE"
TEMP_FILE=$(mktemp "${MIRRORS_FILE}.XXXXXX")
trap 'rm -f -- "$TEMP_FILE"' EXIT

jq 'walk(if type == "array" then map(select(type != "string" or (test("\\.cn(?:/|$)|tencent|aliyun") | not))) else . end)' \
    "$MIRRORS_FILE" > "$TEMP_FILE"
jq empty "$TEMP_FILE"
mv -- "$TEMP_FILE" "$MIRRORS_FILE"
trap - EXIT
