#!/usr/bin/env bash

# MISE timeout = "1m"
# MISE description = "Lint all shell scripts."
# MISE flag "-v --verbose"

verbose() {
    if [[ -n "${usage_verbose:-}" ]]; then
        printf '%s\n' "$@"
    fi
}

SHELLCHECK_FLAGS=(--severity=style)

main() {
    verbose "Shellcheck flags: ${SHELLCHECK_FLAGS[*]}"

    FILES=()
    mapfile -d '' -t FILES < <(fd --print0 --color never '\.(ba)?sh(\.tmpl)?$')
    # Wait for the exit code of the `fd` process substitution
    if ! wait "$!"; then
        echo "Failed to collect target files"
        exit 1
    fi
    verbose "Scanning files:" "${FILES[@]}"

    BAD_FILES=()
    for script in "${FILES[@]}"; do
        verbose "Scanning '$script'"

        if [[ "$script" == *.tmpl ]]; then
            verbose "Script is a Go template (*.tmpl), executing template via chezmoi"

            if ! rendered="$(chezmoi execute-template --init --file "$script")"; then
                echo "Failed to render template: '$script'"
                BAD_FILES+=("$script")
                continue
            fi

            if ! shellcheck "${SHELLCHECK_FLAGS[@]}" - <<<"$rendered" &>/dev/null; then
                BAD_FILES+=("$script")
                continue
            fi
        else
            if ! shellcheck "${SHELLCHECK_FLAGS[@]}" "$script" &>/dev/null; then
                BAD_FILES+=("$script")
                continue
            fi
        fi

        verbose "Script '$script' is OK"
    done

    if (( ${#BAD_FILES[@]} > 0 )); then
        echo "Found errors in these files:"
        printf '\t%s\n' "${BAD_FILES[@]}"
        exit 1
    fi
}

if ! (return &>/dev/null); then
    main "$@" >&2
fi
