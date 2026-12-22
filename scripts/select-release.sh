#!/usr/bin/env bash
# Picks the AdCodicem.Pdf release the manifest follows: the latest stable release once one exists, the latest preview
# before that. Writes tag=, version= and changed= lines for $GITHUB_OUTPUT on stdout, and, when the manifest is to
# change, the release's asset names and download URLs to <dir>/assets.tsv.
#
# changed=false, with a notice, when that release attaches no adpdf executable for Windows x64 (no release before the
# first preview built after AdCodicem/AdCodicem.Pdf#1075 does), or when bucket/adpdf.json already installs it.
#
# Usage: select-release.sh <owner/repo> <dir>
set -euo pipefail
shopt -s inherit_errexit

repo="${1:?owner/repo required}"
dir="${2:?output directory required}"

releases="$(gh api "repos/$repo/releases?per_page=100")"
release="$(jq -c '[.[] | select(.draft | not)] as $all
  | ($all | map(select(.prerelease | not)) | first) // ($all | first) // empty' <<<"$releases")"
[[ -n "$release" ]] || { echo "::notice::$repo has no published release." >&2; echo "changed=false"; exit 0; }

tag="$(jq -r '.tag_name' <<<"$release")"
version="${tag#v}"
version="${version#preview/}"
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$ ]] ||
  { echo "::error::Release $tag gives no version of a usable shape ('$version')." >&2; exit 1; }
echo "tag=$tag"
echo "version=$version"

name="adpdf-$version-win-x64.exe"
jq -e --arg name "$name" 'any(.assets[]; .name == $name)' <<<"$release" > /dev/null ||
  { echo "::notice::$tag attaches no $name: nothing to install yet." >&2; echo "changed=false"; exit 0; }

current="$(jq -r '.version // empty' bucket/adpdf.json 2>/dev/null || true)"
if [[ "$current" == "$version" ]]; then
  echo "::notice::bucket/adpdf.json already installs $version." >&2
  echo "changed=false"
  exit 0
fi

mkdir -p "$dir"
jq -r '.assets[] | [.name, .browser_download_url] | @tsv' <<<"$release" > "$dir/assets.tsv"
echo "changed=true"
