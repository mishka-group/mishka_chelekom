#!/bin/bash
# SPDX-FileCopyrightText: 2026 Mishka Group contributors <https://github.com/mishka-group/mishka_chelekom/graphs/contributors>
#
# SPDX-License-Identifier: Apache-2.0
# Blocks git commands that lose work or publish it. The owner runs them by hand.
INPUT=$(cat)
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command')
DANGEROUS_PATTERNS=("git push" "git reset --hard" "git clean -fd" "git clean -f"
  "git branch -D" "git checkout \." "git restore \." "push --force" "reset --hard")
for pattern in "${DANGEROUS_PATTERNS[@]}"; do
  if echo "$COMMAND" | grep -qE "$pattern"; then
    echo "BLOCKED: '$COMMAND' matches '$pattern'. The user has prevented you from doing this." >&2
    exit 2
  fi
done
exit 0
