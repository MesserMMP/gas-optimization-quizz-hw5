#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if ! command -v forge >/dev/null 2>&1; then
  echo "forge is not installed or not in PATH"
  exit 1
fi

TASKS=(
  "1|ArithmeticOperatorsTest|ArithmeticOperatorsOptimizedTest"
  "2|ArrayLengthsTest|ArrayLengthOptimizedTest"
  "3|CalldataMemoryTest|CalldataMemoryOptimizedTest"
  "4|LoopsTest|LoopsOptimizedTest"
  "5|PackVariablesTest|PackVariablesOptimizedTest"
  "6|ErrorsTest|ErrorsOptimizedTest"
  "7|SwapTest|SwapOptimizedTest"
  "8|ArrayTypeTest|ArrayTypeOptimizedTest"
  "9|NestedIfTest|NestedIfOptimizedTest"
  "10|MultiSigWalletTest|MultiSigWalletOptimizedTest"
)

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

overall_status=0

echo "== Build check =="
if forge build >/dev/null 2>&1; then
  echo "BUILD: PASS"
else
  echo "BUILD: FAIL"
  exit 1
fi

action_run() {
  local contract="$1"
  local out_file="$2"

  if forge test --match-contract "$contract" >"$out_file" 2>&1; then
    return 0
  fi
  return 1
}

extract_gas() {
  local in_file="$1"
  sed -nE 's/^\[PASS\] ([^ ]+) \(gas: ([0-9]+)\)$/\1 \2/p' "$in_file"
}

compare_gas() {
  local base_file="$1"
  local opt_file="$2"

  awk '
    NR==FNR { opt[$1]=$2; next }
    {
      test=$1
      base=$2
      if (test in opt) {
        og=opt[test]
        d=base-og
        sign=(d>=0?"-":"+")
        abs=(d>=0?d:-d)
        status=(d>=0?"better_or_equal":"worse")
        printf("  %s: base=%s opt=%s delta=%s%s (%s)\n", test, base, og, sign, abs, status)
      } else {
        printf("  %s: base=%s opt=NA delta=NA (missing_in_opt)\n", test, base)
      }
    }
  ' "$opt_file" "$base_file"
}

for item in "${TASKS[@]}"; do
  IFS='|' read -r id base_contract opt_contract <<<"$item"

  base_raw="$TMP_DIR/base_${id}.log"
  opt_raw="$TMP_DIR/opt_${id}.log"
  base_gas="$TMP_DIR/base_${id}.gas"
  opt_gas="$TMP_DIR/opt_${id}.gas"

  echo
  echo "== Task $id =="
  echo "Baseline:  $base_contract"
  if action_run "$base_contract" "$base_raw"; then
    echo "  tests: PASS"
  else
    echo "  tests: FAIL"
    overall_status=1
    tail -n 40 "$base_raw"
  fi

  echo "Optimized: $opt_contract"
  if action_run "$opt_contract" "$opt_raw"; then
    echo "  tests: PASS"
  else
    echo "  tests: FAIL"
    overall_status=1
    tail -n 40 "$opt_raw"
  fi

  extract_gas "$base_raw" >"$base_gas" || true
  extract_gas "$opt_raw" >"$opt_gas" || true

  if [[ -s "$base_gas" && -s "$opt_gas" ]]; then
    echo "  gas comparison (per test):"
    compare_gas "$base_gas" "$opt_gas"
  else
    echo "  gas comparison: skipped (missing PASS gas lines)"
  fi

done

echo
if [[ "$overall_status" -eq 0 ]]; then
  echo "RESULT: ALL CHECKS PASSED"
else
  echo "RESULT: SOME CHECKS FAILED"
fi

exit "$overall_status"
