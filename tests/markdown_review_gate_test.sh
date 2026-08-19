#!/usr/bin/env bash

set -euo pipefail

repository_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
skill="$repository_root/skills/enhance-cv/SKILL.md"
readme="$repository_root/README.md"

grep -q "Generate Markdown drafts only" "$skill" || {
  echo "FAIL: Skill does not require Markdown-only draft generation" >&2
  exit 1
}

grep -q "Do not generate PDF or DOCX application files" "$skill" || {
  echo "FAIL: Skill does not prohibit PDF and DOCX application generation" >&2
  exit 1
}

grep -q "Pause for the user's review" "$skill" || {
  echo "FAIL: Skill does not contain a mandatory user-review pause" >&2
  exit 1
}

if grep -q "Use document and PDF capabilities to create DOCX or PDF" "$skill"; then
  echo "FAIL: obsolete PDF-generation instruction remains in the Skill" >&2
  exit 1
fi

if grep -q "Ask for DOCX or PDF when submission-ready files are needed" "$readme"; then
  echo "FAIL: obsolete PDF-generation instruction remains in README" >&2
  exit 1
fi

if find "$repository_root/outputs" -type f -iname '*.pdf' -print -quit | grep -q .; then
  echo "FAIL: generated PDF files remain under outputs/" >&2
  exit 1
fi

echo "PASS: applications remain Markdown-only and stop for user review"
