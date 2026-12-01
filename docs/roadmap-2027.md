# gbt9704 维护方案（2026-12 起）

> 内部讨论稿。对应 issue：用户反馈“目录英文 + emoji 疑问 + 联合发文/横排附件等特殊格式是否维护”。
> 目标：先给用户一个可信的答复，同时把 0.1.15 / 0.2.0 / 0.3.0 的范围、验收标准和风险定下来。

## 0. 结论摘要

1. **目录英文不是字体问题**。`ctex` 以 `scheme=plain` 加载，`\contentsname` 就是 `Contents`；Sarasa Mono SC 只影响等宽字体。修法是显式 `\ctexset{contentsname=目录, figurename=图, tablename=表}`，不要改成 `scheme=chinese`（会动行距/自动缩进）。
2. **emoji 的定位要收窄**。它最初是给 Quarto/Pandoc 的 Markdown 管道兜底，不是鼓励公文用 emoji；但默认开启确实不合理，建议 0.2.0 改为默认 `noemoji`，需要时显式打开。
3. **特殊格式要维护，但按“正确性优先”排序**：先把 0.1.14 主线的回归和标准计量修掉，再做联合行文/印章/版记，最后做信函/命令/纪要/横排。不要一上来铺 10 个格式，否则测试跟不上。
4. **当前版本号已经乱了**：CTAN 0.1.4、仓库 HEAD 0.1.14、说明文档 0.1.11、README 0.1.4。0.1.15 必须收口，否则用户报 bug 时无法定位版本。

## 1. 复现与诊断

### 1.1 目录英文

在仓库内用最小文档复现（LuaLaTeX，`noemoji` 以避开 bxcoloremoji 干扰）：

```tex
\documentclass[redline,noemoji]{gbt9704}
\begin{document}
\typeout{==CONTENTSNAME==\contentsname}
\typeout{==FIGURENAME==\figurename}
\typeout{==TABLENAME==\tablename}
\tableofcontents
\section{测试小节}
正文。
\end{document}
```

输出：

```text
==CONTENTSNAME==Contents
==FIGURENAME==Figure
==TABLENAME==Table
```

根因在 `gbt9704.cls` 第 43 行：

```tex
\RequirePackage[UTF8, scheme=plain, heading=true, fontset=none]{ctex}
```

`scheme=plain` 只提供英文名称；`scheme=chinese` 会加载 `ctex-name-utf8.cfg`，并把 `today=small`、`autoindent=true`、`line_spread=1.3` 一并设上。公文正文的 28pt 行距是硬约束，不应该为了几个名称去动全局行距，所以采用“显式设名称”而不是换 scheme。

验证过的修法（加在 ctex 加载之后）：

```tex
\ctexset{
  contentsname   = 目录,
  listfigurename = 插图,
  listtablename  = 表格,
  figurename     = 图,
  tablename      = 表,
  abstractname   = 摘要,
  indexname      = 索引,
  appendixname   = 附录,
}
```

注意：`refname` 不是 ctex 2.6.x 的合法 key（会报 `The key 'ctex/refname' is unknown`）。article/memoir 下如果需要，用 `\bibname` 或 `\providecommand{\refname}{参考文献}`，不要写进 `\ctexset`。

### 1.2 Sarasa Mono SC

`Sarasa Mono SC` 只被 `\setCJKmonofont` 使用，影响 `\texttt`、`alltt`、代码环境里的中文；和 `\contentsname` 无关。用户注释掉那两行后，只要正文没有中文等宽内容，就不会出错；但这属于“把硬依赖删掉”而不是“正确回退”。

建议回退链：

```tex
\IfFontExistsTF{Sarasa Mono SC}{
  \setCJKmonofont{Sarasa Mono SC}
}{
  \IfFontExistsTF{LXGW WenKai Mono}{
    \setCJKmonofont{LXGW WenKai Mono}
  }{
    \setCJKmonofont{FangSong}
    \ClassWarningNoLine{gbt9704}{%
      Sarasa Mono SC / LXGW WenKai Mono not found; CJK monospace falls back to FangSong}
  }
}
\IfFontExistsTF{DejaVu Sans Mono}{
  \setmonofont{DejaVu Sans Mono}
}{
  \setmonofont{Latin Modern Mono}
}
```

