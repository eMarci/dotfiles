#!/usr/bin/env bash

sh -c "$(curl -fsLS get.chezmoi.io)" -- -b "$HOME/.local/bin" \
    && export PATH="$HOME/.local/bin:$PATH" \
    && chezmoi init "${1:+--branch="$1"}" "${CI:+--promptDefaults}" https://github.com/eMarci/dotfiles.git \
    && chezmoi apply
