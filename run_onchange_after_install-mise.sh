#!/usr/bin/env bash

set -eo pipefail

# https://mise.jdx.dev/installing-mise.html#installer-options
export MISE_INSTALL_PATH="${HOME}/.local/bin/mise" # Executable path. Defaults to ~/.local/bin/mise.
export MISE_VERSION='v2026.12.1'
export MISE_INSTALL_SKIP_IF_EXISTS=1 # With 1, skip the download when the executable at the install path is already the selected version.
export MISE_INSTALL_HELP=0 # With 0, do not print the activation hint after installing.

curl -fsSL https://mise.run | sh

command -v mise
mise --version &>/dev/null
mise doctor
