#!/usr/bin/env bash

# MISE depends = [{ task = "cv", args = ["--show"] }]
# MISE lock = ["{{ mise_config_dir }}", "chezmoi"]
# MISE timeout = "2m"
# MISE description = "Bump the version of a globally installed tool.\nSpecify the full tool name, and optionally a specific version that you want installed.\n\nNote that this task allows downgrading to specific versions, though that is not encouraged."
# MISE env = { MISE_CONFIG_DIR = "{{ mise_config_dir }}" }
# USAGE arg "[name]" help="Full name of the tool, including the backend if it's not the default."
# USAGE arg "[version]" help="Version requested for install; The version will be pinned to the exact resolved version.\nCompletions show the latest 10 versions."
# USAGE complete "name" run="mise --quiet -C ~ ls --global --json | mise x -- jq -r 'keys[]'"
# USAGE complete "version" run="mise --quiet -C ~ list-all {% raw %}{{ words[PREV] | shell_quote }}{% endraw %} | tail -n 10"

LOCKFILE="${HOME}/.config/mise/mise.lock"

list_bumps() {
    local outdated_json lockfile_json
    if ! outdated_json="$(mise outdated --bump --json)"; then
        echo "Failed to get outdated tools JSON" >&2
        return 1
    fi

    if [[ "$outdated_json" == '{}' || -z "$outdated_json" ]]; then
        echo "All tools are up to date" >&2
        return 0
    fi

    if ! lockfile_json="$(yq -p toml -o json "$LOCKFILE")"; then
        echo "Failed to parse lockfile to JSON" >&2
        return 1
    fi

    jq -nr \
        --argjson use_color true \
        --argjson outdated "$outdated_json" \
        --argjson lockfile "$lockfile_json" \
        -f "${MISE_TASK_DIR:?}/render-bumps-tsv.jq" \
        | column -t -s $'\t'
}

bump_tool() {
    local name="${1:?Tool name is required}"
    local version="${2:-}"
    local target="$name"

    if [[ -n "$version" ]]; then
        target="${name}@${version}"
    fi

    if ! mise -C ~ upgrade --global --bump --pin "${target}"; then
        echo "Failed to upgrade tool '$name'" >&2
        return 1
    fi

    if ! chezmoi re-add "${MISE_CONFIG_DIR:?}"; then
        echo "Failed to re-add mise config and lockfile to chezmoi" >&2
        return 1
    fi

    if ! chezmoi apply; then
        echo "Failed to apply chezmoi changes to target state" >&2
        return 1
    fi
}

main() {
    if [[ -z "${usage_name:-}" ]]; then
        list_bumps
    else
        bump_tool "$usage_name" "${usage_version:-}"
    fi
}

if ! (return &>/dev/null); then
    main "$@"
fi
