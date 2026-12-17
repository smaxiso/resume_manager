#!/bin/bash
set -e

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

COMPANY=""
TEMPLATE="all"
CUSTOM_OUTPUT_DIR=""
OUTPUT_NAME="sumit_kumar.pdf"

print_usage() {
    echo "Usage: $0 [options]"
    echo "Options:"
    echo "  -c, --company <name>       Company folder under companies/ (default: master)"
    echo "  -t, --template <name|all>  Template: charter_classic | iit_single_page | all (default: all)"
    echo "  -o, --output-dir <dir>     Override output directory (single-template builds only)"
    echo "  -n, --name <filename>      Output filename (default: sumit_kumar.pdf)"
    echo "  -l, --list                 List templates, companies, and last master build"
    echo "  -h, --help                 Show this help message"
}

list_status() {
    echo "Templates:"
    for d in templates/*/; do [ -d "$d" ] && echo "  - $(basename "$d")"; done
    echo "Master sources:"
    for d in master/src/*/; do [ -d "$d" ] && echo "  - $(basename "$d")"; done
    echo "Companies:"
    if [ -d companies ]; then
        for d in companies/*/; do [ -d "$d" ] && echo "  - $(basename "$d")"; done
    fi
    if [ -f master/GENERATION_LOG.md ]; then
        echo "Last master build:"
        grep '`master`' master/GENERATION_LOG.md | tail -n 2 || true
    fi
}

require_arg() {
    if [ -z "$2" ] || [[ "$2" == -* ]]; then
        echo "Error: $1 requires a value"
        print_usage
        exit 1
    fi
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        -c|--company)
            require_arg "$1" "$2"
            COMPANY="$2"
            shift 2
            ;;
        -t|--template)
            require_arg "$1" "$2"
            TEMPLATE="$2"
            shift 2
            ;;
        -o|--output-dir)
            require_arg "$1" "$2"
            CUSTOM_OUTPUT_DIR="$(realpath -m "$2")"
            shift 2
            ;;
        -n|--name)
            require_arg "$1" "$2"
            OUTPUT_NAME="$2"
            shift 2
            ;;
        -l|--list)
            list_status
            exit 0
            ;;
        -h|--help)
            print_usage
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            print_usage
            exit 1
            ;;
    esac
done

if [[ "$OUTPUT_NAME" != *.pdf ]]; then
    OUTPUT_NAME="${OUTPUT_NAME}.pdf"
fi

if ! command -v pdflatex &> /dev/null; then
    echo "Error: pdflatex is not installed."
    exit 1
fi

BASE_DIR="master"
if [ -n "$COMPANY" ]; then
    BASE_DIR="companies/$COMPANY"
fi

if [ ! -d "$BASE_DIR/src" ]; then
    echo "Error: Source directory not found: $BASE_DIR/src"
    exit 1
fi

if [ "$TEMPLATE" = "all" ]; then
    TEMPLATES=($(ls -1 "$BASE_DIR/src"))
else
    TEMPLATES=("$TEMPLATE")
fi

LOGS_DIR="$ROOT_DIR/logs"
mkdir -p "$LOGS_DIR"

for TPL in "${TEMPLATES[@]}"; do
    SRC_DIR="$BASE_DIR/src/$TPL"
    if [ ! -f "$SRC_DIR/main.tex" ]; then
        echo "Error: Missing $SRC_DIR/main.tex"
        exit 1
    fi

    if [ -n "$CUSTOM_OUTPUT_DIR" ] && [ "${#TEMPLATES[@]}" -eq 1 ]; then
        OUT_DIR="$CUSTOM_OUTPUT_DIR"
    else
        OUT_DIR="$ROOT_DIR/$BASE_DIR/resume/$TPL"
    fi
    mkdir -p "$OUT_DIR"

    echo "Building $BASE_DIR [$TPL] -> $OUT_DIR/$OUTPUT_NAME"
    set +e
    (
        cd "$SRC_DIR"
        pdflatex -interaction=nonstopmode -halt-on-error -output-directory="$OUT_DIR" -jobname="${OUTPUT_NAME%.pdf}" main.tex > /dev/null &&
        pdflatex -interaction=nonstopmode -halt-on-error -output-directory="$OUT_DIR" -jobname="${OUTPUT_NAME%.pdf}" main.tex | grep "Output written"
    )
    EXIT_CODE=${PIPESTATUS[0]}
    set -e

    TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
    SCOPE_TAG="${COMPANY:-master}_${TPL}"
    LOG_FILENAME="${SCOPE_TAG}_${TIMESTAMP}.log"

    rm -f "$OUT_DIR/${OUTPUT_NAME%.pdf}.aux" "$OUT_DIR/${OUTPUT_NAME%.pdf}.out"
    if [ -f "$OUT_DIR/${OUTPUT_NAME%.pdf}.log" ]; then
        mv "$OUT_DIR/${OUTPUT_NAME%.pdf}.log" "$LOGS_DIR/$LOG_FILENAME"
    fi

    if [ "$EXIT_CODE" -ne 0 ]; then
        echo "Build failed for $BASE_DIR [$TPL]. Last 25 log lines ($LOGS_DIR/$LOG_FILENAME):"
        tail -n 25 "$LOGS_DIR/$LOG_FILENAME" 2>/dev/null || true
        exit "$EXIT_CODE"
    fi

    GEN_LOG="$ROOT_DIR/master/GENERATION_LOG.md"
    if [ ! -f "$GEN_LOG" ]; then
        printf "# Resume Generation Log\n\nTracks every \`master\` and \`company\` resume build/scaffold with timestamps.\n\n| Timestamp | Action | Scope | Template | Output / Path |\n| :--- | :--- | :--- | :--- | :--- |\n" > "$GEN_LOG"
    fi
    REL_OUT="${OUT_DIR#$ROOT_DIR/}/$OUTPUT_NAME"
    echo "| \`$(date '+%Y-%m-%d %H:%M:%S')\` | \`BUILD\` | \`$BASE_DIR\` | \`$TPL\` | \`$REL_OUT\` |" >> "$GEN_LOG"

    echo "Success: $OUT_DIR/$OUTPUT_NAME (log: logs/$LOG_FILENAME)"
done
