#!/usr/bin/env bash
# check.sh — "dev-review check": lint → typecheck → build → test → coverage, rồi cổng C1 và grep parity,
# in khối "### Check" của references/check.md §5. Lệnh lấy từ howls-lib resolve-cmds.mjs (check.md §1).
#   check.sh [dir] [--base <sha>] [--set <step>=<cmd>]... [--build-out <dir>] [--log <file>] [--plan]
#     --base       gốc task cho phạm vi C1 (thiếu → coverage: pending)
#     --set        thay lệnh một bước (caveat của project.md thắng lệnh hiển nhiên); chạy từ gốc repo
#     --build-out  thư mục bản build cho parity (mặc định dist|build|out trong thư mục chạy build)
#     --plan       chỉ in lệnh đã phân giải + hint, không chạy gì
#   check.sh --self-check
# Output lệnh → --log (mặc định tệp tạm). Thoát 0 mọi bước xanh · 1 có bước đỏ / pending / dưới cổng · 2 sai tham số.
set -euo pipefail

die() { echo "check: $*" >&2; exit 2; }
usage() { sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'; }
SKILLS_DIR=$(cd "$(dirname "$0")/../.." && pwd)            # thư mục skills chứa skill, như được gọi
SKILLS_REAL=$(cd -P "$(dirname "$0")/../.." && pwd -P)     # và theo symlink (realpath)
find_lib() { # HOWLS_LIB → <skills>/howls-lib/scripts → ~/.agents/skills → ~/.claude/skills
  local c
  for c in "${HOWLS_LIB:-}/scripts" "${HOWLS_LIB:-}" "$SKILLS_DIR/howls-lib/scripts" "$SKILLS_REAL/howls-lib/scripts" \
           "$HOME/.agents/skills/howls-lib/scripts" "$HOME/.claude/skills/howls-lib/scripts"; do
    [ -f "$c/resolve-cmds.mjs" ] && { (cd "$c" && pwd -P); return; }
  done
  die "howls-lib not found — set HOWLS_LIB or install howls-lib beside this skill"
}
BT=$(printf '\140')   # backtick, for the report
short() { local s=$1; [ ${#s} -le 70 ] && printf '%s' "$s" || printf '%s…' "${s:0:69}"; }

TMP=${TMPDIR:-/tmp}; TMP=${TMP%/}
DIR=. BASE="" BUILD_OUT="" LOG="" PLAN=0 SETS=""
parse() {
  while [ $# -gt 0 ]; do
    case "$1" in
      --base) BASE=${2:?--base needs a sha}; shift 2 ;;
      --set) case "${2:-}" in lint=*|typecheck=*|build=*|test=*|coverage=*) SETS="$SETS$2
" ;; *) die "--set <lint|typecheck|build|test|coverage>=<cmd>" ;; esac; shift 2 ;;
      --build-out) BUILD_OUT=${2:?}; shift 2 ;;
      --log) LOG=${2:?}; shift 2 ;;
      --plan) PLAN=1; shift ;;
      -*) die "unknown option $1" ;;
      *) DIR=$1; shift ;;
    esac
  done
  [ -d "$DIR" ] || die "not a directory: $DIR"
}

