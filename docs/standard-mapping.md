# GB/T 9704-2012 条款 → 命令/API → 测试用例对照表

> 用途：每个标准要素都能追到“哪条、哪个命令、哪个测试”，避免“改了一个地方、不知道影响了哪条”。
> 配套：[维护方案](roadmap-2027.md)、[应用指南笔记](reference-gbt9704-guide.md)。
> 状态：✅ 已实现；◐ 部分实现/待校准；○ 计划中。

## 0. 0.1.15 P0 修复（2026-12-01）

| 编号 | 问题 | 条款/来源 | 修法 | 测试 | 状态 |
|---|---|---|---|---|---|
| P0-1 | `\contentsname` = `Contents` | ctex `scheme=plain` | ctex 加载后 `\ctexset{contentsname=目录, figurename=图, tablename=表, ...}` | `tests/p0/names.tex` | ✅ |
| P0-2 | Sarasa Mono SC 硬依赖 | 字体可移植性 | `\gbt@fallback@cjkmono`（Sarasa → LXGW WenKai Mono → Noto Sans Mono CJK → FangSong） | `tests/p0/run-tests.sh`（含缺 Sarasa 编译） | ✅ |
| P0-3 | `layout.def` 的 `\makeatother` 泄漏 | 实现 bug | `\InputIfFileExists` 后 `\makeatletter` | `tests/p0/minimal.tex` | ✅ |
| P0-4 | `\definecolor` 的 model 不展开 | 实现 bug | `\edef` + `\noexpand\definecolor` | `tests/p0/minimal.tex` | ✅ |

运行：`./tests/p0/run-tests.sh`（缺字体环境见 `tests/p0/README.md`）。

## 1. 通用版面（第 5、6 章）

| 条款 | 要求摘要 | 现有命令/实现 | 计划 API | 测试/示例 | 状态 |
|---|---|---|---|---|---|
| 5.2.1 | 天头 37mm、订口 28mm、版心 156×225mm | memoir `\settypeblocksize` / `\setlrmargins` / `\setulmargins` | 保持；加位置断言 | `tests/0.1/layout.tex` | ✅ |
| 5.2.2 | 一般 3 号仿宋 | 全局 `\zihao{3}\fangsong` | 保持 | 视觉/字号断言 | ✅ |
| 5.2.3 | 一般每面 22 行、每行 28 字 | `\baselineskip=28pt`、版心 225mm | 用 `zref-savepos` 校准 | `tests/0.1/lines.tex` | ◐ |
| 5.2.4 | 文字黑色；红头、红线、印章红色 | `chinese-red` | 保持 | 颜色抽检 | ✅ |
| 6.2 | 双面印刷 | `twoside` 选项已加；默认仍 `oneside` | 0.2 评估默认双面 | `tests/0.1/twoside.tex` | ◐ 0.1.15 |

## 2. 版头（7.2）

| 条款 | 要求摘要 | 现有命令/实现 | 计划 API | 测试/示例 | 状态 |
|---|---|---|---|---|---|
| 7.2.1 | 份号 6 位 3 号阿拉伯数字，版心左上角第 1 行 | 无 | `\gbtheader{copy-number=...}` | `tests/0.2/header-full.tex` | ○ 0.2 |
| 7.2.2 | 密级/保密期限 3 号黑体，第 2 行 | 无 | `security=...` | 同上 | ○ 0.2 |
| 7.2.3 | 紧急程度 3 号黑体，第 3 行 | 无 | `urgency=...` | 同上 | ○ 0.2 |
| 7.2.4 | 红头 35mm，小标宋红色；联合主办在前；“文件”右侧上下居中 | `\gbtheader` 已支持 org/orgs + file-word（alpha） | 校准 35mm/名称宽度均衡 | `tests/0.2/header.tex` | ◐ 0.2 alpha |
| 7.2.5 | 发文字号 3 号仿宋，红头下空二行；上行文居左空一字 | `\gbtheader{number=...}` 已支持下行居中 | `direction=up` | `tests/0.2/upward.tex` | ◐ 0.2 alpha |
| 7.2.6 | 签发人 3 号仿宋 + 姓名 3 号楷体；多签发人每行两个、首字对齐 | `\gbtheader{signers=...}` 只做单行（alpha） | 两列/首字对齐 | `tests/0.2/upward.tex` | ◐ 0.2 alpha |
| 7.2.7 | 红色分隔线在发文字号下 4mm，宽同版心 | `redline` 选项，1.5pt | 0.4mm、4mm | `tests/0.2/rule.tex` | ◐ |

