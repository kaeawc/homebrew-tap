#!/usr/bin/env bash
# Checks an installed kaeawc/tap/simee against the release archives brew downloaded for it:
#
#   .github/scripts/check-simee.sh
#
# Every file must be in the keg byte for byte as released, and on macOS every signature must verify
# (simee.app with everything in it) and emu must keep its Hypervisor.framework entitlement. One
# exception: Homebrew writes its own path into a library released with an absolute install name
# (0.6.0's ios-helpers/*.dylib) and signs it again, so of those only the signature is checked.
set -euo pipefail

brew=${BREW:-brew}
keg=$(cd "$("$brew" --prefix kaeawc/tap/simee)" && pwd -P)
version=$(basename "$keg")
version=${version%_*}
cache=$("$brew" --cache)/downloads
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
fails=0
compared=0
fail() {
  echo "FAIL $*" >&2
  fails=$((fails + 1))
}
mac() { [[ $(uname) == Darwin ]]; }

# compare DIR DEST...: each file under DIR is the same in one of the DESTs.
compare() {
  local dir=$1 file dest found id
  shift
  while IFS= read -r file; do
    found=
    for dest in "$@"; do
      [[ -f $dest/$file ]] && found=$dest/$file && break
    done
    if [[ -z $found ]]; then
      fail "$file is missing from $keg"
      continue
    fi
    compared=$((compared + 1))
    cmp -s "$dir/$file" "$found" && continue
    if mac && [[ $file == *.dylib ]]; then
      id=$(otool -D "$dir/$file" | tail -n 1)
      if [[ $id == /* ]]; then
        echo "note $file: released with the absolute install name $id, which Homebrew rewrote"
        continue
      fi
    fi
    fail "$file differs from the release"
  done < <(cd "$dir" && find . -type f | sed 's#^\./##' | sort)
}

mkdir "$work/cli" "$work/desktop"
archives=("$cache"/*--simee-v"$version"-*.tar.gz)
[[ ${#archives[@]} == 1 && -f ${archives[0]} ]] || { echo "no single simee $version archive in $cache" >&2; exit 1; }
tar xzf "${archives[0]}" -C "$work/cli" --strip-components 1
# Homebrew moves the README, license and changelog to the keg's top.
compare "$work/cli" "$keg/libexec" "$keg"

desktop=("$cache"/*--simee-desktop-v"$version"-*.tar.gz)
if [[ -f ${desktop[0]} ]]; then
  tar xzf "${desktop[0]}" -C "$work/desktop"
  if mac; then compare "$work/desktop" "$keg"; else compare "$work/desktop" "$keg/libexec"; fi
fi

if mac; then
  signed=0
  while IFS= read -r file; do
    [[ $(file -b "$file") == *Mach-O* ]] || continue
    signed=$((signed + 1))
    codesign --verify --strict "$file" || fail "bad signature: $file"
  done < <(find "$keg" -type f)
  if [[ -d $keg/simee.app ]]; then
    codesign --verify --deep --strict "$keg/simee.app" || fail "bad signature: simee.app"
  fi
  for emu in "$keg/libexec/emu" "$keg/libexec/emulator/emu"; do
    [[ $(codesign -d --entitlements - "$emu" 2>&1) == *com.apple.security.hypervisor* ]] ||
      fail "$emu lost its Hypervisor.framework entitlement"
  done
  echo "$signed Mach-O files checked for a valid signature"
fi
[[ $fails == 0 ]] || { echo "$fails problems in $keg" >&2; exit 1; }
echo "$keg: $compared files compared with the release"
