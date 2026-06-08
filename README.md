# Sogou-skin-Etl-Dark-UOS

搜狗输入法 UOS 版暗色皮肤 — 个人定制版 (Etl-Dark)

## Design Tokens

| Token | Value | Role |
|-------|-------|------|
| `bg-primary` | `#ff2d2d2d` | Window/container backgrounds |
| `border-secondary` | `#ff555555` | Borders, separators |
| `text-secondary` | `#ffbbbbbb` | Dim text on dark backgrounds |
| `text-accent` | `#ff7cb4ff` | Composition pinyin text |
| `accent-cyan` | `#ff00ffff` | Candidate hover/push/select |
| `bg-pressed` | `#ff000000` | Pressed candidate background |

## Quick Start

```bash
# 1. Place upstream Sogou skin
cp -r /path/to/SogouClassic ./

# 2. Generate dark theme
./make-dark.sh

# 3. Install
cp -r SogouEtl-dark/ ~/.config/sogoupinyin/skin/
```

## Update Workflow

When Sogou publishes a new input method version:

1. Copy the new official skin directory to `SogouClassic/`
2. Run `./make-dark.sh`
3. Verify all 21 rules pass (no SKIP or FAIL)
4. Commit and push: `git add SogouEtl-dark/ CHANGELOG.md && git commit && git push`
5. Create a GitHub Release with both tarballs for archival

## Troubleshooting

- **SKIP** — The old color value was not found. The upstream XML attribute name may have changed. Compare the target file against the rule table in this README and update the rule.
- **FAIL** — The new value was not found after sed. Possible quote/case mismatch. Check the rule definition.
- **WARN** — A non-target XML file contains dark colors. Review whether this file should be added to `TARGET_FILES`.
- **Logo size mismatch** — Check `SogouClassic/window_pc_composition.xml` for the Logo size attribute. Update rule #6 if needed, and regenerate `assets/Logo.png` at the correct dimensions.

## Rule Anatomy

Rules are defined in the `rules` array in `make-dark.sh`. Each rule:

```
"file|type|old|new|extra|label"
```

| Field | Description |
|-------|-------------|
| `file` | Target XML file (relative to `SogouEtl-dark/`) |
| `type` | `R` = replace, `RL` = line-addressed replace, `RA` = replace + append |
| `old` | Exact string to find (attribute name + value) |
| `new` | Replacement string |
| `extra` | For `RL`: sed address pattern (e.g. `/composition_hint/`); for others: empty |
| `label` | Human-readable description |

To add a new color override, add one line to the `rules` array. The pre-check/post-check/audit pipeline handles the rest automatically.

## Installation

Copy the generated skin to Sogou's skin directory:

```bash
cp -r SogouEtl-dark/ ~/.config/sogoupinyin/skin/
```

Then select "SogouEtl-dark" in Sogou Input Method settings.

## License

Personal use. MIT.
