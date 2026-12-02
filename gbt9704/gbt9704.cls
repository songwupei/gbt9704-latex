% ==================================================
%  gbt9704.cls  v0.3.0-alpha1 20261202
%  SPDX-License-Identifier: LPPL-1.3c
%  基于 ctexart（article + ctex）+ geometry + fancyhdr
%  符合 GB/T 9704-2012 公文格式标准
%  支持 LuaLaTeX/XeLaTeX；fandol 选项用于无中文字体的 CI
% ==================================================

\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{gbt9704}[2026-12-02 v0.3.0-alpha1 GB/T 9704-2012 Document Class]

% ------------------ 引擎检测 ------------------
\RequirePackage{iftex}
\ifLuaTeX\else
  \ClassWarning{gbt9704}{LuaLaTeX is recommended. Colored emoji requires LuaLaTeX+Harfbuzz.}
\fi

% ------------------ 选项处理 ------------------
\newif\if@gbt@redline
\@gbt@redlinefalse
\newif\if@gbt@titleindent
\@gbt@titleindenttrue  % 默认开启缩进（符合国标）
\newif\if@gbt@zhlineskip
\@gbt@zhlineskipfalse
\newif\if@gbt@emoji
\@gbt@emojitrue
\newif\if@gbt@fzfonts
\@gbt@fzfontsfalse  % 默认使用 fallback 开源字体
\newif\if@gbt@fandol
\@gbt@fandolfalse   % 打开后用 TeX Live 自带的 Fandol（无系统中文/方正字体的机器、CI 用）

\DeclareOption{redline}{\@gbt@redlinetrue}
\DeclareOption{noredline}{\@gbt@redlinefalse}
\DeclareOption{titleindent}{\@gbt@titleindenttrue}
\DeclareOption{notitleindent}{\@gbt@titleindentfalse}
\DeclareOption{zhlineskip}{\@gbt@zhlineskiptrue}
\DeclareOption{emoji}{\@gbt@emojitrue}
\DeclareOption{noemoji}{\@gbt@emojifalse}
\DeclareOption{fzfonts}{\@gbt@fzfontstrue}
\DeclareOption{fandol}{\@gbt@fandoltrue}
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{ctexart}}
\ProcessOptions\relax

% ------------------ 基础类与中文 ------------------
% 基类：ctexart（article + ctex）。不再依赖 memoir——memoir 与 geometry /
% fancyhdr / titlesec 互斥，且 ctex 需要把 memoir 当"非标准文档类"打补丁
% （会告警、补丁不全）。版面改由 geometry 控制、页脚由 fancyhdr 控制。
\LoadClass[UTF8, a4paper, 12pt, scheme=plain, heading=true, fontset=none]{ctexart}
% scheme=plain 只保留英文名称；显式设中文名，避免目录显示 Contents。
% 不使用 scheme=chinese，避免它同时改 autoindent/line_spread，影响 28pt 行距。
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

% ------------------ zhlineskip 行距支持 ------------------
% GB/T 9704 要求正文三号（16pt）行距 28pt
%   bodytextleadingratio = 28pt / 16pt = 1.75
%   footnoteleadingratio 与正文保持一致
%   数学公式恢复西文行距（restoremathleading）
\if@gbt@zhlineskip
  \RequirePackage[
    bodytextleadingratio = 1.75,
    footnoteleadingratio = 1.75,
    restoremathleading,
    quiet
  ]{zhlineskip}
\fi

% ------------------ 字体设置 ------------------
\RequirePackage{fontspec}

% 等宽字体回退：TeX Live 不保证的字体不能成为硬依赖
\newcommand{\gbt@fallback@latinmono}{%
  \IfFontExistsTF{DejaVu Sans Mono}{%
    \setmonofont{DejaVu Sans Mono}%
  }{%
    \setmonofont{Latin Modern Mono}%
  }%
}
\newcommand{\gbt@fallback@cjkmono}{%
  \IfFontExistsTF{Sarasa Mono SC}{%
    \setCJKmonofont{Sarasa Mono SC}%
  }{%
    \IfFontExistsTF{LXGW WenKai Mono}{%
      \setCJKmonofont{LXGW WenKai Mono}%
    }{%
      \IfFontExistsTF{Noto Sans Mono CJK SC}{%
        \setCJKmonofont{Noto Sans Mono CJK SC}%
      }{%
        \setCJKmonofont{FangSong}%
        \ClassWarningNoLine{gbt9704}{%
          Sarasa Mono SC / LXGW WenKai Mono / Noto Sans Mono CJK SC not found; CJK monospace falls back to FangSong}%
      }%
    }%
  }%
}

