#!/usr/bin/env bash

set -euo pipefail

project_root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
skill_source="$project_root/skills/enhance-cv"
skills_directory="$project_root/.agents/skills"
skill_link="$skills_directory/enhance-cv"
relative_source="../../skills/enhance-cv"

if [[ ! -f "$skill_source/SKILL.md" ]]; then
  echo "Error: expected Skill file not found: $skill_source/SKILL.md" >&2
  exit 1
fi

mkdir -p "$skills_directory"

if [[ -L "$skill_link" ]] && [[ "$(readlink "$skill_link")" == "$relative_source" ]]; then
  echo "Enhance CV is already installed for this project."
  echo "Use it with: \$enhance-cv"
  exit 0
fi

if [[ -e "$skill_link" || -L "$skill_link" ]]; then
  echo "Error: $skill_link already exists. Refusing to overwrite it." >&2
  exit 1
fi

ln -s "$relative_source" "$skill_link"

echo "Installed Enhance CV for this project."
echo "Restart Codex if the Skill does not appear, then use: \$enhance-cv"
