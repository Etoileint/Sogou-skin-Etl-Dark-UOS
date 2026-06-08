# Sogou-skin-Etl-Dark-UOS

搜狗输入法 UOS 版暗色皮肤 — 个人定制 Etl-Dark 系列

Sogou Input Method dark skin for UOS — Personal Etl-Dark custom theme

---

## 中文

### 设计标记

| Token | 色值 | 用途 |
|-------|------|------|
| `bg-primary` | `#ff2d2d2d` | 窗口/容器背景 |
| `border-secondary` | `#ff555555` | 边框、分隔线 |
| `text-secondary` | `#ffbbbbbb` | 暗底上的次要文字 |
| `text-accent` | `#ff7cb4ff` | 候选窗拼音/编码文本 |
| `accent-cyan` | `#ff00ffff` | 候选词悬停/按下/选中三态 |
| `bg-pressed` | `#ff000000` | 候选词按下背景 |

### 快速开始

```bash
# 1. 放置上游官方皮肤
cp -r /path/to/SogouClassic ./

# 2. 生成暗色主题
./make-dark.sh

# 3. 安装
cp -r SogouEtl-dark/ ~/.config/sogoupinyin/skin/
```

### 更新流程

当搜狗输入法发布新版本时：

1. 将新版官方皮肤目录复制为 `SogouClassic/`
2. 运行 `./make-dark.sh`
3. 确认 21 条规则全部通过（无 SKIP 或 FAIL）
4. 提交并推送：`git add SogouEtl-dark/ CHANGELOG.md && git commit && git push`
5. 创建 GitHub Release 打包归档

### 故障排查

- **SKIP** — 旧颜色值未找到。上游 XML 属性名可能已变化。对照规则表手动修改。
- **FAIL** — 替换后新值未出现。可能是引号/大小写不匹配，检查规则定义。
- **WARN** — 非目标 XML 文件出现暗色值。审查是否应加入 `TARGET_FILES`。
- **Logo 尺寸不匹配** — 检查 `SogouClassic/window_pc_composition.xml` 中的 Logo size 属性，更新规则 #6，并按新尺寸重新制作 `assets/Logo.png`。

### 规则说明

规则定义在 `make-dark.sh` 的 `rules` 数组中。每条规则格式：

```
"文件|类型|旧值|新值|extra|标签"
```

| 字段 | 说明 |
|------|------|
| `文件` | 目标 XML 文件名（相对于 `SogouEtl-dark/`） |
| `类型` | `R` = 替换，`RL` = 行寻址替换，`RA` = 替换+追加属性 |
| `旧值` | 要查找的精确字符串（属性名+值） |
| `新值` | 替换后的字符串 |
| `extra` | `RL` 类型的 sed 行寻址模式；其他类型留空 |
| `标签` | 人类可读的描述 |

新增颜色覆盖只需在 `rules` 数组中加一行，前置/后置检查、审计流水线自动处理。

### 安装

将生成的皮肤复制到搜狗皮肤目录：

```bash
cp -r SogouEtl-dark/ ~/.config/sogoupinyin/skin/
```

然后在搜狗输入法设置中选择 "SogouEtl-dark"。

---

## English

### Design Tokens

| Token | Value | Role |
|-------|-------|------|
| `bg-primary` | `#ff2d2d2d` | Window/container backgrounds |
| `border-secondary` | `#ff555555` | Borders, separators |
| `text-secondary` | `#ffbbbbbb` | Dim text on dark backgrounds |
| `text-accent` | `#ff7cb4ff` | Composition pinyin text |
| `accent-cyan` | `#ff00ffff` | Candidate hover/push/select |
| `bg-pressed` | `#ff000000` | Pressed candidate background |

### Quick Start

```bash
# 1. Place upstream Sogou skin
cp -r /path/to/SogouClassic ./

# 2. Generate dark theme
./make-dark.sh

# 3. Install
cp -r SogouEtl-dark/ ~/.config/sogoupinyin/skin/
```

### Update Workflow

When Sogou publishes a new input method version:

1. Copy the new official skin directory to `SogouClassic/`
2. Run `./make-dark.sh`
3. Verify all 21 rules pass (no SKIP or FAIL)
4. Commit and push: `git add SogouEtl-dark/ CHANGELOG.md && git commit && git push`
5. Create a GitHub Release with both tarballs for archival

### Troubleshooting

- **SKIP** — Old color value not found. The upstream XML attribute name may have changed. Compare against the rule table and update.
- **FAIL** — New value not found after replacement. Possible quote/case mismatch. Check the rule definition.
- **WARN** — A non-target XML file contains dark colors. Review whether it should be added to `TARGET_FILES`.
- **Logo size mismatch** — Check `SogouClassic/window_pc_composition.xml` for the Logo size attribute. Update rule #6 and regenerate `assets/Logo.png` at the correct dimensions.

### Rule Anatomy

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
| `extra` | For `RL`: sed address pattern; for others: empty |
| `label` | Human-readable description |

To add a new color override, add one line to the `rules` array. The pre-check/post-check/audit pipeline handles the rest automatically.

### Installation

Copy the generated skin to Sogou's skin directory:

```bash
cp -r SogouEtl-dark/ ~/.config/sogoupinyin/skin/
```

Then select "SogouEtl-dark" in Sogou Input Method settings.

---

## License

MIT — 个人定制使用。
