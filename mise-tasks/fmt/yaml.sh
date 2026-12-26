#!/usr/bin/env bash

# MISE timeout = "1m"
# MISE description = "Format all YAML files.\nThis task also runs formatting checks on file templates, but doesn't write to them."
# MISE flag "-d --debug"
# MISE flag "--dry-run" help="List files that would be formatted, without writing."

YAMLFMT_FLAGS=()
if [[ -n "${usage_dry_run:-}" ]]; then
    YAMLFMT_FLAGS+=(-lint -output_format line)
fi

debug() {
    if [[ -n "${usage_debug:-}" ]]; then
        printf '%s\n' "$@"
    fi
}

check_template() {
    local file="$1"
    local rendered formatted

    if ! rendered="$(chezmoi execute-template --init --file "$file")"; then
        echo "Failed to render template: '$file'" >&2
        return 1
    fi

    if ! formatted="$(printf '%s' "$rendered" | yamlfmt -in)"; then
        echo "Invalid YAML in rendered template: '$file'" >&2
        return 1
    fi

    if ! cmp -s <(printf '%s' "$rendered") <(printf '%s' "$formatted"); then
        printf '%s: formatting difference found\n' "$file"
        return 1
    fi
}

main() {
    debug "Yamlfmt flags: ${YAMLFMT_FLAGS[*]:-none, running in write mode}"

    FILES=()
    mapfile -d '' -t FILES < <(fd --print0 --color never '\.ya?ml(\.tmpl)?$')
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

            if ! check_template "$file"; then
                BAD_FILES+=("$file")
                continue
            fi
        else
            if ! yamlfmt "${YAMLFMT_FLAGS[@]}" "$file"; then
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
