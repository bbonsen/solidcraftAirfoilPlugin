#!/usr/bin/env bash
# Tests for .github/scripts/tag-at-commit.sh against a throwaway local remote, including the
# race from issue #12: a tag pushed at another commit while a release build runs.
set -uo pipefail
script=$(cd "$(dirname "$0")/.." && pwd)/.github/scripts/tag-at-commit.sh
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
fails=0
ok()   { echo "ok   - $1"; }
bad()  { echo "FAIL - $1"; fails=$((fails + 1)); }
pass() { if "${@:2}" >"$work/log" 2>&1; then ok "$1"; else bad "$1"; cat "$work/log"; fi; }
fail() { if "${@:2}" >"$work/log" 2>&1; then bad "$1 (should have failed)"; cat "$work/log"; else ok "$1"; fi; }

git init -q --bare "$work/remote.git"
git init -q "$work/repo" && cd "$work/repo"
git config user.name t && git config user.email t@example.com
git remote add origin "$work/remote.git"
git commit -q --allow-empty -m A && A=$(git rev-parse HEAD)
git commit -q --allow-empty -m B && B=$(git rev-parse HEAD)
git push -q origin HEAD:refs/heads/main

fail "check: missing tag"                     "$script" check v1.0.0 "$B"
pass "pin: creates the tag at the built commit" "$script" pin v1.0.0 "$B"
pass "check: tag at the built commit"         "$script" check v1.0.0 "$B"
pass "pin: again at the same commit is fine"  "$script" pin v1.0.0 "$B"
fail "check: tag at another commit"           "$script" check v1.0.0 "$A"

# Issue #12: the manual run builds B for v2.0.0; meanwhile v2.0.0 is pushed by hand at A.
git push -q origin "$A:refs/tags/v2.0.0"
fail "pin: refuses a tag pushed elsewhere during the build" "$script" pin v2.0.0 "$B"
[ "$(git ls-remote origin refs/tags/v2.0.0 | cut -f1)" = "$A" ] \
  && ok "pin: did not move the existing tag" || bad "pin: moved the existing tag"

# Annotated tags resolve to the commit they point at.
git tag -a -m "release" v3.0.0 "$B" && git push -q origin refs/tags/v3.0.0
pass "check: annotated tag at the built commit"  "$script" check v3.0.0 "$B"
fail "check: annotated tag at another commit"    "$script" check v3.0.0 "$A"
pass "pin: annotated tag at the built commit"    "$script" pin v3.0.0 "$B"

# A tag whose name is a prefix of another must not match it.
git push -q origin "$B:refs/tags/v4.0.0-rc1"
fail "check: v4.0.0 is not v4.0.0-rc1"           "$script" check v4.0.0 "$B"

# The Publish step: the check runs before gh, so nothing is uploaded when it fails.
mkdir -p "$work/bin"; printf '#!/bin/sh\necho "$@" >> %s/gh.log\n' "$work" > "$work/bin/gh"; chmod +x "$work/bin/gh"
publish() { "$script" check "$1" "$2" && PATH="$work/bin:$PATH" gh release create "$1" --verify-tag; }
fail "publish: aborts before gh when the tag moved" publish v2.0.0 "$B"
[ ! -e "$work/gh.log" ] && ok "publish: gh was not called" || bad "publish: gh was called"
pass "publish: runs gh when the tag is right"    publish v1.0.0 "$B"

echo; [ "$fails" -eq 0 ] && echo "all passed" || { echo "$fails failed"; exit 1; }
