#!/usr/bin/env bash
# Writes bucket/adpdf.json on stdout for the release whose files <dir> holds: the Windows x64 executable and the four
# notices the release attaches beside it, already checked against its attestation, and assets.tsv, their download URLs
# (select-release.sh). Each URL is pinned to the SHA-256 of the file checked. Scoop saves the executable as adpdf.exe
# (the URL's #/ fragment) and makes it the adpdf command (bin); the notices keep their names, beside it.
#
# Usage: render-manifest.sh <dir> <version>
set -euo pipefail
# A failure inside $(...) stops the run too, not only the substitution.
shopt -s inherit_errexit

dir="${1:?directory required}"
version="${2:?version required}"

url() {
  local found
  found="$(awk -F '\t' -v name="$1" '$1 == name { print $2 }' "$dir/assets.tsv")"
  [[ "$found" =~ ^https://github\.com/AdCodicem/AdCodicem\.Pdf/releases/download/[^[:space:]\"#]+$ ]] ||
    { echo "::error::No usable download URL for $1 ('$found')." >&2; exit 1; }
  echo "$found"
}

digest() {
  [[ -s "$dir/$1" ]] || { echo "::error::$dir/$1 is missing or empty." >&2; exit 1; }
  sha256sum "$dir/$1" | cut -d ' ' -f 1
}

# Each in a variable of its own first: a failed substitution inside the jq call would pass an empty string on.
files=("adpdf-$version-win-x64.exe" NOTICE LICENSE-arlington-pdf-model LICENSE-dotnet.txt THIRD-PARTY-NOTICES-dotnet.txt)
urls=() hashes=()
for file in "${files[@]}"; do
  address="$(url "$file")"
  sum="$(digest "$file")"
  urls+=("$address") hashes+=("$sum")
done
urls[0]+="#/adpdf.exe"

jq -n --arg version "$version" \
  --args '{
    "##": ["Written by the update workflow (.github/workflows/update.yml) from AdCodicem.Pdf'"'"'s release of adpdf \($version):",
      "every file it names was checked against the build provenance attestation of that release.",
      "A change made here by hand is overwritten by the next release."],
    version: $version,
    description: "Read, validate, repair, merge and split PDF documents",
    homepage: "https://adcodicem.github.io/AdCodicem.Pdf/",
    license: "MIT",
    architecture: { "64bit": { url: $ARGS.positional[0:5], hash: $ARGS.positional[5:10] } },
    bin: "adpdf.exe"
  }' "${urls[@]}" "${hashes[@]}"
