#!/usr/bin/env bash
# Installs kaeawc/tap/simee as people do, on a machine that has none (CI): the formula before this
# one and an upgrade to this one, then this one afresh, with `brew test` and an uninstall. brew
# exits 1 when it can't fix a library's linkage, which fails the check, and check-simee.sh compares
# what was installed with the release each time. Needs the whole history (the formula before) and
# this checkout as the tap.
set -euo pipefail

# The cleanup after an upgrade deletes the archives check-simee.sh compares with.
export HOMEBREW_NO_INSTALL_CLEANUP=1

cd "$(dirname "$0")/../.."
name=kaeawc/tap/simee
formula=Formula/simee.rb
if brew list --versions simee; then
  echo "simee is installed here already: this check would remove it" >&2
  exit 1
fi

# What brew compares to decide on an upgrade: the version, in the urls, and the revision.
release() { grep -E '^ *(url|revision) ' | sort; }
current=$(release <"$formula")
work=$(mktemp -d)
cp "$formula" "$work/current.rb"
trap 'cp "$work/current.rb" "$formula"; rm -rf "$work"' EXIT
previous=
while read -r commit; do
  if [[ $(git show "$commit:$formula" | release) != "$current" ]]; then
    previous=$commit
    break
  fi
done < <(git log --format=%H -- "$formula")

if [[ -n $previous ]]; then
  echo "== Upgrade from $previous"
  git show "$previous:$formula" >"$formula"
  # The formula before may be a broken one (0.6.0 without a revision was): only the upgrade counts.
  brew install --formula "$name" || echo "the formula before this one installs with an error"
  brew list --versions simee
  cp "$work/current.rb" "$formula"
  brew upgrade --formula "$name"
  .github/scripts/check-simee.sh
  brew uninstall --force simee
fi

echo "== Fresh install"
brew install --formula "$name"
.github/scripts/check-simee.sh
brew test "$name"
simee --version
brew uninstall simee
if [[ -e $(brew --cellar)/simee || -e $(brew --prefix)/bin/simee || -e $(brew --prefix)/bin/emu ]]; then
  echo "brew uninstall left files of simee behind" >&2
  exit 1
fi
