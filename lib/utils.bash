#!/usr/bin/env bash
# Shared by the commands in bin/.
set -euo pipefail

repo=https://github.com/automatio-co/cli

fail() {
  echo "asdf-automatio: $1" >&2
  exit 1
}

# All versions, oldest first. Read with git, so there is no API limit.
list_versions() {
  local tags
  tags="$(git ls-remote --tags --refs "$repo")" || fail "could not read the versions from $repo"
  sed -n 's#.*refs/tags/v\([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\)$#\1#p' <<<"$tags" |
    sort -t. -k1,1n -k2,2n -k3,3n
}

archive_name() {
  local os arch
  case "$(uname -s)" in
    Linux) os=linux ;;
    Darwin) os=darwin ;;
    *) fail "there is no build for $(uname -s)" ;;
  esac
  case "$(uname -m)" in
    x86_64 | amd64) arch=amd64 ;;
    arm64 | aarch64) arch=arm64 ;;
    *) fail "there is no build for $(uname -m)" ;;
  esac
  echo "automatio_${os}_${arch}.tar.gz"
}

checksum() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | cut -d' ' -f1
  else
    shasum -a 256 "$1" | cut -d' ' -f1
  fi
}
