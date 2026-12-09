#!/usr/bin/env sh
out=$(mise outdated --bump --json 2>/dev/null)
rc=$?
char="${1:-}"
if [ "$rc" -ne 0 ]; then
    printf '#[fg=red]%s' "$char"
elif [ "$(jq -n --argjson out "$out" '$out | keys | length' )" -eq 0 ]; then
    printf '#[fg=green]%s' "$char"
else
    printf '#[fg=yellow]%s' "$char"
fi
