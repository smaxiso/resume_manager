#!/bin/bash
set -e

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if [ -z "$1" ]; then
  echo "Usage: $0 <company_name> [--template charter_classic|iit_single_page|all]"
  echo "Available templates in templates/:"
  ls -1 templates/ 2>/dev/null || true
  exit 1
fi

COMPANY=$1
TEMPLATE="all"

if [ "$2" = "--template" ] && [ -n "$3" ]; then
  TEMPLATE="$3"
elif [ -n "$2" ]; then
  TEMPLATE="$2"
fi

COMPANY_DIR="companies/$COMPANY"
if [ -d "$COMPANY_DIR" ]; then
  echo "Company directory already exists: $COMPANY_DIR"
  exit 1
fi

if [ "$TEMPLATE" = "all" ]; then
  TEMPLATES=($(ls -1 templates/))
else
  if [ ! -d "templates/$TEMPLATE" ]; then
    echo "Unknown template: $TEMPLATE"
    ls -1 templates/
    exit 1
  fi
  TEMPLATES=("$TEMPLATE")
fi

for TPL in "${TEMPLATES[@]}"; do
  mkdir -p "$COMPANY_DIR/src/$TPL" "$COMPANY_DIR/resume/$TPL"
  if [ -d "master/src/$TPL" ]; then
    cp -r "master/src/$TPL/"* "$COMPANY_DIR/src/$TPL/"
  else
    cp -r "templates/$TPL/"* "$COMPANY_DIR/src/$TPL/"
  fi
done

echo "Created company resume workspace: $COMPANY_DIR (templates: ${TEMPLATES[*]})"
echo "Edit:  $COMPANY_DIR/src/<template>/main.tex"
echo "Build: ./scripts/build_resume.sh --company $COMPANY --template $TEMPLATE"

TEMP_FILE=$(mktemp)
echo -e "# Resume Changelog\n\n## [$(date +"%Y-%m-%d")]\n- Created company-specific resume for $COMPANY (templates: ${TEMPLATES[*]})\n" > "$TEMP_FILE"
if [ -f CHANGELOG.md ]; then
  grep -v "^# Resume Changelog" CHANGELOG.md >> "$TEMP_FILE" || true
  mv "$TEMP_FILE" CHANGELOG.md
else
  mv "$TEMP_FILE" CHANGELOG.md
fi
echo "CHANGELOG.md has been updated"

GEN_LOG="master/GENERATION_LOG.md"
if [ ! -f "$GEN_LOG" ]; then
  printf "# Resume Generation Log\n\nTracks every \`master\` and \`company\` resume build/scaffold with timestamps.\n\n| Timestamp | Action | Scope | Template | Output / Path |\n| :--- | :--- | :--- | :--- | :--- |\n" > "$GEN_LOG"
fi
echo "| \`$(date '+%Y-%m-%d %H:%M:%S')\` | \`SCAFFOLD\` | \`$COMPANY_DIR\` | \`${TEMPLATES[*]}\` | \`$COMPANY_DIR/src/\` |" >> "$GEN_LOG"