\if@gbt@fzfonts
  % ================================================================
  % fzfonts — 方正商用字体方案
  % 匹配西文：Times New Roman（衬线）、Arial（无衬线）、Consolas（等宽）
  % 数学字体：newtxmath（与 Times 完美匹配）
  % ================================================================

  % --- 红头字体：方正小标宋简体 → 方正小标宋_GBK → 大标宋 → SimHei ---
  \IfFontExistsTF{FZXiaoBiaoSong-B05S}{
    \setCJKfamilyfont{xiaobiaosong}{FZXiaoBiaoSong-B05S}
  }{
    \IfFontExistsTF{FZXiaoBiaoSong-B05}{
      \setCJKfamilyfont{xiaobiaosong}{FZXiaoBiaoSong-B05}
      \ClassWarning{gbt9704}{FZXiaoBiaoSong-B05S not found, using FZXiaoBiaoSong-B05}
    }{
      \IfFontExistsTF{FZDaBiaoSong-B06}{
        \setCJKfamilyfont{xiaobiaosong}{FZDaBiaoSong-B06}
        \ClassWarning{gbt9704}{FangZheng XiaoBiaoSong not found, using FZDaBiaoSong-B06}
      }{
        \setCJKfamilyfont{xiaobiaosong}{SimHei}[AutoFakeBold=2.5]
        \ClassWarning{gbt9704}{FangZheng XiaoBiaoSong/DaBiaoSong not found, using SimHei}
      }
    }
  }

  % --- 主字体：方正仿宋 ---
  \setCJKmainfont{FZFangSong-Z02}[AutoFakeBold=3.17, AutoFakeSlant=0.2]
  \setCJKsansfont{FZHei-B01}[Scale=1]  % 锁定 Scale，防止 unicode-math 全局缩放
  \setCJKfamilyfont{zhfs}{FZFangSong-Z02}
  \setCJKfamilyfont{zhkai}{FZKai-Z03}
  \setCJKfamilyfont{zhsong}{FZShuSong-Z01}

  % --- 西文：Times New Roman 系 ---
  \setmainfont{Times New Roman}
  \setsansfont{Arial}
  \IfFontExistsTF{Consolas}{%
    \setmonofont{Consolas}%
    \def\gbt@resetmonofont{\setmonofont{Consolas}}%
  }{%
    \gbt@fallback@latinmono
    \let\gbt@resetmonofont\gbt@fallback@latinmono
  }

  % --- 数学字体 ---
  % LuaLaTeX 下 newtxmath 可能冲突，公文场景极少数学公式
  % 使用默认 Latin Modern Math（与 Times New Roman 的 x-height 接近）
  \IfFileExists{amsmath.sty}{\RequirePackage{amsmath}}{}

  % --- 字体切换命令 ---
  \newcommand{\gbt@redheadfont}{\CJKfamily{xiaobiaosong}}
  \newcommand{\heiti}{\sffamily}
  \newcommand{\kaishu}{\CJKfamily{zhkai}}
  \newcommand{\fangsong}{\CJKfamily{zhfs}}
  \newcommand{\songti}{\CJKfamily{zhsong}}
  \newcommand{\dabiaosong}{\CJKfamily{xiaobiaosong}}