## 3. 主体（7.3）

| 条款 | 要求摘要 | 现有命令/实现 | 计划 API | 测试/示例 | 状态 |
|---|---|---|---|---|---|
| 7.3.1 | 标题 2 号小标宋，红线下空二行，梯形/菱形 | `\gongwentitle` 居中 | `\gbtitle`，支持 `\\` 人工断行 | `tests/0.2/title.tex` | ◐ |
| 7.3.2 | 主送 3 号仿宋顶格，回行仍顶格 | `\mainreceiver` | 保持 | `tests/0.2/receiver.tex` | ✅ |
| 7.3.3 | 正文 3 号仿宋、首行 2 字；层次 一、/（一）/1./（1） | `gongwenbody`、ctex 标题；默认 `secnumdepth=0` | `numbering=auto`（`secnumdepth=4`） | `tests/0.2/headings.tex` | ◐ |
| 7.3.4 | 附件说明正文下空一行、左空二字；多附件编号；回行对齐 | `\attachmentHZ`、`attachments`、`\attachmentitem` | `gbtattachments` | `tests/0.2/attachment-list.tex` | ◐ |
| 7.3.5.1 | 盖章：日期右空 4 字；署名以日期居中；印章压署名/日期；联合每排 ≤3 | `\signature`、`\signdate`（仅右对齐） | `\gbtsign{seal=true,seals=...}` | `tests/0.2/sign-2.tex`、`sign-5.tex` | ○ 0.2 |
| 7.3.5.2 | 不盖章：署名右空 2；日期首字右移 2；日期长时日期右空 2 | 新增 `\gbtsign` 不盖章模式 | 保持 | `tests/0.2/sign.tex` | ✅ 0.2 alpha |
| 7.3.5.3 | 签名章：正文下空 2 行右空 4；职务左空 2、相对签名章居中 | 无 | `\gbtsign{signature-seal=true}` | `tests/0.2/sign-stamp.tex` | ○ 0.2 |
| 7.3.5.4 | 成文日期用阿拉伯数字，年月日标全 | 用户文本 | `\gbtdate{2026}{12}{1}` 辅助 | 同上 | ○ 0.2 |
| 7.3.5.5 | 空间不足调行距/字距；“此页无正文”兜底 | 无 | warning + `\gbtnocontentpage` | `tests/0.2/overflow.tex` | ○ 0.2 |
| 7.3.6 | 附注日期下 1 行、左空 2、圆括号 | `\notes` 已加 `\hspace*{2\ccwd}` | 保持 | `tests/0.1/notes.tex` | ✅ |
| 7.3.7 | 附件另面；“附件N”3 号黑体左上角；标题第 3 行 | 只有附件说明 | `gbtattachment` 环境 | `tests/0.2/attachment-page.tex` | ○ 0.2 |
| — | 目录（非国标，长报告/汇编用） | 新增 `\gongwentoc` | 保持 | `tests/0.1/toc.tex` | ✅ 0.1.15 |

## 4. 版记（7.4）

| 条款 | 要求摘要 | 现有命令/实现 | 计划 API | 测试/示例 | 状态 |
|---|---|---|---|---|---|
| 7.4.1 | 首末粗线 0.35mm、中间细线 0.25mm；末条与版心下边缘重合 | `\gbtbackmatter` 已实现 | 0.3 精确贴底 | `tests/0.2/backmatter.tex` | ✅ 0.2 alpha |
| 7.4.2 | 抄送 4 号仿宋，左右空 1 字；主送在抄送上一行、不加线 | `\gbtbackmatter{main-to,copy-to}` 已实现 | 保持 | `tests/0.2/backmatter.tex` | ✅ 0.2 alpha |
| 7.4.3 | 印发机关左空 1、日期右空 1，4 号仿宋，只占一行 | `\gbtbackmatter{printer,print-date}` 已实现 | 保持 | `tests/0.2/backmatter.tex` | ✅ 0.2 alpha |
| 7.4 补充 | 版记在偶数页；版记页/空白页不编号 | `\gbtbackmatter` 奇数页仅 warning | 0.3 自动补页/抑制页码 | `tests/0.2/backmatter.tex` | ◐ 0.2 alpha |