run_check() {
  local lib root plan step cmd cwd src rc out n static="" unit="" cov="" parity remaining="" red=0 pend=0 ran=0
  local build_cwd="" build_rc=1 cov_cmd="" cov_rc=1 test_out="" scope hints
  lib=$(find_lib) || exit 2; DIR=$(cd "$DIR" && pwd -P)
  root=$(git -C "$DIR" rev-parse --show-toplevel 2>/dev/null || echo "$DIR")
  scope=${DIR#"$root"}; scope=${scope#/}; [ -n "$scope" ] || scope=$(basename "$root")
  [ -n "$LOG" ] || LOG=$(mktemp "$TMP/check-XXXXXX")
  # step<TAB>cmd<TAB>cwd<TAB>source, rồi hint<TAB>text
  plan=$(node "$lib/resolve-cmds.mjs" "$DIR" --json | SETS="$SETS" ROOT="$root" node -e '
    const r = JSON.parse(require("fs").readFileSync(0, "utf8"));
    for (const l of process.env.SETS.split("\n").filter(Boolean)) { const i = l.indexOf("="), s = l.slice(0, i);
      r[s] = l.slice(i + 1); r.cwd[s] = process.env.ROOT; r.source[s] = "--set"; }
    for (const s of ["lint", "typecheck", "build", "test", "coverage"]) console.log([s, r[s], r.cwd[s] || "", r.source[s] || ""].join("\t"));
    for (const h of r.hints) console.log(["hint", h.file + ":" + h.line + " — " + h.text].join("\t"));')
  hints=$(printf '%s\n' "$plan" | awk -F'\t' '$1 == "hint" { print "hint: " $2 }')
  if [ "$PLAN" -eq 1 ]; then
    printf '%s\n' "$plan" | awk -F'\t' '$1 != "hint" { printf "%-10s %s   [%s]\n", $1, $2, ($4 == "" ? "-" : $4) }'
    [ -z "$hints" ] || printf '%s\n' "$hints"
    echo "check: plan only — nothing ran"; return 0
  fi
  while IFS='	' read -r step cmd cwd src; do
    [ "$step" != hint ] || continue
    case "$cmd" in
      pending) n="pending: no $step command"
               if [ "$step" = coverage ]; then cov="pending: no coverage command — measure out of tree (coverage.md §1b)"; pend=$((pend + 1))
               elif [ "$step" = test ]; then unit="pending: no test command"; pend=$((pend + 1))
               else static="$static  - $n
"; pend=$((pend + 1)); fi
               remaining="$remaining$step pending; "; continue ;;
      n/a*) static="$static  - $step: $cmd
"; continue ;;
    esac
    out=$(mktemp "$TMP/check-step-XXXXXX")
    printf '==== %s: %s (in %s)\n' "$step" "$cmd" "$cwd" >> "$LOG"
    set +e; (cd "$cwd" && bash -c "$cmd") > "$out" 2>&1; rc=$?; set -e
    cat "$out" >> "$LOG"; ran=$((ran + 1))
    [ "$rc" -eq 0 ] || { red=$((red + 1)); remaining="$remaining$step exit $rc; "; }
    case "$step" in
      lint|typecheck|build) static="$static  - ${BT}$(short "$cmd")${BT} → exit $rc
"; [ "$step" != build ] || { build_cwd=$cwd; build_rc=$rc; } ;;
      test) n=$(grep -oE '[0-9]+ (passed|passing)' "$out" | tail -n 1 | grep -oE '^[0-9]+' || true)
            test_out=$(grep -cE 'Traceback|^[[:space:]]+at .+:[0-9]+:[0-9]+\)?$|Warning:|WARN' "$out" || true)
            if [ "$rc" -eq 0 ]; then unit="${n:-?} passed · trail: reviewer"; else unit="exit $rc"; fi
            unit="$unit
  - ${BT}$(short "$cmd")${BT} → exit $rc"
            [ "${test_out:-0}" -eq 0 ] || unit="$unit
  - output not pristine: $test_out stack/warning lines (log)" ;;
      coverage) cov_cmd=$cmd; cov_rc=$rc; cov="$cwd" ;;
    esac
    rm -f "$out"
  done <<EOF
$plan
EOF
  if [ -n "$cov_cmd" ]; then
    if [ "$cov_rc" -ne 0 ]; then cov="✗ coverage command exit $cov_rc"
    elif [ -z "$BASE" ]; then cov="pending: no --base for the changed-file scope"; pend=$((pend + 1)); remaining="$remaining""C1 no --base; "
    else
      set +e; n=$(node "$lib/c1-gate.mjs" --base "$BASE" --dir "$cov" --cmd "$(short "$cov_cmd")"); rc=$?; set -e
      cov=$(printf '%s\n' "$n" | sed -e '1s/^COVERAGE: //' -e '2,$s/^/  -/')
      [ "$rc" -eq 0 ] || { red=$((red + 1)); remaining="$remaining""C1 gate; "; }
    fi
  fi
  if [ -n "$BUILD_OUT" ] || [ "$build_rc" -eq 0 ]; then
    [ -n "$BUILD_OUT" ] || for n in dist build out; do [ -d "$build_cwd/$n" ] && { BUILD_OUT="$build_cwd/$n"; break; }; done
  fi
  if [ -n "$BUILD_OUT" ] && [ -d "$BUILD_OUT" ]; then
    n=$(cd "$BUILD_OUT" && grep -rInE 'localhost|127\.0\.0\.1|0\.0\.0\.0|@vite/client|webpack-dev-server|ws://|__vite_ping|debugger;' . | sed "s|^\./|$(basename "$BUILD_OUT")/|" || true)
    if [ -z "$n" ]; then parity="grep dev hosts in $(basename "$BUILD_OUT") → 0 match"
    else
      parity="✗ $(printf '%s\n' "$n" | grep -c .) dev-host matches in $(basename "$BUILD_OUT") (block)
