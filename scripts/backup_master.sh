#!/bin/bash
set -e

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="backups/$TIMESTAMP"
PDF_NAME="sumit_kumar.pdf"

if [ -d "$BACKUP_DIR" ]; then
  echo "Backup directory already exists: $BACKUP_DIR"
  exit 1
fi

mkdir -p "$BACKUP_DIR/src" "$BACKUP_DIR/resume"

cp -r master/src/* "$BACKUP_DIR/src/" 2>/dev/null || true
cp -r master/resume/* "$BACKUP_DIR/resume/" 2>/dev/null || true
find "$BACKUP_DIR" -name "*.log" -delete

while IFS= read -r -d '' pdf; do
  dir=$(dirname "$pdf")
  mv "$pdf" "$dir/${PDF_NAME%.pdf}_$TIMESTAMP.pdf"
done < <(find "$BACKUP_DIR/resume" -name "$PDF_NAME" -print0)

echo "Created backup of master resume at $BACKUP_DIR"

CURRENT_DATE=$(date +"%Y-%m-%d")
if [ -n "$1" ]; then
  CHANGE_DESC="$1"
elif [ -t 0 ] && [ -e /dev/tty ]; then
  echo "Enter a brief description of what changed in this version:"
  read -r CHANGE_DESC < /dev/tty || true
fi
CHANGE_DESC="${CHANGE_DESC:-Backup created}"

TEMP_FILE=$(mktemp)
echo -e "# Resume Changelog\n\n## [$CURRENT_DATE]\n- [$TIMESTAMP] $CHANGE_DESC\n" > "$TEMP_FILE"
if [ -f CHANGELOG.md ]; then
  grep -v "^# Resume Changelog" CHANGELOG.md >> "$TEMP_FILE" || true
  mv "$TEMP_FILE" CHANGELOG.md
else
  mv "$TEMP_FILE" CHANGELOG.md
fi
echo "CHANGELOG.md has been updated with the backup entry"
