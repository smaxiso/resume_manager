#!/bin/bash
set -e

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT_DIR"

echo "Setting up git hooks for resume management..."

if [ ! -d ".git" ]; then
  echo "Error: Not inside a git repository"
  exit 1
fi

mkdir -p .git/hooks

if [ -f "src/git-hooks/pre-commit" ]; then
  cp src/git-hooks/pre-commit .git/hooks/pre-commit
  chmod +x .git/hooks/pre-commit
  echo "Pre-commit hook installed at .git/hooks/pre-commit"
else
  echo "Error: src/git-hooks/pre-commit not found"
  exit 1
fi
