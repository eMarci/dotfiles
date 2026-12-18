#!/usr/bin/env bash

# MISE lock = ["chezmoi"]
# MISE timeout = "10s"
# MISE hide = true
# MISE description = "Run `chezmoi verify` and exit with 1 if the target state has pending changes."
# USAGE flag "-s --show" help="If target state is dirty, run `chezmoi status` and print the result."

if ! chezmoi verify; then
    echo 'Chezmoi target state is dirty; clean up before proceeding' >&2

    if [[ -n "${usage_print_status:-}" ]]; then
        echo 'Status:' >&2
        chezmoi status >&2
    fi

    exit 1
fi
