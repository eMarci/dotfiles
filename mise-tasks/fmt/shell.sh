#!/usr/bin/env bash

# MISE timeout = "1m"
# MISE description = "Format all shell scripts.\nThis task also runs formatting checks on script templates, but doesn't write to them."
# MISE flag "-d --debug"
# MISE flag "--dry-run" help="List files that would be formatted, without writing."

SHFMT_MODE=
if [[ -n "${usage_dry_run:-}" ]]; then
    SHFMT_MODE='--list'
else
    SHFMT_MODE='--write'
fi
SHFMT_FLAGS=(--indent 4 --binary-next-line --case-indent --keep-padding)

debug() {
    if [[ -n "${usage_debug:-}" ]]; then
        printf '%s\n' "$@"
    fi
}

main() {
    debug "Shfmt flags: ${SHFMT_FLAGS[*]}"
    debug "Using '${SHFMT_MODE}' mode for non-template files"

    FILES=()
    mapfile -d '' -t FILES < <(fd --print0 --color never '\.(ba)?sh(\.tmpl)?$')
    # Wait for the exit code of the `fd` process substitution
    if ! wait "$!"; then
        echo "Failed to collect target files" >&2
        exit 1
    fi
    debug "Scanning files:" "${FILES[@]}"

    BAD_FILES=()
    for file in "${FILES[@]}"; do
        debug "Scanning '$file'"

        if [[ "$file" == *.tmpl ]]; then
            debug "File is a Go template (*.tmpl), executing template via chezmoi"

            if ! rendered="$(chezmoi execute-template --init --file "$file")"; then
                echo "Failed to render template: '$file'" >&2
                BAD_FILES+=("$file")
                continue
            fi

            if ! shfmt --list "${SHFMT_FLAGS[@]}" --filename "$file" <<<"$rendered"; then
                BAD_FILES+=("$file")
                continue
            fi
        else
            if ! shfmt "${SHFMT_MODE}" "${SHFMT_FLAGS[@]}" "$file"; then
                BAD_FILES+=("$file")
                continue
            fi
        fi

        debug "File '$file' is OK"
    done

    if ((${#BAD_FILES[@]} > 0)); then
        echo "Found errors in these files:" >&2
        printf '\t%s\n' "${BAD_FILES[@]}" >&2
        exit 1
    fi
}

if ! (return &>/dev/null); then
    main "$@"
fi
