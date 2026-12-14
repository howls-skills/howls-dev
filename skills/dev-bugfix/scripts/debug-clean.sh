#!/usr/bin/env bash
# debug-clean.sh — log tạm "[DEBUG-xxxx]" còn sót trong file đã đổi (references/diagnose.md §2), trước khi ghi fix batch.
#   debug-clean.sh [--base <sha>] [path ...]   không path: file đổi so với <sha> (mặc định HEAD) + file mới chưa track
#   debug-clean.sh --self-check
# Chỉ đọc; xoá log là việc của người sửa. Thoát 0 sạch · 1 còn dấu · 2 sai tham số.
set -euo pipefail

die() { echo "debug-clean: $*" >&2; exit 2; }

run() {
  local base=HEAD files n k
  if [ "${1:-}" = --base ]; then base=${2:?--base needs a sha}; shift 2; fi
  if [ $# -gt 0 ]; then
    files=$(for p in "$@"; do if [ -d "$p" ]; then find "$p" -type f -not -path '*/.git/*' -not -path '*/node_modules/*'; else printf '%s\n' "$p"; fi; done)
  else
    git rev-parse --git-dir >/dev/null 2>&1 || die "not a git repository and no paths given"
    git rev-parse --verify -q "$base^{commit}" >/dev/null || die "unknown base: $base"
    cd "$(git rev-parse --show-toplevel)"
    files=$( { git diff --name-only --diff-filter=d "$base"; git ls-files --others --exclude-standard; } | sort -u)
  fi
  k=$(printf '%s\n' "$files" | grep -c . || true)
  [ "$k" -gt 0 ] || { echo "debug-clean: no files to scan"; return 0; }
  local out; out=$(printf '%s\n' "$files" | tr '\n' '\0' | xargs -0 bash -c 'grep -nH -F "[DEBUG-" -- "$@" 2>/dev/null || true' _)
  n=$(printf '%s\n' "$out" | grep -c . || true)
  if [ "$n" -gt 0 ]; then printf '%s\n' "$out"; echo "debug-clean: $n [DEBUG- markers in $k files scanned"; return 1; fi
  echo "debug-clean: none in $k files"
}

self_check() {
  SC_DIR=$(mktemp -d); trap 'rm -rf "$SC_DIR"' EXIT; cd "$SC_DIR"
  eq() { [ "$1" = "$2" ] || { printf 'debug-clean self-check FAIL (%s):\n got [%s]\nwant [%s]\n' "$3" "$1" "$2" >&2; exit 1; }; }
  git init -q; git config user.email x@x; git config user.name x
  echo 'console.log("[DEBUG-old] kept in history")' > old.js; echo ok > a.js; git add .; git commit -qm base
  eq "$(run)" "debug-clean: no files to scan" empty
  echo 'console.log("[DEBUG-a1b2] x", v)' >> a.js; echo 'print("[DEBUG-zz]")' > "new file.py"
  eq "$(run || true)" "$(printf 'a.js:2:console.log("[DEBUG-a1b2] x", v)\nnew file.py:1:print("[DEBUG-zz]")\ndebug-clean: 2 [DEBUG- markers in 2 files scanned')" changed
  eq "$( { run old.js || true; } | tail -n 1)" "debug-clean: 1 [DEBUG- markers in 1 files scanned" explicit
  git checkout -q a.js; rm "new file.py"
  eq "$(run)" "debug-clean: no files to scan" clean
  echo "debug-clean self-check: ok (changed + untracked, spaces in names, explicit paths, clean)"
}

case "${1:-}" in
  --self-check) self_check ;;
  -h|--help) sed -n '2,5p' "$0" | sed 's/^# \{0,1\}//' ;;
  --base|'') run "$@" ;;
  -*) die "unknown option $1" ;;
  *) run "$@" ;;
esac
