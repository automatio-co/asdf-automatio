#!/usr/bin/env bash
# Runs the plugin's commands against the real releases, without asdf.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
check() {
  if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else
    echo "FAIL $1: expected \"$3\" in \"$2\""
    exit 1
  fi
}
work="$(mktemp -d)"
check "lists the versions, oldest first" "$(bin/list-all)" "1.0.0 1.1.0"
check "the newest of 1.0 is 1.0.x" "$(bin/latest-stable 1.0)" "1.0."
check "an unknown start is refused" "$(bin/latest-stable 99 2>&1 || true)" "no version starts with 99"

export ASDF_INSTALL_TYPE=version ASDF_INSTALL_VERSION=1.0.0
export ASDF_DOWNLOAD_PATH="$work/download" ASDF_INSTALL_PATH="$work/a folder"
bin/download
check "only the program is kept" "$(ls "$ASDF_DOWNLOAD_PATH")" "automatio"
check "installs the version asked for" "$(bin/install)" "1.0.0"

export ASDF_INSTALL_VERSION=9.9.9
check "a version that does not exist" "$(bin/download 2>&1 || true)" "could not load"
export ASDF_INSTALL_TYPE=ref
check "a git ref is refused" "$(bin/download 2>&1 || true)" "installs released versions only"

# A changed file must not be installed: a curl that hands out a broken archive.
mkdir "$work/fake"
cat > "$work/fake/curl" <<FAKE
#!/usr/bin/env bash
$(command -v curl) "\$@"
for last; do :; done
if [[ "\$last" == *.tar.gz ]]; then while [[ "\$1" != -o ]]; do shift; done; echo changed >> "\$2"; fi
FAKE
chmod +x "$work/fake/curl"
export ASDF_INSTALL_TYPE=version ASDF_INSTALL_VERSION=1.0.0 ASDF_DOWNLOAD_PATH="$work/changed"
check "a changed archive is refused" "$(PATH="$work/fake:$PATH" bin/download 2>&1 || true)" "checksum"
[[ ! -e "$work/changed/automatio" ]] || { echo "FAIL the changed program was unpacked"; exit 1; }
echo "all good"
