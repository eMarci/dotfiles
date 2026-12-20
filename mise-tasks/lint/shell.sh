#!/usr/bin/env bash

# MISE timeout = "1m"
# MISE description = "Lint all shell scripts."

SHELLCHECK_FLAGS=(
    --check-sourced
    --format=json
    --severity=style
)

FILES=
if ! mapfile -t FILES < <(fd --color never '\.(ba)?sh$'); then
    echo "Failed to read target files" >&2
    exit 1
fi

script=
result=
any=
for script in "${FILES[@]}"; do
    result="$(shellcheck "${SHELLCHECK_FLAGS[@]}" "$script")"

    if ! jq -e type <<<"$result" &>/dev/null; then
        echo "Shellcheck output was not valid JSON. Got:"
        echo "$result"
        exit 1
    fi

    if jq -en --argjson result "$result" '($result | length) > 0' &>/dev/null; then
        if [[ -z "$any" ]]; then
            echo "Found errors in these files:"
        fi
        echo "$script"
        any=true
    fi
done

if [[ -n "$any" ]]; then
    exit 1
fi