原则：**TeX Live 不保证的字体，不允许成为硬依赖**；缺失时 warning + 可编译，而不是 error。

### 1.3 0.1.14 主线的回归（内部，不在公开回复里展开）

在仓库 HEAD（v0.1.14）编译最小文档时，出现一串本不该出现的错误：

```text
! Package xcolor Error: Undefined color model `@layout@color@chineseRed@model'.
! LaTeX Error: Command \st undefined.
! LaTeX Error: Command \ul undefined.
```

原因：`gbt9704-layout.def` 以 `\makeatletter` 开头、`\makeatother` 结尾；它被 `\InputIfFileExists` 读入后，`@` 的 catcode 被改成 12 并泄漏到 class 的后续代码，导致 `\@ifundefined`、`\@ifpackageloaded` 等全部解析错位。修法是在 `\InputIfFileExists` 之后重新 `\makeatletter`（class 上下文本来就需要 `@` 为字母）：

```tex
\InputIfFileExists{gbt9704-layout.def}{}{%
  \ClassWarning{gbt9704}{gbt9704-layout.def not found, using built-in defaults}
}
\makeatletter  % .def 末尾的 \makeatother 会泄漏
```

另外 `\definecolor{chinese-red}{\gbt@layout@color@chineseRed@model}{...}` 的 model 参数不会被 xcolor 展开，需先 `\edef`：

```tex
\edef\gbt@tmp{\noexpand\definecolor{chinese-red}%
  {\gbt@layout@color@chineseRed@model}{\gbt@layout@color@chineseRed@value}}%
