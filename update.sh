#!/usr/bin/env bash
# Holt die neuesten Pakete aus quellen.txt, baut die Pacman-Datenbank und lädt
# beides ins Release "repo". Macht nichts, wenn schon alles aktuell ist.
# Braucht gh (angemeldet) und repo-add.
set -euo pipefail

name=memurame
tag=repo
target=${GITHUB_REPOSITORY:-Memurame/arch-repo}
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"

while read -r src; do
  echo "Hole Paket von $src"
  gh release download --repo "$src" --pattern '*.pkg.tar.zst'
done < <(grep -vE '^[[:space:]]*(#|$)' "$here/quellen.txt")

gh release view "$tag" --repo "$target" >/dev/null 2>&1 ||
  gh release create "$tag" --repo "$target" --title "Pacman-Repo" \
    --notes "Ablage für Pacman, wird automatisch aktualisiert. Einrichtung: siehe README."

online=$(gh release view "$tag" --repo "$target" --json assets -q '.assets[] | "\(.name) \(.digest)"')
changed=0
for db in "$name.db" "$name.files"; do
  grep -q "^$db " <<<"$online" || changed=1
done
for p in *.pkg.tar.zst; do
  sum=$(sha256sum "$p" | cut -d' ' -f1)
  grep -qxF "$p sha256:$sum" <<<"$online" || changed=1
done
[ "$changed" = 1 ] || { echo "Alles aktuell."; exit 0; }

repo-add "$name.db.tar.gz" ./*.pkg.tar.zst
# repo-add legt Symlinks an, hochgeladen werden echte Dateien
mkdir up
cp -L "$name.db" "$name.files" up/
# zuerst die Pakete, dann die Datenbank, die auf sie verweist
gh release upload "$tag" --repo "$target" --clobber ./*.pkg.tar.zst
gh release upload "$tag" --repo "$target" --clobber "up/$name.db" "up/$name.files"