\else
  % ================================================================
  % fallback — 开源/系统字体方案（默认）
  % 匹配西文：LMRoman（Latin Modern）
  % ================================================================

  \if@gbt@fandol
    % --- fandol 选项：只用 TeX Live 自带字体（不依赖系统字体/fontconfig）---
    % 供没有中文系统字体或方正字体的机器使用（CI、精简 Linux、云容器）。
    % 注意：不要用 \IfFontExistsTF 判断 TeX 树内字体——检测不到，
    % 且对缺失字体会退化成 METAFONT 查找并中断编译。
    % 注意：TeX 树内的字体必须写"文件名+扩展名"（.otf），
    % 只写家族名时 xeCJK 会退化成 METAFONT（TFM）查找并报 `I can't find file'。
    \setCJKfamilyfont{dabiaosong}{FandolSong-Regular.otf}[AutoFakeBold=2.5]
    \setCJKmainfont{FandolFang-Regular.otf}[AutoFakeBold=3.17, AutoFakeSlant=0.2]
    \setCJKsansfont{FandolHei-Regular.otf}[Scale=1]
    \setCJKfamilyfont{zhfs}{FandolFang-Regular.otf}
    \setCJKfamilyfont{zhkai}{FandolKai-Regular.otf}
    \setCJKfamilyfont{zhsong}{FandolSong-Regular.otf}
    \setCJKmonofont{FandolHei-Regular.otf}
    \setmonofont{lmmono10-regular.otf}
    \def\gbt@resetmonofont{\setmonofont{lmmono10-regular.otf}}
  \else
    % --- 系统字体方案（Windows/WPS 机器默认）：方正大标宋 → SimHei ---
    \IfFontExistsTF{FZDaBiaoSong-B06}{
      \setCJKfamilyfont{dabiaosong}{FZDaBiaoSong-B06}
    }{
      \setCJKfamilyfont{dabiaosong}{SimHei}[AutoFakeBold=2.5]
      \ClassWarning{gbt9704}{FZDaBiaoSong-B06 not found, using SimHei as fallback}
    }

    % --- 主字体：仿宋 ---
    \setCJKmainfont{FangSong}[AutoFakeBold=3.17, AutoFakeSlant=0.2]
    \setCJKsansfont{SimHei}[Scale=1]  % 锁定 Scale，防止 unicode-math 全局缩放
    \setCJKfamilyfont{zhfs}{FangSong}
    \setCJKfamilyfont{zhkai}{KaiTi}
    \setCJKfamilyfont{zhsong}{SimSun}

    % --- 等宽字体（非 TeX Live 必备，做存在性回退） ---
    \gbt@fallback@cjkmono
    \gbt@fallback@latinmono
    \let\gbt@resetmonofont\gbt@fallback@latinmono
  \fi

  % --- 字体切换命令 ---
  \newcommand{\gbt@redheadfont}{\CJKfamily{dabiaosong}}
  \newcommand{\heiti}{\sffamily}
  \newcommand{\kaishu}{\CJKfamily{zhkai}}
  \newcommand{\fangsong}{\CJKfamily{zhfs}}
  \newcommand{\songti}{\CJKfamily{zhsong}}
  \newcommand{\dabiaosong}{\CJKfamily{dabiaosong}}

\fi

% --- 跨主题通用 ---
% 仿宋斜体（用于强调）
\if@gbt@fandol
  \newCJKfontfamily{\FangSongItalic}[AutoFakeSlant=0.2]{FandolFang-Regular.otf}
\else
  \newCJKfontfamily{\FangSongItalic}[AutoFakeSlant=0.2]{FangSong}
\fi

% ------------------ 彩色 Emoji 支持（双引擎） ------------------
% LuaLaTeX：bxcoloremoji → twemojis 渲染管线，输出 PDF 彩色矢量图形
% XeLaTeX：Segoe UI Emoji / NotoEmoji 字体回退（COLRv0 剥离后黑白渲染）
\if@gbt@emoji
  \ifLuaTeX
    \IfFileExists{bxcoloremoji.sty}{%
      \RequirePackage{bxcoloremoji}
      % Lua 辅助函数：十进制 Unicode 码点 → 十六进制字符串
      \directlua{
        function gbt_cp2hex(cp)
          local h = string.format("\@percentchar X", cp)
          tex.sprint(h)
        end
      }
    }{%
      \ClassWarning{gbt9704}{bxcoloremoji package not found. Install via: tlmgr install bxcoloremoji}
      \@gbt@emojifalse
    }
  \else
    % XeLaTeX / other：用 TeX Live noto-emoji 包自带的 B&W 轮廓字体
    % （COLRv0 彩色 emoji 由 LuaLaTeX 分支处理）。
    % 注意：不要用 \IfFontExistsTF 探测系统 emoji 字体——对缺失字体会退化成
    % METAFONT（TFM）查找并报 "I can't find file" 中断编译（CI 上必现）。
    \newfontfamily{\gbtemojifont}{NotoEmoji-Regular.ttf}[Extension=.ttf, Scale=MatchUppercase]
  \fi
\fi

% 用户命令：\emoji{<Unicode 字符>}
\if@gbt@emoji
  \ifLuaTeX
    % LuaLaTeX：bxcoloremoji 彩色矢量渲染
    % 多码点序列（ZWJ、肤色修饰、VS16 等）只取首字符码点，其余丢弃
    \def\gbt@emoji@getfirst#1#2\gbt@emoji@end{%
      \edef\@gbt@emoji@cp{\number`#1}%
      \edef\@gbt@emoji@hex{\directlua{gbt_cp2hex(\@gbt@emoji@cp)}}%
      \ifx\@gbt@emoji@hex\@empty
        \ClassWarning{gbt9704}{Emoji conversion failed}%
        [#1#2]%
      \else
        \expandafter\coloremojicode\expandafter{\@gbt@emoji@hex}%
      \fi
    }
    \newcommand{\emoji}[1]{%
      \gbt@emoji@getfirst#1\gbt@emoji@end
    }
  \else
    % XeLaTeX / other：字体回退渲染（天然支持多码点序列）
    \newcommand{\emoji}[1]{{\gbtemojifont #1}}
  \fi
\else
  \newcommand{\emoji}[1]{%
    \ClassWarning{gbt9704}{Emoji not available: \detokenize{#1}}%
    [#1]%
  }
\fi

% ------------------ 页面布局 ------------------
% GB/T 9704-2012 §5.2.1：天头 37mm、订口 28mm、版心 156mm×225mm
% （右边距 210−28−156=26mm、下边距 297−37−225=35mm）。
% geometry 直接给出精确版心，不需要像 memoir 那样"凑整行"再校正。
\RequirePackage[
  a4paper,
  top=37mm, bottom=35mm, left=28mm, right=26mm,
  includehead=false, includefoot=false
]{geometry}
% §5.2.3：每面 22 行，行距 28pt（3 号字 = 16pt，28pt 行距下 22 行恰好落在 225mm 内）
\setlength{\baselineskip}{28pt}
\setlength{\parindent}{2em}
\setlength{\parskip}{0pt plus 0pt minus 0pt}

\setcounter{secnumdepth}{0}

% ------------------ 段落格式（全局） ------------------
\RequirePackage{indentfirst}  % 确保章节后第一段也缩进

% CJK 断行优化
\hyphenpenalty=10000
\tolerance=1000
\emergencystretch=\maxdimen

\RequirePackage[normalem]{ulem}  % CJK 安全的删除线（替代 soul）
\RequirePackage{alltt}           % alltt 环境 — 保留空白且支持 \emoji{} 命令

% ------------------ 颜色定义 ------------------
\RequirePackage{xcolor}
% 布局参数（由 gbt9704-layout.json 自动生成）
% 提供回退默认值，.def 文件存在时覆盖
\def\gbt@layout@headerOrg@fontSize{\zihao{0}}
\def\gbt@layout@headerOrg@horizontalScale{0.75}
\def\gbt@layout@headerOrg@spaceAbove{4cm}
\def\gbt@layout@headerOrg@strokeWidth{0pt}
\def\gbt@layout@headerNumber@fontSize{\zihao{3}}
\def\gbt@layout@headerNumber@spaceAfterHeaderOrg{0.5cm}
\def\gbt@layout@redline@thickness{1.5pt}
\def\gbt@layout@redline@spaceBefore{0.1cm}
\def\gbt@layout@redline@spaceAfter{0.3cm}
\def\gbt@layout@title@fontSize{\zihao{2}}
\def\gbt@layout@title@fontFamily{dabiaosong}
\def\gbt@layout@mainreceiver@fontSize{\zihao{3}}
\def\gbt@layout@signature@fontSize{\zihao{3}}
\def\gbt@layout@signature@rightPad{2\ccwd}
\def\gbt@layout@signdate@fontSize{\zihao{3}}
\def\gbt@layout@signdate@rightPad{2\ccwd}
\def\gbt@layout@pageNumber@fontSize{\zihao{4}}
\def\gbt@layout@pageNumber@spaceAbove{7mm}
\def\gbt@layout@pageNumber@inset{1em}

% 注意：.def 由 json2def.py 生成，早期版本带 \makeatletter/\makeatother，
% 直接加载会把后续类代码里的 @ 变成非字母（\@ifundefined 等立刻失效）。
% 现在生成器已不再输出这两条；这里加载后重新断言 \makeatletter，
% 以便兼容仍带 \makeatother 的旧版 .def（例如 dist 分支已发布的副本）。
\InputIfFileExists{gbt9704-layout.def}{}{%
  \ClassWarning{gbt9704}{gbt9704-layout.def not found, using built-in defaults}%
}
\makeatletter
% Color must be defined AFTER .def load (so .def can override it)
\@ifundefined{gbt@layout@color@chineseRed@model}{%
  \definecolor{chinese-red}{RGB}{200,16,46}%
}{%
  % xcolor 不展开 model 参数，先 edef 成具体值
  \edef\gbt@tmpcolor{\noexpand\definecolor{chinese-red}%
    {\gbt@layout@color@chineseRed@model}{\gbt@layout@color@chineseRed@value}}%
  \gbt@tmpcolor
}

% ------------------ 表格与图片支持 ------------------
\RequirePackage{graphicx}
\RequirePackage{array}
\RequirePackage{booktabs}
\RequirePackage{longtable}
\RequirePackage{caption}
\RequirePackage{subcaption}
\RequirePackage{fcolumn}       % 财务表格：千分位分隔、小数点对齐、\sumline

\DeclareCaptionFont{sanhao}{\zihao{3}\fangsong}
\captionsetup{
    font=sanhao,
    labelsep=quad,
    justification=centering,
    singlelinecheck=false,
    skip=8pt,
}

% ------------------ 财务表格 (fcolumn) ------------------
% 便捷列类型：
%   C  — Chinese financial：逗号千分位，小数点，三位分组（1,234.56）
%   N  — 数字列（无千分位，两位小数，小数点对齐）
\newcolumntype{C}{F,.{3.2}{}}
\newcolumntype{N}{F{}{.2}{}{}}

% 财务表格环境：自动重置 sumline 计数器
\newenvironment{financialtable}[1]{%
  \zihao{3}\fangsong
  \setlength{\baselineskip}{28pt}
  \resetsumline
  \begin{tabular}{#1}
}{%
  \end{tabular}
}

% ------------------ 标题格式 ------------------
% pandoc 兼容：\title 存储，\maketitle 输出
% 样式：大标宋、居中、二号字、28pt 行距
\let\@gongwentitle\@empty
\renewcommand{\title}[1]{\def\@gongwentitle{#1}}
\renewcommand{\maketitle}{%
  \ifx\@gongwentitle\@empty\else
    \gongwentitle{\@gongwentitle}
  \fi
}

% 公文大标题（版头后、主送前，始终顶格居中）
% 字体由 layout.json 的 title.font_family 控制（GB/T 9704-2012 §7.3.1：2 号小标宋）
\newcommand{\gongwentitle}[1]{%
  \begingroup
  \gbt@layout@title@fontSize
  \CJKfamily{\gbt@layout@title@fontFamily}%
  \setlength{\baselineskip}{28pt}
  \begin{center}#1\par\end{center}\endgroup
}

% 公文副标题（紧随大标题之后，三号仿宋居中）
\newcommand{\gongwensubtitle}[1]{%
  \begingroup\zihao{3}\fangsong\setlength{\baselineskip}{28pt}
  \begin{center}#1\par\end{center}\endgroup
}

% 公文目录（非 GB/T 9704 要素；供长报告/汇编使用）
% 标题居中二号小标宋，目录独立成页，页码沿用 gongwen 页脚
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


% ------------------ 章节格式（ctex 原生接口，heading=true 兼容） ------------------
% 标题的段前/段后间距统一由下面的 \ctexset（section/subsection/subsubsection
% 的 beforeskip/afterskip）控制；原先这里另有一组 memoir 的
% \setbeforesecskip/\setaftersecskip 等，与 ctexset 完全重复，已删除。

\AtBeginDocument{%
  \zihao{3}\setlength{\baselineskip}{28pt}%
  \setlength{\parindent}{2\ccwd}%

  % 确保 monofont 在 lmodern 等模板包之后仍生效（沿用同一回退策略）
  \gbt@resetmonofont

  % 标题行沿用正文行距：否则标题按其自身字号（三号）的行距 19.2pt 计算行节距，
  % 会出现"标题紧贴上一段"（§5.2.3 每面 22 行、行距一致的行文要求）。
  \newcommand{\gbt@heading@lineskip}{%
    \setlength{\baselineskip}{\gbt@layout@body@lineSpacingPt pt}}

  % 标题样式（使用 ctex 原生接口，heading=true 时正确生效）
  \ctexset{
    section = {
      format = \zihao{3}\heiti\raggedright\gbt@heading@lineskip,
      beforeskip = 0pt,
      afterskip = 0pt,
    },
    subsection = {
      format = \zihao{3}\kaishu\bfseries\raggedright\gbt@heading@lineskip,
      beforeskip = 0pt,
      afterskip = 0pt,
    },
    subsubsection = {
      format = \zihao{3}\normalfont\bfseries\raggedright\gbt@heading@lineskip,
      beforeskip = 0pt,
      afterskip = 0pt,
    },
  }
  % 标题缩进控制
  \if@gbt@titleindent
    \ctexset{
      section/indent = 2\ccwd,
      subsection/indent = 2\ccwd,
      subsubsection/indent = 2\ccwd,
    }
  \else
    \ctexset{
      section/indent = 0pt,
      subsection/indent = 0pt,
      subsubsection/indent = 0pt,
    }
  \fi

  % 修复 soul 包对 CJK 不兼容：重定义 \st \ul 为 ulem 版本
  \@ifpackageloaded{soul}{%
    \renewcommand{\st}[1]{\sout{#1}}%
    \renewcommand{\ul}[1]{\uline{#1}}%
  }{%
    \providecommand{\st}[1]{\sout{#1}}%
    \providecommand{\ul}[1]{\uline{#1}}%
  }%
}

% ------------------ 公文组件命令 ------------------

% 红头版头
% #1 = 发文机关（自动使用当前字体主题的红头字体）
% #2 = 发文字号
% #3 = 签发人（可选，留空则不显示）
\newcommand{\makeheader}[3]{%
  \thispagestyle{gongwen}%
  \begin{center}\vspace*{\gbt@layout@headerOrg@spaceAbove}
    \parbox{\textwidth}{\centering
      \gbt@layout@headerOrg@fontSize
      \gbt@redheadfont
      \textcolor{chinese-red}{%
        \scalebox{\gbt@layout@headerOrg@horizontalScale}[1]{#1}}}%
    \vspace{\gbt@layout@headerNumber@spaceAfterHeaderOrg}
    \parbox{\textwidth}{\centering
      \gbt@layout@headerNumber@fontSize\fangsong #2
      \\[0.2cm]
      \gbt@layout@headerNumber@fontSize\fangsong #3}%
    \vspace{\gbt@layout@redline@spaceBefore}
    \if@gbt@redline
      \textcolor{chinese-red}{%
        \rule{\textwidth}{\gbt@layout@redline@thickness}}%
    \fi
    \vspace{\gbt@layout@redline@spaceAfter}
  \end{center}
}

% ------------------ 版头（0.3 API，实验） ------------------
% \gbtheader{orgs={教育部,财政部}, file-word=true, number={教财〔2026〕1号}}
% 目前支持下行文单/多机关；direction=up、份号/密级/紧急、印章尚未接入。
\RequirePackage{keyval}
\newif\ifgbt@hdr@fileword
\gbt@hdr@filewordfalse
\def\gbt@hdr@stack{}
\newif\ifgbt@hdr@first
\newbox\gbt@hdrbox
\newbox\gbt@hdrwordbox
\newdimen\gbt@hdr@raise
\def\gbt@hdr@org{}
\def\gbt@hdr@orgs{}
\def\gbt@hdr@number{}
\def\gbt@hdr@signers{}
\def\gbt@hdr@direction{down}
\def\gbt@hdr@up{up}

\define@key{gbt}{org}{\def\gbt@hdr@org{#1}}
\define@key{gbt}{orgs}{\def\gbt@hdr@orgs{#1}}
\define@key{gbt}{number}{\def\gbt@hdr@number{#1}}
\define@key{gbt}{signers}{\def\gbt@hdr@signers{#1}}
\define@key{gbt}{direction}{\def\gbt@hdr@direction{#1}}
\define@key{gbt}{file-word}[true]{\csname gbt@hdr@fileword#1\endcsname}

\newcommand{\gbt@hdr@addline}[1]{%
  \edef\gbt@hdr@line{#1}%
  \ifgbt@hdr@first
    \gbt@hdr@firstfalse
    \edef\gbt@hdr@stack{\gbt@hdr@line}%
  \else
    \edef\gbt@hdr@stack{\gbt@hdr@stack\\\gbt@hdr@line}%
  \fi
}

\newcommand{\gbtheader}[1]{%
  \begingroup
  \def\gbt@hdr@org{}%
  \def\gbt@hdr@orgs{}%
  \def\gbt@hdr@number{}%
  \def\gbt@hdr@signers{}%
  \def\gbt@hdr@direction{down}%
  \gbt@hdr@filewordfalse
  \setkeys{gbt}{#1}%
  \ifx\gbt@hdr@direction\gbt@hdr@up
    \ClassWarningNoLine{gbt9704}{gbtheader: direction=up not implemented yet; using down}%
  \fi
  \def\gbt@hdr@stack{}%
  \gbt@hdr@firsttrue
  \ifx\gbt@hdr@orgs\@empty
    \ifx\gbt@hdr@org\@empty
      \ClassWarningNoLine{gbt9704}{gbtheader: empty org/orgs}%
    \else
      \gbt@hdr@addline{\gbt@hdr@org}%
    \fi
  \else
    \@for\gbt@hdr@item:=\gbt@hdr@orgs\do{%
      \gbt@hdr@addline{\gbt@hdr@item}%
    }%
  \fi
  \thispagestyle{gongwen}%
  \begin{center}%
    \vspace*{\gbt@layout@headerOrg@spaceAbove}%
    \setbox\gbt@hdrbox=\hbox{%
      \gbt@layout@headerOrg@fontSize
      \gbt@redheadfont
      \setlength{\baselineskip}{1.1em}%
      \textcolor{chinese-red}{%
        \scalebox{\gbt@layout@headerOrg@horizontalScale}[1]{%
          \shortstack[c]{\gbt@hdr@stack}}}%
    }%
    \ifgbt@hdr@fileword
      \setbox\gbt@hdrwordbox=\hbox{%
        \gbt@layout@headerOrg@fontSize\gbt@redheadfont
        \textcolor{chinese-red}{%
          \scalebox{\gbt@layout@headerOrg@horizontalScale}[1]{文件}}}%
      \gbt@hdr@raise=\dimexpr
        0.5\ht\gbt@hdrbox-0.5\dp\gbt@hdrbox
        -0.5\ht\gbt@hdrwordbox+0.5\dp\gbt@hdrwordbox\relax
      \setbox\gbt@hdrbox=\hbox{\copy\gbt@hdrbox\hspace{0.08em}%
        \raisebox{\gbt@hdr@raise}{\copy\gbt@hdrwordbox}}%
    \fi
    \ifdim\wd\gbt@hdrbox>\textwidth
      \ClassWarningNoLine{gbt9704}{gbtheader: header wider than textwidth}%
    \fi
    \hbox to \textwidth{\hfil\copy\gbt@hdrbox\hfil}\par
    \vspace{\gbt@layout@headerNumber@spaceAfterHeaderOrg}%
    \parbox{\textwidth}{\centering
      \gbt@layout@headerNumber@fontSize\fangsong \gbt@hdr@number
      \ifx\gbt@hdr@signers\@empty\else\\[0.2cm]
        \gbt@layout@headerNumber@fontSize\fangsong \gbt@hdr@signers\fi}\par
    \vspace{\gbt@layout@redline@spaceBefore}%
    \if@gbt@redline
      \noindent\textcolor{chinese-red}{%
        \rule{\textwidth}{\gbt@layout@redline@thickness}}\par
    \fi
    \vspace{\gbt@layout@redline@spaceAfter}%
  \end{center}%
  \endgroup
}


% 主送机关
\newcommand{\mainreceiver}[1]{%
  \begingroup
  \gbt@layout@mainreceiver@fontSize
  \setlength{\baselineskip}{28pt}%
  \noindent #1\par
  \endgroup
}

% 单附件（带"附件："前缀）
% 按 GB/T 9704-2012 7.3.4，正文下空一行编排"附件"
\newcommand{\attachmentHZ}[1]{%
  \par\vspace{\baselineskip}\begingroup\zihao{3}\fangsong
  \setlength{\baselineskip}{28pt}\setlength{\parindent}{2\ccwd}
  附件：#1\par\endgroup
}

% 单附件（不带"附件："前缀，适用于附件列表中的条目）
\newcommand{\attachmentNOHZ}[1]{%
  \par\begingroup\zihao{3}\fangsong
  \setlength{\baselineskip}{28pt}\setlength{\parindent}{5\ccwd}
  #1\par\endgroup
}

% 多附件环境
% 首个附件项前空一行（\baselineskip），后续项自然衔接无额外间距
\newenvironment{attachments}{%
  \par\vspace{\baselineskip}\zihao{3}\fangsong\setlength{\baselineskip}{28pt}%
  \setlength{\parindent}{2\ccwd}\noindent\hspace{2\ccwd}附件：%
}{\par}

% 多附件条目（可选参数控制缩进量，默认 4.9\ccwd）
% 附件条目之间使用自然行距（28pt），无额外段间距
\newcommand{\attachmentitem}[2][4.9]{%
  \par\noindent\hspace*{#1\ccwd}%
  \parbox[t]{\dimexpr\linewidth-#1\ccwd\relax}{\setlength{\baselineskip}{28pt}#2\strut}\par
}

% 发文机关署名
\newcommand{\signature}[1]{%
  \begingroup
  \gbt@layout@signature@fontSize
  \setlength{\baselineskip}{28pt}%
  \flushright #1\hspace{\gbt@layout@signature@rightPad}\endflushright
  \endgroup
}

% 成文日期
\newcommand{\signdate}[1]{%
  \begingroup
  \gbt@layout@signdate@fontSize
  \setlength{\baselineskip}{28pt}%
  \flushright #1\hspace{\gbt@layout@signdate@rightPad}\endflushright
  \endgroup
}

% ------------------ 落款（0.3 API，不盖章模式） ------------------
% \gbtsign{orgs={教育部,财政部}, date={2026年12月1日}}
% 按 GB/T 9704-2012 7.3.5.2：署名右空二字，日期首字比署名首字右移二字；
% 日期长于署名时，日期右空二字，署名右空相应增加。
\newif\ifgbt@sign@seal
\gbt@sign@sealfalse
\def\gbt@sign@orgs{}
\def\gbt@sign@org{}
\def\gbt@sign@date{}
\newdimen\gbt@sign@maxwidth
\newdimen\gbt@sign@datewidth
\newdimen\gbt@sign@sigstart
\newdimen\gbt@sign@datestart
\newdimen\gbt@sign@tmpwidth
\newdimen\gbt@sign@cell
\newdimen\gbt@sign@center
\newdimen\gbt@sign@sealwidth
\gbt@sign@sealwidth=40mm
\newcount\gbt@sign@count
\def\gbt@sign@a{}\def\gbt@sign@b{}\def\gbt@sign@c{}\def\gbt@sign@d{}\def\gbt@sign@e{}
\newdimen\gbt@sign@wa \newdimen\gbt@sign@wb \newdimen\gbt@sign@wc
\newdimen\gbt@sign@wd \newdimen\gbt@sign@we

\define@key{gbtsign}{seal-width}{\gbt@sign@sealwidth=#1}
\define@key{gbtsign}{orgs}{\def\gbt@sign@orgs{#1}}
\define@key{gbtsign}{org}{\def\gbt@sign@org{#1}}
\define@key{gbtsign}{date}{\def\gbt@sign@date{#1}}
\define@key{gbtsign}{seal}[true]{\csname gbt@sign@seal#1\endcsname}


\newcommand{\gbt@sign@place}[2]{\hspace*{#1}\makebox[0pt][c]{#2}}
\newcommand{\gbt@sign@sealed}{%
  \zihao{3}\fangsong
  \setlength{\baselineskip}{28pt}%
  \gbt@sign@count=\z@
  \def\gbt@sign@a{}\def\gbt@sign@b{}\def\gbt@sign@c{}\def\gbt@sign@d{}\def\gbt@sign@e{}%
  \ifx\gbt@sign@orgs\@empty
    \ifx\gbt@sign@org\@empty
      \ClassWarningNoLine{gbt9704}{gbtsign: empty org/orgs}%
    \else
      \edef\gbt@sign@a{\gbt@sign@org}\settowidth{\gbt@sign@wa}{\gbt@sign@org}\gbt@sign@count=\@ne
    \fi
  \else
    \@for\gbt@sign@item:=\gbt@sign@orgs\do{%
      \advance\gbt@sign@count\@ne
      \ifcase\gbt@sign@count
      \or \edef\gbt@sign@a{\gbt@sign@item}\settowidth{\gbt@sign@wa}{\gbt@sign@item}%
      \or \edef\gbt@sign@b{\gbt@sign@item}\settowidth{\gbt@sign@wb}{\gbt@sign@item}%
      \or \edef\gbt@sign@c{\gbt@sign@item}\settowidth{\gbt@sign@wc}{\gbt@sign@item}%
      \or \edef\gbt@sign@d{\gbt@sign@item}\settowidth{\gbt@sign@wd}{\gbt@sign@item}%
      \or \edef\gbt@sign@e{\gbt@sign@item}\settowidth{\gbt@sign@we}{\gbt@sign@item}%
      \else \ClassWarningNoLine{gbt9704}{gbtsign: more than 5 orgs; extra ignored}%
      \fi
    }%
  \fi
  \ifnum\gbt@sign@count=\z@
    \ClassWarningNoLine{gbt9704}{gbtsign: no signature orgs}%
  \else
    \gbt@sign@maxwidth=\gbt@sign@wa
    \ifdim\gbt@sign@wb>\gbt@sign@maxwidth \gbt@sign@maxwidth=\gbt@sign@wb\fi
    \ifdim\gbt@sign@wc>\gbt@sign@maxwidth \gbt@sign@maxwidth=\gbt@sign@wc\fi
    \ifdim\gbt@sign@wd>\gbt@sign@maxwidth \gbt@sign@maxwidth=\gbt@sign@wd\fi
    \ifdim\gbt@sign@we>\gbt@sign@maxwidth \gbt@sign@maxwidth=\gbt@sign@we\fi
    \settowidth{\gbt@sign@datewidth}{\gbt@sign@date}%
    \gbt@sign@datestart=\dimexpr\textwidth-4\ccwd-\gbt@sign@datewidth\relax
    \gbt@sign@center=\dimexpr\gbt@sign@datestart+0.5\gbt@sign@datewidth\relax
    \gbt@sign@cell=\gbt@sign@sealwidth
    \advance\gbt@sign@cell by 0.12\gbt@sign@sealwidth
    \ifdim\gbt@sign@maxwidth>\gbt@sign@sealwidth
      \gbt@sign@cell=\gbt@sign@maxwidth
      \advance\gbt@sign@cell by 0.12\gbt@sign@sealwidth
    \fi
    \ifdim3\gbt@sign@cell>\textwidth
      \ClassWarningNoLine{gbt9704}{gbtsign: 3 seals wider than textwidth; cell shrunk}%
      \gbt@sign@cell=\dimexpr\textwidth/3\relax
    \fi
    \par
    \ifnum\gbt@sign@count<4
      \noindent\hbox to \textwidth{%
        \ifnum\gbt@sign@count=1
          \gbt@sign@place{\gbt@sign@center}{\gbt@sign@a}%
        \else\ifnum\gbt@sign@count=2
          \gbt@sign@place{\dimexpr\gbt@sign@center-\gbt@sign@cell\relax}{\gbt@sign@a}%
          \gbt@sign@place{\gbt@sign@cell}{\gbt@sign@b}%
        \else
          \gbt@sign@place{\dimexpr\gbt@sign@center-2\gbt@sign@cell\relax}{\gbt@sign@a}%
          \gbt@sign@place{\gbt@sign@cell}{\gbt@sign@b}%
          \gbt@sign@place{\gbt@sign@cell}{\gbt@sign@c}%
        \fi\fi
        \hfil}\par
    \else
      \noindent\hbox to \textwidth{%
        \gbt@sign@place{\dimexpr\gbt@sign@center-2\gbt@sign@cell\relax}{\gbt@sign@a}%
        \gbt@sign@place{\gbt@sign@cell}{\gbt@sign@b}%
        \gbt@sign@place{\gbt@sign@cell}{\gbt@sign@c}%
        \hfil}\par
      \ifnum\gbt@sign@count=4
        \noindent\hbox to \textwidth{\gbt@sign@place{\gbt@sign@center}{\gbt@sign@d}\hfil}\par
      \else
        \noindent\hbox to \textwidth{%
          \gbt@sign@place{\dimexpr\gbt@sign@center-\gbt@sign@cell\relax}{\gbt@sign@d}%
          \gbt@sign@place{\gbt@sign@cell}{\gbt@sign@e}%
          \hfil}\par
      \fi
    \fi
    \noindent\hspace*{\gbt@sign@datestart}\gbt@sign@date\par
  \fi
}

\newcommand{\gbtsign}[1]{%
  \begingroup
  \def\gbt@sign@orgs{}%
  \def\gbt@sign@org{}%
  \def\gbt@sign@date{}%
  \gbt@sign@sealfalse
  \setkeys{gbtsign}{#1}%
  \ifgbt@sign@seal
    \gbt@sign@sealed
    \endgroup
  \else
  \zihao{3}\fangsong
  \setlength{\baselineskip}{28pt}%
  \settowidth{\gbt@sign@datewidth}{\gbt@sign@date}%
  \ifx\gbt@sign@orgs\@empty
    \ifx\gbt@sign@org\@empty
      \ClassWarningNoLine{gbt9704}{gbtsign: empty org/orgs}%
      \gbt@sign@maxwidth=0pt
    \else
      \settowidth{\gbt@sign@maxwidth}{\gbt@sign@org}%
    \fi
  \else
    \gbt@sign@maxwidth=0pt
    \@for\gbt@sign@item:=\gbt@sign@orgs\do{%
      \settowidth{\gbt@sign@tmpwidth}{\gbt@sign@item}%
      \ifdim\gbt@sign@tmpwidth>\gbt@sign@maxwidth
        \gbt@sign@maxwidth=\gbt@sign@tmpwidth
      \fi
    }%
  \fi
  \ifdim\gbt@sign@maxwidth<\gbt@sign@datewidth
    \gbt@sign@datestart=\dimexpr\textwidth-2\ccwd-\gbt@sign@datewidth\relax
    \gbt@sign@sigstart=\dimexpr\gbt@sign@datestart-2\ccwd\relax
  \else
    \gbt@sign@sigstart=\dimexpr\textwidth-2\ccwd-\gbt@sign@maxwidth\relax
    \gbt@sign@datestart=\dimexpr\gbt@sign@sigstart+2\ccwd\relax
  \fi
  \ifdim\gbt@sign@sigstart<0pt
    \ClassWarningNoLine{gbt9704}{gbtsign: signature block wider than textwidth; clamped}%
    \gbt@sign@sigstart=0pt
  \fi
  \par
  \ifx\gbt@sign@orgs\@empty
    \noindent\hspace*{\gbt@sign@sigstart}\gbt@sign@org\par
  \else
    \@for\gbt@sign@item:=\gbt@sign@orgs\do{%
      \noindent\hspace*{\gbt@sign@sigstart}\gbt@sign@item\par
    }%
  \fi
  \ifx\gbt@sign@date\@empty\else
    \noindent\hspace*{\gbt@sign@datestart}\gbt@sign@date\par
  \fi
  \endgroup
  \fi
}


% 附注
% 附注（GB/T 9704-2012 §7.3.6）：居左空二字，加圆括号
\newcommand{\notes}[1]{%
  \begingroup\zihao{3}\setlength{\baselineskip}{28pt}%
  \noindent\hspace{2\ccwd}（#1）\par\endgroup
}

% 版记分隔线
\newcommand{\seprule}{\noindent\rule{\textwidth}{1pt}\par}

% 抄送机关
\newcommand{\copyto}[1]{%
  \begingroup\zihao{4}\setlength{\baselineskip}{28pt}\noindent 抄送：#1\par\endgroup
}

% 印发机关和印发日期
\newcommand{\issueinfo}[2]{%
  \begingroup\zihao{4}\setlength{\baselineskip}{28pt}\noindent #1\hfill #2\par\endgroup
}

% ------------------ 版记（0.3 API，实验） ------------------
% \gbtbackmatter{copy-to={...}, printer={...}, print-date={...}}
% 首末粗线 0.35mm、中间细线 0.25mm；末条线尽量贴版心下边缘。
% 版记应在偶数页；当前只 warning，自动补空白页留给 0.3。
\def\gbt@back@main{}
\def\gbt@back@copy{}
\def\gbt@back@printer{}
\def\gbt@back@date{}
\newdimen\gbt@back@hang

\define@key{gbtback}{main-to}{\def\gbt@back@main{#1}}
\define@key{gbtback}{copy-to}{\def\gbt@back@copy{#1}}
\define@key{gbtback}{printer}{\def\gbt@back@printer{#1}}
\define@key{gbtback}{print-date}{\def\gbt@back@date{#1}}

\newcommand{\gbt@back@line}[2]{%
  \settowidth{\gbt@back@hang}{#1：}%
  \noindent\hspace*{1\ccwd}%
  \parbox[t]{\dimexpr\textwidth-2\ccwd\relax}{%
    \hangindent=\gbt@back@hang \hangafter=1
    #1：#2\par}\par
}

\newcommand{\gbtbackmatter}[1]{%
  \par
  \begingroup
  \def\gbt@back@main{}%
  \def\gbt@back@copy{}%
  \def\gbt@back@printer{}%
  \def\gbt@back@date{}%
  \setkeys{gbtback}{#1}%
  \ifodd\value{page}%
    \ClassWarningNoLine{gbt9704}{gbtbackmatter: page \thepage\space is odd; version should be on an even page}%
  \fi
  \zihao{4}\fangsong
  \setlength{\baselineskip}{20pt}%
  \vfill
  \noindent\rule{\textwidth}{0.35mm}\par
  \ifx\gbt@back@main\@empty\else \gbt@back@line{主送}{\gbt@back@main}\fi
  \ifx\gbt@back@copy\@empty\else \gbt@back@line{抄送}{\gbt@back@copy}\fi
  \noindent\rule{\textwidth}{0.25mm}\par
  \noindent\hspace*{1\ccwd}\gbt@back@printer\hfill
    \ifx\gbt@back@date\@empty\else\gbt@back@date 印发\fi
    \hspace*{1\ccwd}\par
  \noindent\rule{\textwidth}{0.35mm}\par
  \endgroup
}


% ------------------ 正文环境 ------------------
\newenvironment{gongwenbody}{%
  \zihao{3}
  \setlength{\baselineskip}{28pt}
  \setlength{\parindent}{2\ccwd}
  \setlength{\parskip}{0pt}
}{}

% ------------------ 辅助命令 ------------------
\newcommand{\setgongwenlinespread}{%
  \setlength{\baselineskip}{28pt}
}

% ------------------ 页码格式 ------------------
% GB/T 9704-2012 §7.5：4 号半角宋体阿拉伯数字，数字左右各放一条一字线；
% 一字线上距版心下边缘 7mm；单页码居右空一字，双页码居左空一字。
\newcommand{\gbt@pagefoot@num}{\gbt@layout@pageNumber@fontSize\songti\ —\ \thepage\ —}
\newcommand{\gbt@pagefoot}{%
  \makebox[\textwidth]{%
    \ifodd\value{page}%
      \hfill\gbt@pagefoot@num\hspace*{\gbt@layout@pageNumber@inset}%
    \else
      \hspace*{\gbt@layout@pageNumber@inset}\gbt@pagefoot@num\hfill
    \fi}%
}
% footskip 从版心下边缘量到页码基线：space_above(7mm) 再加"基线→一字线上缘"的偏移，
% 使一字线上缘恰在版心下边缘之下 7mm（§7.5）。
% 偏移量随底层不同：memoir 下实测 1.7pt，geometry+fancyhdr 下实测 11.2pt。
\setlength{\footskip}{\dimexpr\gbt@layout@pageNumber@spaceAbove + 11.2pt\relax}
% 页脚用 fancyhdr：内容宏内部按页的奇偶定位（§7.5 单页码居右空一字、
% 双页码居左空一字），因此单面（oneside）模式下也能满足国标。
\RequirePackage{fancyhdr}
\fancypagestyle{gongwen}{%
  \fancyhf{}%
  \fancyfoot[L]{\gbt@pagefoot}%
  \renewcommand{\headrulewidth}{0pt}%
  \renewcommand{\footrulewidth}{0pt}%
}
\pagestyle{gongwen}

\endinput