## 5. 页码（7.5）

| 条款 | 要求摘要 | 现有命令/实现 | 计划 API | 测试/示例 | 状态 |
|---|---|---|---|---|---|
| 7.5 | 4 号半角宋体，版心下边缘下 7mm；单页码右空 1、双页码左空 1 | `gongwen` 页脚 + `twoside` 选项 | 0.2 评估默认双面 | `tests/0.1/twoside.tex` | ◐ |
| 7.5 | 版记页前空白页、版记页不编号；附件连续编码 | 无 | `\gbtblankpage`、`\gbtpagenumber{suppress}` | `tests/0.3/blank-pages.tex` | ○ 0.3 |

## 6. 横排表格（第 8 章）

| 条款 | 要求摘要 | 现有命令/实现 | 计划 API | 测试/示例 | 状态 |
|---|---|---|---|---|---|
| 8 | 页码同其他页；单页码表头在订口、双页码在切口 | 无 | `gbtlandscape`：旋转内容、页码留在竖版页脚 | `tests/0.3/landscape-table.tex` | ○ 0.3 |
| 8 补充 | 页码在横表左侧，单页码左下/双页码左上；A3 表格特殊 | 无 | 同上 + `a3=true` | `tests/0.3/landscape-a3.tex` | ○ 0.3 |

## 7. 特定格式（第 10 章）

| 条款 | 要求摘要 | 现有命令/实现 | 计划 API | 测试/示例 | 状态 |
|---|---|---|---|---|---|
| 10.1 | 信函：30mm、双红线 170mm、首页无页码、版记只有抄送 | 无 | `format=letter` | `tests/0.3/letter.tex` | ○ 0.3 |
| 10.2 | 命令（令）：20mm、令号、无标题/红线、签名章 | 无 | `format=order` | `tests/0.3/order.tex` | ○ 0.3 |
| 10.3 | 纪要：35mm、出席/请假/列席、不盖章 | 无 | `format=minutes` | `tests/0.3/minutes.tex` | ○ 0.3 |

## 8. 式样与视觉回归（第 11 章）

| 式样 | 用途 | 基准 | 测试 | 状态 |
|---|---|---|---|---|
| 图 2/3/4 | 单一机关、联合首页 | 应用指南图 11/12 | `tests/0.2/joint-header.tex` + 位置断言 | ○ 0.2 |
| 图 7/8 | 联合末页 2/5 机关 | 应用指南图 21/22（`pages/page-054.png`） | `tests/0.2/sign-2/5.tex` | ○ 0.2 |
| 图 9/10 | 附件说明、带附件末页 | 应用指南图 26/29 | `tests/0.2/attachment-page.tex` | ○ 0.2 |
| 图 11/12 | 信函、命令首页 | 应用指南图 33/35 | `tests/0.3/letter/order.tex` | ○ 0.3 |

## 9. 怎么用这张表

1. **新功能先加行**：在对应条款下补“计划 API + 测试”，再写代码；PR 描述里贴行号/条款。
2. **改代码必须改测试**：状态从 ○/◐ 变 ✅ 时，测试文件必须存在并进入 `run-tests.sh` 或 CI 矩阵。
3. **测试命名**：`tests/<版本>/<要素>.tex`，首行注释写“条款号 + 预期页数”。P0 用 `tests/p0/`。
4. **不轻易写“严格符合”**：没有测试/位置断言的条款，状态只能是 ◐，不能标 ✅。
5. **视觉基准**：应用指南的式样图只作内部对照，不复制进仓库；用 `zref-savepos` 做数值断言，PNG 做辅助。

## 10. 已知偏差/待校准（2026-12）

- `\notes` 未左空二字（P1，0.1.15 修）。
- 落款/日期只有右对齐，没有盖章/不盖章两种模式（0.2）。
- 红头/发文字号/红线/标题的垂直间距仍是经验值，需按 35mm、空二行、4mm、空二行重新量（0.2）。
- 版头红线 1.5pt≈0.53mm，高于应用指南推荐的 0.35–0.5mm（0.1.15/0.2）。
- `oneside` 硬编码，双面页码未生效（0.1.15）。
- 无版记贴底/偶数页、无附件页、无横排、无信函/命令/纪要（0.2/0.3）。
