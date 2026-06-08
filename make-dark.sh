#!/bin/bash
set -euo pipefail

readonly BASE="SogouClassic"
readonly OUT="SogouEtl-dark"
readonly ASSETS="assets"
readonly MANIFEST="$OUT/.upstream-manifest"

# ---- Phase 0: Preflight ----
[ -d "$BASE" ]  || { echo "ERROR: $BASE not found. Copy upstream skin here first." >&2; exit 1; }
[ -f "$ASSETS/Logo.png" ] || { echo "ERROR: $ASSETS/Logo.png not found." >&2; exit 1; }

# ---- Phase 1: Generate clean output ----
echo "==> Regenerating $OUT from $BASE ..."
rm -rf "$OUT"
cp -r "$BASE" "$OUT"

# ---- Phase 2: Transformation rules ----
# Format: "file|type|old|new|sed_extra|label"
# type: R=replace, RL=line-addressed-replace, RA=replace+append
rules=(
  # global.xml
  "global.xml|R|hottextcolor=\"#ffff3232\"|hottextcolor=\"#ff00ffff\"||pc_cand hover→cyan"
  "global.xml|R|pushedtextcolor=\"#ffff3232\"|pushedtextcolor=\"#ff00ffff\"||pc_cand push→cyan"
  "global.xml|RA|selectedtextcolor=\"#ffff3232\"|selectedtextcolor=\"#ff00ffff\" pushedbkcolor=\"#ff000000\"||pc_cand select→cyan"
  # window_pc_composition.xml
  "window_pc_composition.xml|R|bkcolor=\"#ffffffff\"|bkcolor=\"#ff2d2d2d\"||bg primary"
  "window_pc_composition.xml|R|bordercolor=\"#ffe5e6d7\"|bordercolor=\"#ff555555\"||border secondary"
  "window_pc_composition.xml|R|size='34,33'|size='42,42'||logo size"
  "window_pc_composition.xml|R|textcolor=\"#ff0083e4\"|textcolor=\"#ff7cb4ff\"||composition text"
  "window_pc_composition.xml|RL|textcolor=\"#ff36373b\"|textcolor=\"#ffbbbbbb\"|/composition_hint/|hint text"
  "window_pc_composition.xml|R|bkcolor=\"#FFebebeb\"|bkcolor=\"#ff555555\"||separator"
  # window_status.xml
  "window_status.xml|R|bkcolor=\"#ffffffff\"|bkcolor=\"#ff2d2d2d\"||bg primary"
  "window_status.xml|R|bordercolor=\"#ffe5e6d7\"|bordercolor=\"#ff555555\"||border secondary"
  # window_modeswitch.xml
  "window_modeswitch.xml|R|bkcolor=\"#ffe6e9f0\"|bkcolor=\"#ff2d2d2d\"||bg primary"
  "window_modeswitch.xml|R|bordercolor=\"#ffe5e6d7\"|bordercolor=\"#ff555555\"||border secondary"
  "window_modeswitch.xml|R|textcolor=\"#FF696D76\"|textcolor=\"#FFbbbbbb\"||label text"
  # window_virtualkeyboard.xml
  "window_virtualkeyboard.xml|R|bkcolor=\"#ffe6e9f0\"|bkcolor=\"#ff2d2d2d\"||bg primary"
  # window_language.xml
  "window_language.xml|R|bkcolor=\"#ffe6e9f0\"|bkcolor=\"#ff2d2d2d\"||bg primary"
  "window_language.xml|R|bordercolor=\"#ffe5e6d7\"|bordercolor=\"#ff555555\"||border secondary"
  "window_language.xml|R|itemlinecolor=\"#ffe5e6d7\"|itemlinecolor=\"#ff555555\"||line secondary"
  "window_language.xml|R|itemtextcolor=\"#ff696d76\"|itemtextcolor=\"#ffbbbbbb\"||text secondary"
  # window_number.xml
  "window_number.xml|R|bkcolor=\"#ffE6E9F0\"|bkcolor=\"#ff2d2d2d\"||bg primary"
  # container_toolbars.xml
  "container_toolbars.xml|R|bkcolor=\"#ffffffff\"|bkcolor=\"#ff2d2d2d\"||bg primary"
)

passed=0
failed=0

apply_rule() {
  local file="$1" type="$2" old="$3" new="$4" extra="$5" label="$6"
  local target="$OUT/$file"
  local label_str
  label_str=$(printf '%-50s' "[$label]")

  # Pre-check: does old value exist?
  if ! grep -qF "$old" "$target"; then
    echo "  SKIP  $label_str (old value not found — upstream may have changed)"
    failed=$((failed + 1))
    return
  fi

  # Apply
  case "$type" in
    R)
      sed -i "s|$old|$new|g" "$target" ;;
    RL)
      sed -i "${extra}s|$old|$new|" "$target" ;;
    RA)
      sed -i "s|$old|$new|" "$target" ;;
    *) echo "  ERROR unknown type=$type" >&2; exit 1 ;;
  esac

  # Post-check: does new value exist?
  if grep -qF "$new" "$target"; then
    echo "  OK    $label_str"
    passed=$((passed + 1))
  else
    echo "  FAIL  $label_str (new value not found after apply)"
    failed=$((failed + 1))
  fi
}

echo "==> Applying 21 transformation rules ..."
for rule in "${rules[@]}"; do
  IFS='|' read -r file type old new extra label <<< "$rule"
  apply_rule "$file" "$type" "$old" "$new" "$extra" "$label"
done

# ---- Phase 3: Custom assets ----
cp "$ASSETS/Logo.png" "$OUT/img/composition/Logo.png"
echo "==> Copied custom Logo.png"

# ---- Phase 4: Scope audit ----
echo "==> Auditing: dark colors must only appear in known target files ..."
readonly TARGET_FILES=(
  global.xml window_pc_composition.xml window_status.xml
  window_modeswitch.xml window_virtualkeyboard.xml window_language.xml
  window_number.xml container_toolbars.xml
)
audit_fail=0
for f in "$OUT"/*.xml; do
  basename=$(basename "$f")
  is_target="no"
  for t in "${TARGET_FILES[@]}"; do
    [[ "$basename" == "$t" ]] && is_target="yes" && break
  done
  if [[ "$is_target" == "no" ]] && grep -qE '#ff2d2d2d|#ff555555|#ffbbbbbb|#ff7cb4ff|#ff00ffff' "$f" 2>/dev/null; then
    echo "  WARN  $basename contains dark colors (not in target list)"
    audit_fail=$((audit_fail + 1))
  fi
done
[[ "$audit_fail" -eq 0 ]] && echo "  OK    no unexpected dark colors in non-target files"

# ---- Phase 5: Upstream manifest ----
echo "==> Generating upstream manifest ..."
find "$BASE" -name '*.xml' -type f -exec md5sum {} \; | sort > "$MANIFEST"
echo "  Wrote $MANIFEST ($(wc -l < "$MANIFEST") files)"

# ---- Phase 6: Report ----
echo ""
echo "=============================================="
echo "  Result: $passed passed, $failed skipped/failed"
echo "  Output: $OUT/"
echo "  Manifest: $MANIFEST"
echo "=============================================="
[[ "$failed" -eq 0 ]] && echo "SUCCESS" || { echo "PARTIAL — review SKIP/FAIL lines above" >&2; exit 1; }
