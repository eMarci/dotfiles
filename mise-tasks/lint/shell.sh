#!/usr/bin/env bash

# MISE timeout = "1m"
# MISE description = "Lint all shell scripts."
# MISE flag "-v --verbose"

verbose() {
    if [[ -n "${usage_verbose:-}" ]]; then
        echo "$1" >&2
        shift 1
        if [[ "$#" -ne 0 ]]; then
            printf '%s\n' "$@" >&2
        fi
    fi
}

SHELLCHECK_FLAGS=( --check-sourced --format=json --severity=style)
verbose "Shellcheck flags: ${SHELLCHECK_FLAGS[*]}"

FILES=
if ! mapfile -t FILES < <(fd --color never '\.(ba)?sh(.tmpl)?$'); then
    echo "Failed to read target files" >&2
    exit 1
fi
verbose "Scanning files:" "${FILES[@]}"

BAD_FILES=()
script=
result=
for script in "${FILES[@]}"; do
    verbose "Scanning '$script'"
    if [[ "$script" == *.tmpl ]]; then
        verbose "Script is a Go template (*.tmpl), executing template via chezmoi"
        result="$(shellcheck "${SHELLCHECK_FLAGS[@]}" <(chezmoi execute-template < "$script"))"
    else
        result="$(shellcheck "${SHELLCHECK_FLAGS[@]}" "$script")"
    fi

    if ! jq -e type <<<"$result" &>/dev/null; then
        echo "While scanning file '$script', shellcheck output was invalid JSON. Got:"
        echo "$result"
        exit 1
    fi

    verbose "Scan result was valid JSON"

    if jq -en --argjson result "$result" '($result | length) > 0' &>/dev/null; then
        BAD_FILES+=("$script")
    fi

    verbose "Script '$script' is OK"
done

if (( ${#BAD_FILES[@]} > 0 )); then
    echo "Found errors in these files:"
    printf '%s\n' "${BAD_FILES[@]}"
fi