\gbt@tmp
```

这两处修掉后，最小文档可干净编译（exit 0）。这说明 0.1.14 需要一次“先修回归、再谈新功能”的发布。

### 1.4 与 GB/T 9704-2012 的逐条差距

按标准第 7、8、10 章对照当前 class：

| 条款 | 要素 | 现状 | 计划 |
|---|---|---|---|
| 7.2.1 | 份号 | 无 | 0.2 |
| 7.2.2 | 密级和保密期限 | 无 | 0.2 |
| 7.2.3 | 紧急程度 | 无 | 0.2 |
| 7.2.4 | 发文机关标志（联合、文件二字） | 单机关、无“文件” | 0.2 |
| 7.2.5 | 发文字号（上行文居左） | 只有居中 | 0.2 |
| 7.2.6 | 签发人（多签发人两列） | 单签发人、居中换行 | 0.2 |
| 7.3.1 | 标题回行（梯形/菱形） | 自然断行 | 0.2（人工断行为主） |
| 7.3.4 | 附件说明 | 有命令，缩进不统一 | 0.2 |
| 7.3.5 | 署名/日期/印章（联合、盖章/不盖章） | 只有右对齐署名+日期 | 0.2 |
| 7.3.6 | 附注左空二字 | `\noindent`，未空二字 | 0.1.15 |
| 7.3.7 | 附件另面、左上角“附件”、标题第三行 | 只有附件说明，无附件页 | 0.2 |
| 7.4 | 版记贴底、粗细线、抄送/印发 | 线性排列，未贴底 | 0.2 |
| 7.5 | 页码（单右双左、7mm、空白页抑制） | `oneside` 硬编码，偶数页未生效 | 0.1.15/0.3 |
| 8 | 横排表格（页码、表头方向） | 无 | 0.3 |
| 10.1 | 信函格式 | 无 | 0.3 |
| 10.2 | 命令（令）格式 | 无 | 0.3 |
| 10.3 | 纪要格式 | 无 | 0.3 |

### 1.5 计量校准

现有 `gbt9704-layout.json` 的参数是经验值，不是按标准条款逐项算出来的。典型目标值：

- 发文机关标志上边缘至版心上边缘 **35mm**（7.2.4）；
- 发文字号在标志下 **空二行**（7.2.5）；
- 红色分隔线在发文字号之下 **4mm**（7.2.7）；
- 标题在红线下 **空二行**（7.3.1）；
- 主送在标题下 **空一行**（7.3.2）；
- 成文日期（盖章）**右空四字**（7.3.5.1）；不盖章署名 **右空二字**、日期首字比署名首字 **右移二字**（7.3.5.2）；
- 页码一字线上距版心下边缘 **7mm**（7.5）；
- 版头红色分隔线推荐高度 **0.35–0.5mm**（应用指南 FAQ 十七；当前 1.5pt≈0.53mm，略高）。

0.2.0 要用 `zref-savepos`（或 `\pdfsavepos`）把这些位置量出来，测试断言 ±0.5mm。不要再用“看着差不多”调 JSON。

> 2026-12 补充：徐成华等《GB/T 9704-2012〈党政机关公文格式〉国家标准应用指南》已读完，条文释义和式样图对联合印章、版记偶数页、横排页码、信函/命令/纪要很有用。详细笔记见 `docs/reference-gbt9704-guide.md`；下面各节已按其中可执行规则修订。

## 2. 0.1.15：回归修复 + 低风险改进

目标：**不引入新 API、不改变默认排版**，只修明确错误和可编译性；为 0.2 的 API 改造铺路。

> 2026-12-01：四个 P0 已落地（目录/图表名、Sarasa 回退、`layout.def` catcode、`\definecolor` model），类版本升到 0.1.15；回归用例见 `tests/p0/run-tests.sh`，条款对照见 `docs/standard-mapping.md`。P1 中 `twoside`、`\notes`、`\gongwentoc` 已完成；落款右空并入 0.2 的 `\gbtsign`，避免在 0.1.x 做半套 API。

| 优先级 | 问题 | 位置 | 修法 | 验收 |
|---|---|---|---|---|
| P0 | 目录/图表名为英文 | ctex 加载后 | `\ctexset{...}` | `\typeout` + PDF 文本 |
| P0 | Sarasa 硬依赖 | `\gbt@fallback@cjkmono` | `\IfFontExistsTF` 链 | 无 Sarasa 环境可编译 |
| P0 | `.def` catcode 泄漏 | `\InputIfFileExists` 后 | `\makeatletter` | 无 xcolor/\st/\ul 错误 |
| P0 | color model 不展开 | `\@ifundefined` 分支 | `\edef` + `\noexpand` | 无 xcolor 错误 |
| P1 | `oneside` 硬编码 | 第 42 行 | 增加 `twoside` 选项 | 2 页文档第 2 页页码在左 |
| P1 | 附注未空二字 | `\notes` 第 468 行 | `\hspace*{2\ccwd}` | 视觉/位置 |
| P1 | 落款右空不符合 7.3.5.2 | `\signature`/`\signdate` | 不盖章模式：署名右空 2 字、日期首字右移 2 字；盖章模式日期右空 4 字 | 位置测量 |
| P1 | 目录页样式 | `\tableofcontents` | 新增 `\gongwentoc`，不改默认 | 视觉 |
| P2 | 版本/文档不同步 | README/doc/ProvidesClass | 统一到 0.1.15 | 检查 |
| P2 | `heading=true` 对 memoir 的 `\ps@headings` 警告 | ctex 选项 | 评估 `heading=false` + memoir 标题接口，或抑制警告 | 日志干净 |

### 2.1 补丁片段

**（1）名称中文化**

```tex
\RequirePackage[UTF8, scheme=plain, heading=true, fontset=none]{ctex}
\ctexset{
  contentsname   = 目录,
  listfigurename = 插图,
  listtablename  = 表格,
  figurename     = 图,
  tablename      = 表,
  abstractname   = 摘要,
  indexname      = 索引,
  appendixname   = 附录,
}
```

**（2）`twoside` 选项**

```tex
\newif\if@gbt@twoside
\@gbt@twosidefalse
\DeclareOption{twoside}{\@gbt@twosidetrue}
\DeclareOption{oneside}{\@gbt@twosidefalse}

\if@gbt@twoside
  \PassOptionsToClass{twoside}{memoir}
\else
  \PassOptionsToClass{oneside}{memoir}
