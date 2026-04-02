#!/usr/bin/env bash
#
# latex2docx - Convert LaTeX documents to Word (.docx) using pandoc
#
# Usage: latex2docx.sh <input.tex> [output.docx] [references.bib]
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FILTER="${SCRIPT_DIR}/filters/cleanup.lua"

usage() {
    cat <<EOF
Usage: $(basename "$0") <input.tex> [output.docx] [references.bib]

Arguments:
  input.tex       LaTeX source file (required)
  output.docx     Output Word file (default: same name as input with .docx extension)
  references.bib  BibTeX bibliography file (auto-detected if not specified)

Options:
  -h, --help      Show this help message

Requirements:
  - pandoc (https://pandoc.org)

Examples:
  $(basename "$0") paper.tex
  $(basename "$0") paper.tex paper.docx
  $(basename "$0") paper.tex paper.docx refs.bib
EOF
    exit 0
}

# Help flag
[[ "${1:-}" == "-h" || "${1:-}" == "--help" ]] && usage

# Validate input
if [[ $# -lt 1 ]]; then
    echo "Error: No input file specified." >&2
    usage
fi

INPUT="$1"
if [[ ! -f "$INPUT" ]]; then
    echo "Error: File '$INPUT' not found." >&2
    exit 1
fi

# Check pandoc
if ! command -v pandoc &>/dev/null; then
    echo "Error: pandoc is not installed. Install it from https://pandoc.org" >&2
    exit 1
fi

# Derive output path
INPUT_DIR="$(cd "$(dirname "$INPUT")" && pwd)"
INPUT_BASE="$(basename "$INPUT" .tex)"
OUTPUT="${2:-${INPUT_DIR}/${INPUT_BASE}.docx}"

# Auto-detect bibliography
BIB="${3:-}"
if [[ -z "$BIB" ]]; then
    # Try to find .bib file referenced in the .tex
    BIB_NAME=$(grep -oP '\\bibliography\{\K[^}]+' "$INPUT" 2>/dev/null | head -1 || true)
    if [[ -n "$BIB_NAME" ]]; then
        # Try relative to input file
        for candidate in "${INPUT_DIR}/${BIB_NAME}.bib" "${INPUT_DIR}/${BIB_NAME}"; do
            if [[ -f "$candidate" ]]; then
                BIB="$candidate"
                break
            fi
        done
    fi
    # Fallback: look for any .bib in the same directory
    if [[ -z "$BIB" ]]; then
        BIB=$(find "$INPUT_DIR" -maxdepth 1 -name '*.bib' -print -quit 2>/dev/null || true)
    fi
fi

# Build pandoc arguments
PANDOC_ARGS=(
    "$INPUT"
    --from=latex
    --to=docx
    --output="$OUTPUT"
)

# Add lua filter if available
if [[ -f "$FILTER" ]]; then
    PANDOC_ARGS+=(--lua-filter="$FILTER")
fi

# Add bibliography if found
if [[ -n "$BIB" && -f "$BIB" ]]; then
    PANDOC_ARGS+=(--citeproc --bibliography="$BIB")
    echo "Using bibliography: $BIB"
fi

echo "Converting: $INPUT -> $OUTPUT"
pandoc "${PANDOC_ARGS[@]}"

echo "Done: $OUTPUT ($(du -h "$OUTPUT" | cut -f1))"
