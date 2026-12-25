#!/usr/bin/env bash
# Tests changed-distros.sh.
set -euo pipefail
cd "$(dirname "$0")/.."

check() {
  local expected="$1" actual
  shift
  actual="$(if (($#)); then printf '%s\n' "$@"; fi | tests/changed-distros.sh)"
  if [[ "$actual" != "$expected" ]]; then
    echo "Expected $expected for: $*, got $actual" >&2
    exit 1
  fi
}

both='["debian","fedora"]'
check '[]'
check '["debian"]' debian/build.sh
check '["debian"]' debian/live/config/package-lists/desktop.list.chroot README.md
check '["fedora"]' fedora/desktop.list
check '["fedora"]' LICENSE fedora/Containerfile
check "$both" debian/raspberry-pi.sh fedora/raspberry-pi.sh
check "$both" fedora/raspberry-pi.sh debian/raspberry-pi.sh

# Every file outside the two folders either feeds both builds or is listed as in none.
ignored=(README.md LICENSE .gitignore cosign.pub artifacthub-repo.yml branding/README.md
  branding/mark.svg branding/render.sh .github/renovate.json
  .github/workflows/live-config-tests.yml tests/live-screen-lock.sh
  repo_files/amy-logo-black.png repo_files/amy-logo-white.png)
for file in "${ignored[@]}"; do
  [[ -f "$file" ]] || { echo "$file is gone, so remove it from changed-distros.sh" >&2; exit 1; }
  check '[]' "$file"
done
check '[]' "${ignored[@]}"
while IFS= read -r file; do
  [[ " ${ignored[*]} " == *" $file "* ]] || check "$both" "$file"
done < <(git ls-files -- ':!debian' ':!fedora')
check "$both" .github/workflows/build.yml
check "$both" Justfile
check "$both" branding/usr/share/plymouth/themes/amyos/amyos.plymouth
check "$both" tests/boot-iso.sh
check "$both" a-new-file
check "$both" README.md a-new-file fedora/build.sh
echo "changed-distros.sh picks the right builds."