\fi
\LoadClass[article, a4paper, 12pt]{memoir}
```

0.1.15 保持默认 `oneside`（兼容），0.2.0 再评估是否默认 `twoside`。

**（3）`\gongwentoc`**

```tex
\makeatletter
\newcommand{\gongwentoc}{%
  \clearpage
  \begingroup
  \thispagestyle{gongwen}%
  \begin{center}{\zihao{2}\dabiaosong 目\quad 录\par}\end{center}%
  \vspace{\baselineskip}%
  \@starttoc{toc}%
  \clearpage
  \endgroup
}
\makeatother
```

原型已验证：标题居中、页码 `— 1 —`、正文另页。条目字体可后续用 memoir 的 `\cftsectionfont` 调成三号仿宋；0.1.15 先保证“中文 + 独立成页 + 页码正确”。

## 3. 0.2.0：版头 / 落款 / 版记 / 附件

> 2026-12-01：0.2 已起头：`\gbtheader`（org/orgs、file-word、number、signers）、`\gbtsign` 不盖章模式（7.3.5.2 对齐）、`\gbtbackmatter`（主送/抄送/印发、0.35/0.25mm 线）已可用；`direction=up`、份号/密级/紧急、盖章/印章、附件/横排尚未接入。测试见 `tests/0.2/header.tex`、`sign.tex`、`backmatter.tex`。

### 3.1 API 原则

- 新命令一律 key-value，旧命令保留 wrapper；
- 所有尺寸可覆盖，默认值来自 `gbt9704-layout.json`；
- 布局算法不依赖具体字体；
- 任何“放不下”的情况给 warning + 可手动干预的退路，不静默溢出。

### 3.2 版头

目标 API：

```tex
\gbtheader{
  orgs        = {教育部, 财政部, 农业农村部},  % 联合；单机关写一个
  file-word   = true,                          % “文件”二字
  number      = {教财〔2026〕1号},
  direction   = down,                          % down/up；up 时字号居左、签发人居右
  signers     = {张三, 李四},                  % 多签发人，两列
  copy-number = {000001},                      % 份号
  security    = {秘密★1年},                    % 密级
  urgency     = {特急},                        % 紧急
}
```

旧接口：

```tex
\newcommand{\makeheader}[3]{%
  \gbtheader{orgs={#1}, number={#2}, signers={#3}}%
}
```

布局要点：

1. `orgs` 逐行居中/两端对齐，字号一致；主办机关在前。名称长短不一时优先拉宽/压缩字距，使整组看起来整齐（应用指南图 12，`pages/page-040.png`）；不要逐行简单居中了事。
2. “文件”二字放在整组名称右侧，按整组高度垂直居中；不要按第一行居中。单一机关且带“文件”时，名称与“文件”之间不加空格。
3. 名称总宽超过版心时，优先收紧字距/水平缩放（`\scalebox`），并 warning；不要自动降字号（标准要求字号一致，降字号反而更不庄重）。机关过多（极端 26 个）时按“只用主办机关标志 → 缩小联署标志字号/行距 → 调行距字距”的顺序退让（应用指南 OCR 1439）。
4. 35mm 不只是红头位置，而是“3 行多”的高度，正好容纳份号、密级和保密期限、紧急程度三行；份号/密级/紧急在版心左上角第 1/2/3 行，3 号黑体/阿拉伯数字，不改变红头 35mm。
5. 联合行文时发文字号用主办机关的字号（3 号仿宋）。上行文：1–2 个机关时，发文字号居左空一字、签发人居右空一字，同一行；3 个及以上机关时，“签发人：”与首行姓名在红头下空二行，姓名每行两个、中间空 1 字、每行首字对齐，两个字的人名中间补 1 字，发文字号与**最后一个**签发人姓名同一行（应用指南 OCR 1267-1277）。

### 3.3 落款与印章

目标 API：

```tex
\gbtsign{
  orgs       = {教育部, 财政部},
  date       = {2026年12月1日},
  seal       = true,
  seals      = {seal-1.png, seal-2.png},  % 与 orgs 对应；可选
  seal-width = 40mm,
}
```

两种模式：

**不盖章（7.3.5.2）**

- 第一个署名在正文（或附件说明）下空一行（约 10mm）；
- 主办机关署名在前，其余依次向下、与主办上下对齐；
- 署名右空二字；
- 日期在署名下一行，首字比署名首字右移二字；
- 日期比署名长时，日期右空二字，并相应增加署名右空字数。

**盖章（7.3.5.1）**

- 成文日期右空四字；署名以日期为准居中；
- 各机关署名按顺序排列，印章一一对应、端正、居中下压署名；
- **每排最多 3 个印章**；5 个机关按 3+2 两排；印章/署名纵向中心线重合，署名左右顺序与红头一致；
- 印章之间不相交/相切，每排两端不超版心；首排印章顶端距正文（或附件说明）不超过 1 行（10mm）；
- 最后一个印章同时下压最后一个署名和成文日期；印章下边缘与成文日期下边相切；
- 实在放不下时才用“此页无正文”兜底：印章盖到下一页，下一页第一行顶格“（此页无正文）”（应用指南 OCR 1742）。

实现建议：

- 先定成文日期基线（右空 4 字），再反推印章 y：印章下边缘与日期下边相切，使署名/日期处于印章中心偏下；首排印章顶端 ≤10mm。不要先摆印章再找日期。
- 印章/署名用 `\hbox to \linewidth` + `\hfil` 排布；印章用 `\smash{\raisebox{...}{\includegraphics[width=...]{...}}}` 叠加，避免撑高行距；3 个/排的宽度 = 3×seal-width + 2×gap ≤ `\linewidth`，超出时 warning 并要求 `rows`。
- 先做 1–3 个机关单排、5 个机关 3+2 两排；4/6 个机关可用 `rows={3,1}` / `{3,3}` 覆盖。自动分行按“每排 3 个、最后一排最后一个压日期”实现。
- 印章只接受用户提供的**透明底** PNG/PDF；白底图会盖住署名/日期，检测到白底或 alpha 缺失时 warning。**不生成、不伪造印章**。
- 溢出/重叠时 `\ClassWarning`，并给出可读诊断（例如“seal 2 overlaps seal 3; reduce seal-width or set rows”）。

### 3.4 版记

目标 API：

```tex
\gbtbackmatter{
  main-to   = {各省、自治区、直辖市人民政府，国务院各部委。}, % 主送移至版记（可选）
  copy-to   = {教育部办公厅，财政部办公厅。},
  printer   = {教育部办公厅},
  print-date= {2026年12月2日},
}
```

布局要点：

- **版记必须在偶数页**（双面印刷）；即使首页能放下也要移到第 2 页；篇幅超过一个折页（4 面）时页数一般为 4 的倍数；版记页/空白页不编页码（应用指南 OCR 1858-1860）。这条会改变分页算法，不能只在最后一页 `\vfill`。
- `\par\vfill` 把版记推到版心下边缘；空间不足时 `\needspace` + `\clearpage`；如果因此产生空白页，空白页和版记页都要抑制页码。
- 首条/末条粗线 0.35mm，中间细线 0.25mm，线宽等于版心；
- 抄送 4 号仿宋，左右各空一字，回行与冒号后首字对齐，最后一个机关后句号；
- 主送在抄送上一行，之间不加分隔线；
- 印发机关左空一字、印发日期右空一字，4 号仿宋，只占一行，日期后加“印发”；
- 末条分隔线与版心下边缘重合（用 `\vfill` + 零 `\parskip` 保证；测试量位置）。

### 3.5 附件

目标 API：

```tex
\begin{gbtattachments}
  \item 2026年度工作计划
  \item 人员名单
\end{gbtattachments}

\begin{gbtattachment}[number=1, title={2026年度工作计划}, landscape=false]
  ...
\end{gbtattachment}
```

要点：

- 附件说明：正文下空一行、左空二字“附件：”，多个用 `1.` 编号，名称后不加标点；回行与名称首字对齐。
- 附件正文：另面，左上角第一行“附件”+ 序号（3 号黑体，序号后**不加冒号**），标题在第三行居中（二号小标宋），正文格式同正文。
- 附件与正文不能一起装订时，左上角第一行加发文字号 + “附件”+ 序号，例如“国标委〔2012〕215号 附件1”（可选 `separate=true`）。
- 批转、转发、印发类公文，被批转/转发/印发的内容**不按附件处理**：不加附件说明、另面编排、首页也不标“附件”，建议单独做 `\gbtreprint` 或 `attachment=false`。
- 横向附件见 0.3。

### 3.6 页码与双面

- `twoside` 下：单页码居右空一字，双页码居左空一字；
- 4 号半角宋体，数字左右各一条一字线，一字线上距版心下边缘 7mm（注意：应用指南 OCR 2004 行写成“上边缘”，与标准 7.5 冲突；按标准用“下边缘”实现）；
- 空白页/版记页不编号（7.5）；信函首页不编号（10.1）；
- 附件与正文一起装订时页码连续；
- 提供 `\gbtblankpage`（无页码空白页）和 `\gbtpagenumber{suppress}` 开关。

### 3.7 标题与层次序数

- 标题：二号小标宋，红线下空二行，居中；支持手动 `\\` 断行；自动断行只做“尽量均衡”，不承诺完全符合梯形/菱形。
- 层次序数：`一、`（黑体）→ `（一）`（楷体）→ `1.`（仿宋）→ `（1）`（仿宋）。
- 当前 class 默认 `secnumdepth=0`，靠用户手写编号；0.2 增加 `numbering=auto` 选项，自动设置 `secnumdepth=4` 和 `\ctexset{section/number=..., aftername=...}`，默认仍 `manual`，避免和手写编号重复。
- 已用 ctex 验证：`section/number=\chinese{section}`、`subsection/number=（\chinese{subsection}）`、`subsubsection/number=\arabic{subsubsection}.`、`paragraph/number=（\arabic{paragraph}）` 可正确输出。

## 4. 0.3.0：特定格式与横排

### 4.1 信函格式（10.1）

- 发文机关标志上边缘至上页边 30mm（比通用格式上移 42mm），名称后**不加“文件”二字**；联合行文只用主办机关标志；
- 标志下 4mm 红色双线（上粗下细），距下页边 20mm 红色双线（上细下粗），线长 170mm（比版心 156mm 宽，居中）；
- 版心仍 156×225，但整体较常规**下移**；
- 份号/密级/紧急在第一条双线下居左顶格，发文字号在第一条双线下居右顶格；第一个要素距线为 3 号字高的 7/8；
- 标题在上一个要素下空二行；
- 首页不显示页码，从第 2 页开始；
- 版记不加印发机关/日期、不加分隔线，只有抄送，位于最后一页版心最下方。

实现：`format=letter` 选项或 `\gbtheader[format=letter]`；页面布局在 `\AtBeginDocument` 切换。不要用 `geometry` 重设整页，保留 memoir 的 typeblock。

### 4.2 命令（令）格式（10.2）

- 标志上边缘至版心上边缘 20mm；标志由发文机关**全称** + “命令”或“令”组成，一般不用简称；
- 联合发布命令：机关名称**分行、两端对齐**，“命令/令”置于所有名称右侧、上下居中（应用指南 OCR 2277）；
- 标志下空二行居中令号（一般采用“第××号”，不编虚位），令号下空二行正文；
- 命令一般**无标题**，令号与正文之间**没有红色分隔线**；
- 签发人职务、签名章、成文日期按 7.3.5.3 竖排，每行一个机关；签名章下空一行、右空四字标日期。

### 4.3 纪要格式（10.3）

- 标志上边缘至版心上边缘 35mm；标志“×××纪要”，不加“文件”；
- 纪要编号作用等同发文字号，可居中编排在标志下空二行（“第××号”，不编虚位），也可不用；
- 出席/请假/列席名单：正文或附件说明下空一行、左空二字，“出席”+ 全角冒号，3 号黑体；名单 3 号仿宋，回行与冒号后首字对齐，段末句号；
- 会议纪要**不加盖印章**；
- 格式可自定义，提供 `minutes` 选项和 `\gbtattendees{...}`。

### 4.4 横排表格/附件（第 8 章）

关键：**页码位置与公文其他页码保持一致**；单页码表头在订口一边，双页码表头在切口一边。

- 页码在横表的**左侧**：单页码在表的左下角，双页码在表的左上角。竖版纸上看，就是奇数页右下、偶数页左下，页码**正立不旋转**（应用指南 OCR 2020；图 31 见 `pages/page-067.png`）。
- 不要直接用 `pdflscape`：它会把整页（含页码）旋转，页码跑到侧边，不符合 7.5/8。
- 推荐“竖版纸 + 内容旋转 90°”：`\rotatebox{90}` 包一个 `\vbox`，宽取 `\textheight`、高取 `\textwidth`，页码仍由 `gongwen` 页脚在版心下边缘之下 7mm 输出。
- 单/双页旋转方向相反：奇数页表头朝左（订口），偶数页朝右（切口）；用 `\ifodd\value{page}` 切换。
- A3 表格：作为最后一页时放在封三之前，一般不编页码；在中间时编暗码（应用指南 OCR 2022）。
- 整页横向附件（不是表格）可用 `\begin{gbtlandscapepage}`：页面保持 A4 纵向，内容旋转；如用户确实要 PDF 页面横向，另给 `pdfpage=true` 选项，并明确“页码会随页面旋转，不符合 7.5”。
- 用式样图 10/11 和实际双面打印校准。

## 5. 工程化

### 5.1 测试

- 每个示例一个 `.tex`：单机关通知、联合发文（2/3/5 机关+印章）、上行文（多签发人）、附件说明+附件页、横排表格、信函、命令、纪要、空白页/版记页、版记偶数页、A3 表格。
- 编译矩阵：LuaLaTeX / XeLaTeX；`emoji`/`noemoji`；`fzfonts`/`fandol`；`oneside`/`twoside`；`numbering=manual/auto`。
- 断言：
  - exit 0；
  - `pdfinfo` 页面 210×297mm；
  - `pdftotext` 含关键字符串（目录、附件、抄送等）；
  - `zref-savepos` 位置在 ±0.5mm；
  - `pdftoppm` + `compare` 做视觉回归（容差，不追求像素级）。
- CI 用 TeX Live + Fandol，不依赖 Windows 方正字体；`fzfonts` 单独手动/定时任务。
- 加 `chktex`/`lacheck` 只做参考，不作为门禁（公文排版误报多）。

### 5.2 文档与示例

- 重写 `gbt9704-doc.tex`，版本与 class 同步；每节对应标准条款。
- `examples/` 放 7–9 个可编译样例，每个样例首行注释“对应标准条款/预期页数”。
- `docs/standard-mapping.md`：条款 → 命令 → 测试文件。
- FAQ：字体缺失、目录、emoji、印章、横排、Overfull box。

### 5.3 版本与发布

- 统一版本号：`\ProvidesClass`、README、doc、CHANGELOG、git tag 一处生成/校验。
- 发布节奏：0.1.15（2026-12）→ 0.2.0（2027-02，赶 TeX Live 2027 冻结）→ 0.3.0（2027 年中）。
- CTAN 上传用 `l3build ctan` 或固定目录结构；确保 `gbt9704/` 顶层目录、无临时文件。
- 0.2.0 的破坏性变更（默认 `noemoji`、`twoside`、key-value）在 CHANGELOG 里单列，旧命令保留 wrapper 至少一个 minor。

### 5.4 Issue 管理

- 标签：`bug`、`font`、`format:joint`、`format:letter`、`format:order`、`format:minutes`、`landscape`、`docs`、`good first issue`。
- 每个特殊格式单独开 issue，避免一个 issue 里滚 20 个需求。
- 公开 `ROADMAP.md`，标注“已排期/待样例/需要帮助”。

## 6. 需要拍板的决策

1. **emoji 默认**：0.2.0 改 `noemoji`（推荐）还是保留 `emoji`？前者干净但破坏兼容；后者需在文档里明确“不推荐正式公文”。
2. **`twoside` 默认**：0.2.0 改默认双面（符合 6.2 双面印刷）还是保持 `oneside` 兼容？
3. **印章**：只做“用户图片定位”（推荐），还是也要画一个示意红圈？后者有法律/伦理风险，不建议。
4. **API 破坏**：接受 0.2.0 引入 key-value 并保留旧 wrapper，还是继续加位置参数？前者长期干净，后者短期省事。
5. **优先级**：联合红头/落款 → 版记 → 横排 → 信函/命令/纪要，是否同意？如果用户最需要横排附件，可以把横排提前到 0.2.x。
6. **共建**：是否邀请该用户做 tester/co-maintainer？他用了 20 年 LaTeX，能提供真实样例，价值很高。

## 7. 参考

- GB/T 9704-2012 全文（内蒙古法院转载）：http://cyzqfy.nmgfy.gov.cn/article/detail/2013/08/id/1045629.shtml
- GB/T 9704-2012 全文（白城，含第 10 章）：http://xxgk.jlbc.gov.cn/zcbm/fgw_6325/xxgkml/201301/t20130114_761412.html
- 徐成华等《GB/T 9704-2012〈党政机关公文格式〉国家标准应用指南》，中国质检出版社/中国标准出版社，2012。OCR 与逐页图：`/home/songwp/Remote-cwgs/ocr-gongwen-guide/`；阅读笔记见 `docs/reference-gbt9704-guide.md`。
- CTAN gbt9704：https://ctan.org/pkg/gbt9704
- ctex 文档：`texdoc ctex`；本机 `ctex.sty` 2.6.5
