def get_releases($tool; $version):
  ($lockfile.tools[$tool] // error("No such tool: '\($tool)'"))
  | (
      map(select((.version | ltrimstr("v")) == ($version | ltrimstr("v"))))[0]
      // error("No locked version '\($version)' found for tool '\($tool)'")
    )
  | [
      to_entries[]

      | select(.key | startswith("platforms."))
      | .value.url
      | sub("^(?<keep>[a-zA-Z]+://[^/?#]+(?:/[^/?#]+){0,2}).*"; "\(.keep)/releases")
    ]
  | unique
  | join(", ");

# Process $outdated entries, select keys, and render TSV
$outdated
| to_entries
| map(
    .key as $tool
    | .value
    | {
        name,
        current,
        bump,
        releases: get_releases($tool; .current)
      }
  )

| (
    (["name", "current", "bump", "releases"] | if $use_color then map("\u001b[35m\u001b[3m\(.)\u001b[0m") else . end),
    (.[] | [.name, .current, .bump, .releases])
  )
| @tsv
