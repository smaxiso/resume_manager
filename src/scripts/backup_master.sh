#!/bin/bash
set -e

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT_DIR"

TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="resume/backups/$TIMESTAMP"
PDF_NAME="sumit_kumar.pdf"

if [ -d "$BACKUP_DIR" ]; then
  echo "Backup directory already exists: $BACKUP_DIR"
  exit 1
fi

mkdir -p "$BACKUP_DIR/src" "$BACKUP_DIR/resume"

cp -r src/master/* "$BACKUP_DIR/src/" 2>/dev/null || true
cp -r resume/master/* "$BACKUP_DIR/resume/" 2>/dev/null || true
find "$BACKUP_DIR" -name "*.log" -delete

while IFS= read -r -d '' pdf; do
  dir=$(dirname "$pdf")
  mv "$pdf" "$dir/${PDF_NAME%.pdf}_$TIMESTAMP.pdf"
done < <(find "$BACKUP_DIR/resume" -name "$PDF_NAME" -print0)

echo "Created backup of master resume at $BACKUP_DIR"

CHANGE_DESC=""
if [ -n "$1" ]; then
  CHANGE_DESC="$1"
elif [ -t 0 ] && [ -e /dev/tty ]; then
  echo "Enter a brief description of what changed in this version:"
  read -r CHANGE_DESC < /dev/tty || true
fi
CHANGE_DESC="${CHANGE_DESC:-Master backup snapshot}"

GEN_LOG="$ROOT_DIR/GENERATION_LOG.md"
if [ ! -f "$GEN_LOG" ]; then
  printf "# Resume Generation Log\n\nSingle source of truth tracking every \`master\` build, \`company\` scaffold/build, and \`backup\` snapshot.\n\n| Timestamp | Action | Scope | Template | Output / Path | Notes |\n| :--- | :--- | :--- | :--- | :--- | :--- |\n" > "$GEN_LOG"
fi
echo "| \`$(date '+%Y-%m-%d %H:%M:%S')\` | \`BACKUP\` | \`master\` | \`all\` | \`$BACKUP_DIR/\` | $CHANGE_DESC |" >> "$GEN_LOG"
