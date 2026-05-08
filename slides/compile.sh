#!/usr/bin/env bash
# compile.sh — compile a .tex file with a Docker-based TeX Live.
# No local pdflatex needed; just Docker.
#
# Usage:
#   ./compile.sh                          # compile beamer-securitynative.tex
#   ./compile.sh other.tex                # compile a different file
#   ./compile.sh -p 2 file.tex            # run pdflatex N times (refs/TOC)
#   ./compile.sh -i texlive/texlive:latest-medium file.tex
#                                         # use a smaller image
#
# Notes:
#   - Mounts the parent directory of the cwd, so relative paths like
#     ../backgrounds/foo.png resolve.
#   - Runs as the host UID/GID so output files aren't owned by root.
#   - First run pulls the texlive/texlive image (~5 GB on full).

set -euo pipefail

IMAGE="${OFFICE_SKILLS_TEXLIVE_IMAGE:-texlive/texlive:latest}"
PASSES=1

usage() {
  sed -n '2,18p' "$0" | sed 's/^# \{0,1\}//'
}

while getopts "i:p:h" opt; do
  case "$opt" in
    i) IMAGE="$OPTARG" ;;
    p) PASSES="$OPTARG" ;;
    h) usage; exit 0 ;;
    *) usage >&2; exit 1 ;;
  esac
done
shift $((OPTIND - 1))

TEX="${1:-beamer-securitynative.tex}"

if [ ! -f "$TEX" ]; then
  echo "error: $TEX not found in $(pwd)" >&2
  exit 1
fi

if ! command -v docker >/dev/null 2>&1; then
  echo "error: docker not on PATH — install Docker Desktop or docker-ce first" >&2
  exit 1
fi

PARENT="$(cd "$(pwd)/.." && pwd)"
SUBDIR="$(basename "$(pwd)")"

for ((i=1; i<=PASSES; i++)); do
  echo "[pass $i/$PASSES] pdflatex $TEX  (image: $IMAGE)"
  docker run --rm \
    -v "$PARENT":/work \
    -w "/work/$SUBDIR" \
    -u "$(id -u):$(id -g)" \
    "$IMAGE" \
    pdflatex -interaction=nonstopmode -halt-on-error "$TEX"
done

echo "Wrote $(pwd)/${TEX%.tex}.pdf"
