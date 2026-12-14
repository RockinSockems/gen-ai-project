#!/bin/sh
printf '\033c\033]0;%s\a' GenAIProject
base_path="$(dirname "$(realpath "$0")")"
"$base_path/GenAIProject.x86_64" "$@"