$(printf '%s\n' "$n" | head -n 5 | cut -c1-90 | sed 's/^/  - /')"
      red=$((red + 1)); remaining="$remaining""parity; "
    fi
    n=$(find "$BUILD_OUT" -name '*.map' | grep -c . || true)
    [ "$n" -eq 0 ] || parity="$parity
  - $n source maps shipped — check none is sensitive"
  else parity="n/a (no build output)"; fi
  echo "### Check — $scope"; echo
  echo "- static: lint · typecheck · build"; printf '%s' "$static"
  echo "- unit: $unit"
  echo "- coverage: $cov"
  echo "- parity: $parity"
  echo "- evidence: <reviewer — check.md §4>"
  echo "- remaining: $([ -n "$remaining" ] && printf '%s' "${remaining%; }" || echo none)"
  [ -z "$hints" ] || { echo; printf '%s\n' "$hints"; }
  echo; echo "check: $ran ran · $red red · $pend pending · log $LOG"
  [ "$red" -eq 0 ] && [ "$pend" -eq 0 ]
}

self_check() {
  SC_DIR=$(mktemp -d); trap 'rm -rf "$SC_DIR"' EXIT; cd "$SC_DIR"
  eq() { case "$1" in *"$2"*) ;; *) printf 'check self-check FAIL (%s): missing [%s] in:\n%s\n' "$3" "$2" "$1" >&2; exit 1 ;; esac; }
  git init -q; git config user.email x@x; git config user.name x
  mkdir -p src .howl; echo 'module.exports = 1' > src/a.js
  cat > package.json <<'JSON'
{ "scripts": { "lint": "node -e 0", "build": "mkdir -p dist && echo 'fetch(\"http://localhost:3000\")' > dist/app.js",
  "test": "echo 'Tests: 3 passed, 3 total'" } }
JSON
  printf 'mkdir -p coverage\nprintf "SF:src/a.js\\nBRDA:1,0,0,1\\nBRDA:1,0,1,2\\nend_of_record\\n" > coverage/lcov.info\n' > cov.sh
  printf 'commands:\n  coverage: sh cov.sh\n' > .howl/config.yaml
  printf 'dist/\ncoverage/\n' > .gitignore
  git add .; git commit -qm base; local base out; base=$(git rev-parse HEAD)
  echo 'module.exports = 2' > src/a.js
  out=$(DIR=. PLAN=1 run_check); eq "$out" "check: plan only — nothing ran" plan
  PLAN=0; out=$(BASE=$base run_check || true)
  eq "$out" "pending: no typecheck command" no-cmd
  eq "$out" "- unit: 3 passed · trail: reviewer" unit
  eq "$out" "coverage: sh cov.sh · branches 2/2 = 100% on 1 changed files ✓" c1
  eq "$out" "✗ 1 dev-host matches in dist (block)" parity
  eq "$out" "remaining: typecheck pending; parity" remaining
  eq "$out" "  - dist/app.js:1:fetch" parity-line
  eq "$out" "check: 4 ran · 1 red · 1 pending" summary
  SETS='lint=exit 3
typecheck=true
'; out=$(BASE=$base BUILD_OUT=src run_check || true)
  eq "$out" "${BT}exit 3${BT} → exit 3" set-lint
  eq "$out" "grep dev hosts in src → 0 match" build-out
  eq "$out" "check: 5 ran · 1 red · 0 pending" summary2
  echo "check self-check: ok (plan, resolve + --set, exit codes, unit count, C1 via c1-gate, parity, remaining)"
}

case "${1:-}" in
  --self-check) self_check ;;
  -h|--help) usage ;;
  *) parse "$@"; run_check ;;
esac
