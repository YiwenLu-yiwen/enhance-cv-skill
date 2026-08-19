#!/usr/bin/env bash

set -euo pipefail

repository_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
skill="$repository_root/skills/enhance-cv/SKILL.md"
metadata="$repository_root/skills/enhance-cv/agents/openai.yaml"

[[ -f "$skill" ]] || {
  echo "FAIL: canonical enhance-cv Skill is missing" >&2
  exit 1
}

grep -q '^name: enhance-cv$' "$skill" || {
  echo "FAIL: Skill frontmatter does not use the canonical enhance-cv name" >&2
  exit 1
}

grep -q '\$enhance-cv' "$metadata" || {
  echo "FAIL: Skill metadata does not advertise the canonical invocation" >&2
  exit 1
}

if rg -n 'interactive-cv-tailor' \
  "$repository_root/README.md" \
  "$repository_root/install.sh" \
  "$repository_root/skills"; then
  echo "FAIL: obsolete Skill identity remains" >&2
  exit 1
fi

if rg -n '\$enhance_cv' \
  "$repository_root/install.sh" \
  "$repository_root/skills"; then
  echo "FAIL: executable Skill metadata uses an invalid invocation" >&2
  exit 1
fi

echo "PASS: repository uses the canonical enhance-cv identity"
