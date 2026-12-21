#!/usr/bin/env bash

# MISE timeout = "1m"
# MISE description = "Lint all YAML files."
# MISE flag "-v --verbose"

verbose() {
    if [[ -n "${usage_verbose:-}" ]]; then
        printf '%s\n' "$@"
    fi
}

YAMLLINT_FLAGS=(--strict)

main() {
    verbose "Yamllint flags: ${YAMLLINT_FLAGS[*]}"

    FILES=()
    mapfile -d '' -t FILES < <(fd --print0 --color never '\.ya?ml(\.tmpl)?$')
    # Wait for the exit code of the `fd` process substitution
    if ! wait "$!"; then
        echo "Failed to collect target files"
        exit 1
    fi
    verbose "Scanning files:" "${FILES[@]}"

    BAD_FILES=()
    for file in "${FILES[@]}"; do
        verbose "Scanning '$file'"

        if [[ "$file" == *.tmpl ]]; then
            verbose "File is a Go template (*.tmpl), executing template via chezmoi"

            if ! rendered="$(chezmoi execute-template --init --file "$file")"; then
                echo "Failed to render template: '$file'"
                BAD_FILES+=("$file")
                continue
            fi

            if ! yamllint "${YAMLLINT_FLAGS[@]}" - <<<"$rendered" &>/dev/null; then
                BAD_FILES+=("$file")
                continue
            fi
        else
            if ! yamllint "${YAMLLINT_FLAGS[@]}" "$file" &>/dev/null; then
                BAD_FILES+=("$file")
                continue
            fi
        fi

        verbose "File '$file' is OK"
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
