#!/bin/bash
set -e

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT_DIR"

if [ -z "$1" ]; then
  echo "Usage: $0 <company_name> [--template charter_classic|iit_single_page|all]"
  echo "Available templates in src/templates/:"
  ls -1 src/templates/ 2>/dev/null || true
  exit 1
fi

COMPANY=$1
TEMPLATE="all"

if [ "$2" = "--template" ] && [ -n "$3" ]; then
  TEMPLATE="$3"
elif [ -n "$2" ]; then
  TEMPLATE="$2"
fi

SRC_DIR="src/companies/$COMPANY"
OUT_DIR="resume/companies/$COMPANY"

if [ -d "$SRC_DIR" ]; then
  echo "Company directory already exists: $SRC_DIR"
  exit 1
fi

if [ "$TEMPLATE" = "all" ]; then
  TEMPLATES=($(ls -1 src/templates/))
else
  if [ ! -d "src/templates/$TEMPLATE" ]; then
    echo "Unknown template: $TEMPLATE"
    ls -1 src/templates/
    exit 1
  fi
  TEMPLATES=("$TEMPLATE")
fi

for TPL in "${TEMPLATES[@]}"; do
  mkdir -p "$SRC_DIR/$TPL" "$OUT_DIR/$TPL"
  if [ -d "src/master/$TPL" ]; then
    cp -r "src/master/$TPL/"* "$SRC_DIR/$TPL/"
  else
    cp -r "src/templates/$TPL/"* "$SRC_DIR/$TPL/"
  fi
done

echo "Created company resume workspace:"
echo "  Source: $SRC_DIR/<template>/"
echo "  Output: $OUT_DIR/<template>/sumit_kumar.pdf"
echo "Build: make company NAME=$COMPANY"

GEN_LOG="$ROOT_DIR/GENERATION_LOG.md"
if [ ! -f "$GEN_LOG" ]; then
  printf "# Resume Generation Log\n\nSingle source of truth tracking every \`master\` build, \`company\` scaffold/build, and \`backup\` snapshot.\n\n| Timestamp | Action | Scope | Template | Output / Path | Notes |\n| :--- | :--- | :--- | :--- | :--- | :--- |\n" > "$GEN_LOG"
fi
echo "| \`$(date '+%Y-%m-%d %H:%M:%S')\` | \`SCAFFOLD\` | \`companies/$COMPANY\` | \`${TEMPLATES[*]}\` | \`$SRC_DIR/\` | New company workspace |" >> "$GEN_LOG"
