#!/usr/bin/env bash

set -euo pipefail

repository_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
installer="$repository_root/install.sh"

if [[ ! -f "$installer" ]]; then
  echo "FAIL: install.sh does not exist" >&2
  exit 1
fi

test_root="$(mktemp -d)"
trap 'rm -rf "$test_root"' EXIT

mkdir -p "$test_root/skills/enhance-cv"
touch "$test_root/skills/enhance-cv/SKILL.md"
cp "$installer" "$test_root/install.sh"
chmod +x "$test_root/install.sh"

first_output="$($test_root/install.sh)"
target="$test_root/.agents/skills/enhance-cv"

[[ -L "$target" ]] || {
  echo "FAIL: installer did not create a skill symlink" >&2
  exit 1
}

[[ "$(readlink "$target")" == "../../skills/enhance-cv" ]] || {
  echo "FAIL: installer created an unexpected symlink target" >&2
  exit 1
}

[[ "$first_output" == *"Installed Enhance CV"* ]] || {
  echo "FAIL: first installation did not report success" >&2
  exit 1
}

second_output="$($test_root/install.sh)"
[[ "$second_output" == *"already installed"* ]] || {
  echo "FAIL: repeated installation was not idempotent" >&2
  exit 1
}

rm "$target"
mkdir "$target"

if "$test_root/install.sh" >"$test_root/conflict.out" 2>"$test_root/conflict.err"; then
  echo "FAIL: installer overwrote an existing target" >&2
  exit 1
fi

grep -q "Refusing to overwrite" "$test_root/conflict.err" || {
  echo "FAIL: installer did not explain the conflict" >&2
  exit 1
}

echo "PASS: install.sh creates, reuses, and safely protects the project skill link"
