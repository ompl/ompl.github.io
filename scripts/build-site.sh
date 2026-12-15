#!/usr/bin/env bash
# Build the OMPL website from an OMPL source checkout and merge in the
# hand-maintained files kept in this repository under static/.
#
# Usage: scripts/build-site.sh <ompl-source-dir> <output-dir>
#
# Requires cmake, doxygen and graphviz (dot); latexmk is optional (OMPL
# primer PDF). The OMPL checkout must have a standalone doc/CMakeLists.txt.
set -euo pipefail

if [ $# -ne 2 ]; then
    echo "usage: $0 <ompl-source-dir> <output-dir>" >&2
    exit 1
fi

ompl_src=$(realpath "$1")
out=$(realpath -m "$2")
repo=$(cd "$(dirname "$0")/.." && pwd)
build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT

echo "Using $(doxygen --version | head -1) to build docs from ${ompl_src}"

# doc/ is a standalone CMake project; ompl_doc runs doxygen and does not
# compile OMPL.
cmake -S "$ompl_src/doc" -B "$build"
cmake --build "$build" --target ompl_doc

rm -rf "$out"
mkdir -p "$out"
cp -a "$build/ompl_doc/." "$out/"

# Hand-maintained files (blog posts, downloads, CNAME, ...) are copied on
# top of the generated docs. Report any generated file they replace.
(cd "$repo/static" && find . -type f) | while read -r f; do
    if [ -e "$out/$f" ]; then
        echo "note: static/${f#./} replaces a generated file"
    fi
done
cp -a "$repo/static/." "$out/"

echo "Site written to $out"
