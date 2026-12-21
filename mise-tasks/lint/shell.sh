#!/usr/bin/env bash

# MISE timeout = "1m"
# MISE description = "Lint all shell scripts."
# MISE flag "-d --debug"
# MISE flag "-v --verbose"

SHELLCHECK_FLAGS=(--color=always --severity=style)

debug() {
    if [[ -n "${usage_debug:-}" ]]; then
        printf '%s\n' "$@"
    fi
}

LINT_OUTPUTS=()

lint() {
    local output
    if ! output="$(shellcheck "${SHELLCHECK_FLAGS[@]}" "$@" 2>&1)"; then
        if [[ -n "${usage_verbose:-}" && -n "$output" ]]; then
            LINT_OUTPUTS+=("$output")
        fi
        return 1
    fi
}

main() {
    debug "Shellcheck flags: ${SHELLCHECK_FLAGS[*]}"

    FILES=()
    mapfile -d '' -t FILES < <(fd --print0 --color never '\.(ba)?sh(\.tmpl)?$')
    # Wait for the exit code of the `fd` process substitution
    if ! wait "$!"; then
        echo "Failed to collect target files" >&2
        exit 1
    fi
    debug "Scanning files:" "${FILES[@]}"

    BAD_FILES=()
    for script in "${FILES[@]}"; do
        debug "Scanning '$script'"

        if [[ "$script" == *.tmpl ]]; then
            debug "Script is a Go template (*.tmpl), executing template via chezmoi"

            if ! rendered="$(chezmoi execute-template --init --file "$script")"; then
                echo "Failed to render template: '$script'" >&2
                BAD_FILES+=("$script")
                continue
            fi

            if ! lint - <<<"$rendered"; then
                BAD_FILES+=("$script")
                continue
            fi
        else
            if ! lint "$script"; then
                BAD_FILES+=("$script")
                continue
            fi
        fi

        debug "Script '$script' is OK"
    done

    if (( ${#BAD_FILES[@]} > 0 )); then
        if [[ -n "${usage_verbose:-}" ]] && (( ${#LINT_OUTPUTS[@]} > 0 )); then
            printf '%s\n' "${LINT_OUTPUTS[@]}"
        fi

        echo "Found errors in these files:" >&2
        printf '\t%s\n' "${BAD_FILES[@]}" >&2
        exit 1
    fi
}

if ! (return &>/dev/null); then
    main "$@"
fi
