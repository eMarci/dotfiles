#!/usr/bin/env bash

# MISE depends = [{ task = "cv", args = ["--show"] }]
# MISE lock = ["{{ mise_config_dir }}", "chezmoi"]
# MISE timeout = "2m"
# MISE description = "Bump the version of a globally installed tool.\nSpecify the full tool name, and optionally a specific version that you want installed.\n\nNote that this task allows downgrading to specific versions, though that is not encouraged."
# MISE env = { MISE_CONFIG_DIR = "{{ mise_config_dir }}" }
# USAGE arg "<tool_name>" help="Full name of the tool, including the backend if it's not the default."
# USAGE arg "[tool_version]" help="Version requested for install; The version will be pinned to the exact resolved version.\nCompletions show the latest 10 versions."
# USAGE complete "tool_name" run="mise --quiet -C ~ ls --global --json | mise x -- jq -r 'keys[]'"
# USAGE complete "tool_version" run="mise --quiet -C ~ list-all {% raw %}{{ words[PREV] | shell_quote }}{% endraw %} | tail -n 10"

set -e

CONFIG_JSON="$(mise --quiet -C ~ ls --global --json)"
if ! jq -en --argjson config "$CONFIG_JSON" --arg name "${usage_tool_name:?}" '$config | has($name)' &>/dev/null; then
    echo "Tool '$usage_tool_name' is not in the global config file" >&2
    exit 1
fi

target="$usage_tool_name"
if [[ -n "${usage_tool_version:-}" ]]; then
    target="${target}@${usage_tool_version}"
fi

mise -C ~ upgrade --global --bump --pin "${target}"

chezmoi re-add "${MISE_CONFIG_DIR:?}"
chezmoi apply
