#!/usr/bin/env bash
# Make sure a release tag on the remote points at the commit that was built.
#
#   tag-at-commit.sh check TAG COMMIT   fail unless TAG on the remote resolves to COMMIT
#   tag-at-commit.sh pin   TAG COMMIT   create TAG at COMMIT on the remote (never forced);
#                                       if it already exists, it has to resolve to COMMIT
#
# Annotated tags are resolved to the commit they point at. REMOTE (default origin) names the
# remote. Exits non-zero, with a GitHub Actions error, when the tag is missing or elsewhere.
set -euo pipefail

mode=${1:?mode: check or pin}
tag=${2:?tag}
commit=$(git rev-parse --verify "${3:?commit}^{commit}")
remote=${REMOTE:-origin}

# The commit TAG resolves to on the remote, or nothing when the tag does not exist there.
remote_commit() {
  local out peeled plain
  out=$(git ls-remote "$remote" "refs/tags/$1" "refs/tags/$1^{}")
  peeled=$(awk -v r="refs/tags/$1^{}" '$2 == r {print $1}' <<<"$out")
  plain=$(awk -v r="refs/tags/$1" '$2 == r {print $1}' <<<"$out")
  echo "${peeled:-$plain}"
}

check() {
  local found
  found=$(remote_commit "$tag")
  if [ -z "$found" ]; then
    echo "::error::Tag $tag does not exist on $remote."; return 1
  fi
  if [ "$found" != "$commit" ]; then
    echo "::error::Tag $tag points at $found, but the release was built from $commit. Nothing was published; move or delete the tag, or release a new version."
    return 1
  fi
  echo "Tag $tag points at the built commit $commit."
}

case "$mode" in
  check) check ;;
  pin)
    if git push "$remote" "$commit:refs/tags/$tag"; then
      echo "Created tag $tag at $commit."
    else
      # The push is not forced, so it fails if the tag appeared meanwhile; accept it only
      # if it is at the same commit.
      echo "Could not create $tag; checking the existing tag."
    fi
    check ;;
  *) echo "unknown mode $mode" >&2; exit 2 ;;
esac
