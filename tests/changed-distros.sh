#!/usr/bin/env bash
# Reads changed file paths, one per line, and prints the distributions to build as a JSON list.
# A file this script doesn't know builds everything, so a new build input is never skipped.
set -euo pipefail

debian=false
fedora=false
while IFS= read -r file; do
  case "$file" in
    debian/*) debian=true ;;
    fedora/*) fedora=true ;;
    # In no build: docs, the artwork sources, repository settings and the live session test.
    # Artifact Hub's file is only read when publishing, which pull requests never do.
    README.md | LICENSE | .gitignore | cosign.pub | artifacthub-repo.yml | repo_files/* | \
      branding/README.md | branding/mark.svg | branding/render.sh | .github/renovate.json | \
      .github/workflows/live-config-tests.yml | tests/live-screen-lock.sh) ;;
    *) debian=true fedora=true ;;
  esac
done

case "$debian,$fedora" in
  true,true) echo '["debian","fedora"]' ;;
  true,false) echo '["debian"]' ;;
  false,true) echo '["fedora"]' ;;
  *) echo '[]' ;;
esac
