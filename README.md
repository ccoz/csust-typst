# 长沙理工大学硕士学位论文 Typst 模板（csust-typst）

本模板严格复刻自长沙理工大学硕士学位论文 LaTeX 模板（`csust-thesis`，基于 THUThesis 7.6.0 + `csust-format.sty` 修改），从摘要部分开始，页面边距、行距、字体字号、页眉页脚、目录、图表、跨页续表、算法、GB/T 3102.11 数学符号、定理证明、GB/T 7714-2015 参考文献与中英文引用、致谢、研究成果等所有格式均与 LaTeX 模板实际编译输出严格一致。

## 环境要求

- **Typst**：`>= 0.14.0`（推荐 `0.15.1` 及以上，原生支持矢量 PDF 页面嵌入，无需转换图片）
- **零外部包依赖**：完全离线可编译，内置纯 Typst GB/T 7714-2015 顺序编码制 / 著者-出版年制参考文献引擎。

## 使用方法

### 编译命令

```bash
# 直接编译（默认使用 config.typ 中的 fontset，Linux/TeX Live 默认 fandol）
typst compile main.typ

# 实时预览编译
typst watch main.typ

# 指定跨平台字体方案（Windows / macOS / Ubuntu / Fandol）
typst compile --input fontset=windows main.typ
typst compile --input fontset=mac main.typ
typst compile --input fontset=fandol main.typ
```

### 目录结构（与 LaTeX 模板一一对应）

| Typst 路径 | 对应 LaTeX 路径 | 说明 |
| --- | --- | --- |
| `main.typ` | `thuthesis-example.tex` | 论文主文件，组织封面、摘要、目录、正文、参考文献、附录、致谢等 |
| `config.typ` | `thusetup.tex` | 论文标题、作者、导师、字体方案、引用样式等全局配置 |
| `csust-thesis.typ` | `thuthesis.cls` + `csust-format.sty` | 模板主入口与全局排版规则 |
| `lib/fonts.typ` | `thuthesis.cls` 字体配置 | 中文字号表（初号–八号）与跨平台 `fontset` 映射 |
| `lib/layout.typ` | `csust-format.sty` 页面与页眉页脚 | A4 边距、奇偶页页眉、页眉横线、罗马/阿拉伯页码、PDF 嵌入 |
| `lib/headings.typ` | `csust-format.sty` 标题与目录 | 各级标题格式、无编号章、目录、插图/附表清单 |
| `lib/floats.typ` | `booktabs` / `subcaption` / `threeparttable` / `longtable` / `algorithm` | 插图、分图、三线表、附注表、跨页续表、算法框 |
| `lib/math.typ` | `unicode-math` / `amsthm` / `siunitx` | GB/T 3102.11 数学样式、全角编号公式、对齐多行公式、12 类定理与证明 |
| `lib/bib.typ` | `thuthesis-numeric.bst` + `natbib` | 纯 Typst BibTeX 解析与 GB/T 7714-2015 参考文献/引用引擎 |
| `lib/utils.typ` | 摘要/致谢/成果/符号表/脚注 | 中英文摘要、符号对照表、致谢、研究成果列表、按页重置带圈脚注 |
| `data/*.typ` | `data/*.tex` | 论文各章节与前置/后置部分内容 |
| `data/fengmian.pdf`, `data/fub.pdf` | 同名文件 | 封面（4 页）与附录 B（1 页）PDF 原件 |
| `ref/refs.bib` | `ref/refs.bib` | BibTeX 参考文献数据库（直接复用，无需改格式） |

## 核心格式规范对照（已逐页与 XeLaTeX 输出校核）

- **页面设置**：A4，双面装订边距（上 `2.5cm`、下 `2.5cm`、内侧 `3cm`、外侧 `2.5cm`）。
- **正文与行距**：宋体（西文 Times New Roman / TeX Gyre Termes），小四号（`12pt`），1.5 倍行距（基线距精确 `30pt`，匹配 `\normalsize{12bp}{20bp}` × `\baselinestretch=1.5`），首行缩进 `2em`（含标题后首段）。
- **页眉与页脚**：
  - 封面（`fengmian.pdf`）：无页眉无页脚，页码正常递进（摘要从第 `V` 页开始）。
  - 前置部分（中英文摘要、目录）：无页眉、无横线，居中底部五号大写罗马数字页码（`V`, `VI`, `VII`, ...）。
  - 正文与后置部分：奇数逻辑页页眉为当前章标题（如“第 1 章 论文主要部分的写法”），偶数逻辑页页眉为“硕士学位论文”，宋体五号居中，下配 `0.75pt` 横线；页脚居中底部五号阿拉伯数字页码（从 `1` 起）。
- **各级标题**：
  - 章标题：黑体三号（`16pt`），居中加粗，编号与标题间 `1em`，章前自动换页。
  - 节标题：黑体四号（`14pt`），左对齐加粗。
  - 小节 / 小小节标题：黑体小四（`12pt`），左对齐加粗。
- **目录**：标题“目 录”黑体三号居中；章条目黑体常规 `12pt`（与当前 LaTeX 实际编译输出一致），节缩进 `1em`、小节缩进 `2em`（宋体 `12pt`），`4pt` 点线连接，页码右对齐；附录及后置部分仅显示章级条目。
- **图表与算法**：图题居下、表题居上，宋体五号（`10.5pt`），标号与题名间 `1em`；三线表采用 `1.5pt / 1.0pt / 1.5pt` 线宽与 `11pt` 表内字体；支持分图 `(a)`/`(b)`、表格附注、跨页自动“续表 X.Y”并重复表头、三线算法框。
- **数学符号（GB/T 3102.11—1993）**：XITS Math 字体；大写希腊字母自动斜体，有限增量 `$increment$` 正体 `∆`，倾斜 `⩽`/`⩾`，正体积分 `∫`/`∮`（OpenType `ss08`），正体偏微分 `∂`，居中省略号 `⋯`，罗马体 `Re`/`Im`；公式编号按章采用全角括号 `（3.1）`。
- **参考文献与引用**：严格复刻 `thuthesis-numeric.bst`，五号 `10.5pt`、`24pt` 行距、`3pt` 条目间距、`1cm` 悬挂缩进；支持 `super`（上标）、`inline`（行内）、`author-year`（著者-出版年）三种引用模式，自动压缩连续序号 `[1-34]` 与中英文混排 `等` / `et al.`，附录自动独立编号 `[A.1]`。
- **脚注**：按页重置的带圈数字 `①`–`⑩`，小五号 `9pt`，`0.4pt` 宽度 `30%` 分隔线，`13.5pt` 悬挂缩进。

## LaTeX ↔ Typst 常用语法对照表

| 功能 | LaTeX (`csust-thesis`) | Typst (`csust-typst`) |
| --- | --- | --- |
| 一级章 / 节 / 小节 | `\chapter{标题}` / `\section{标题}` / `\subsection{标题}` | `= 标题` / `== 标题` / `=== 标题` |
| 分区切换 | `\frontmatter` / `\mainmatter` / `\appendix` / `\backmatter` | `#frontmatter()` / `#mainmatter()` / `#start-appendix()` / `#backmatter()` |
| 嵌入整页 PDF | `\includepdf[pages=-]{data/fengmian.pdf}` | `#include-pdf("data/fengmian.pdf", pages: 4)` |
| 中英文摘要 | `\begin{abstract}...\end{abstract}` / `\begin{abstract*}` | `#abstract-zh(keywords: (...))[...]` / `#abstract-en(keywords: (...))[...]` |
| 目录 / 图表清单 | `\tableofcontents` / `\listoffigures` / `\listoftables` | `#thesis-outline()` / `#list-of-figures()` / `#list-of-tables()` |
| 插图与引用 | `\begin{figure}...\caption{...}\label{fig:a}\end{figure}` + `图~\ref{fig:a}` | `#figure(image(...), caption: [...]) <fig:a>` + `@fig:a` |
| 分图 | `\subcaptionbox{分图 A\label{fig:sub-a}}{...}` | `#subfig-figure(columns: (35%, 35%), subfigure(..., lbl: <fig:sub-a>), ...)` |
| 三线表 | `\begin{table}\caption{...}\begin{tabular}...\toprule...\midrule...\bottomrule` | `#figure(three-line-table(header: (...), ...), caption: [...]) <tab:a>` |
| 带附注表格 | `\begin{threeparttable}...\tnote{a}...\begin{tablenotes}` | `#three-part-table(caption: [...], header: (...), rows: (...), notes: (("a", [...]),))` |
| 跨页续表 | `\begin{longtable}...\endfirsthead...\endhead...\endfoot` | `#long-table(caption: [...], header: (...), rows: (...))` |
| 算法框 | `\begin{algorithm}\caption{...}\begin{algorithmic}...\REQUIRE...\STATE` | `#algorithm-block(title: [...])[#alg-require[...] #alg-line[...]]` |
| 编号公式与引用 | `\begin{equation}...\label{eq:a}\end{equation}` + `式\eqref{eq:a}` | `$ ... $ <eq:a>` + `式#eqref(<eq:a>)` 或 `式@eq:a` |
| 多行对齐编号公式 | `\begin{align} a &= b \\ &= c \end{align}` | `#align-equations(($a$, ($=$, $b$)), ([], ($=$, $c$)))` |
| 微分号 / 增量 / 粗斜体 | `\dif` / `\increment` / `\symbf{x}` / `\symbfsf{T}` | `dif` / `increment` / `symbf(x)` / `symbfsf(T)` |
| 量与单位 | `\SI{6.4e6}{m}` / `\SIrange{10}{20}{\degreeCelsius}` | `#SI[$6.4 times 10^6$][m]` / `#SIrange[10][20][°C]` |
| 定理与证明 | `\begin{theorem}[标题]...\end{theorem}` / `\begin{proof}...\end{proof}` | `#theorem(title: [标题])[...]` / `#proof[...]` |
| 参考文献引用 | `\cite{a}` / `\citet{a}` / `\citep{a}` / `\cite[42]{a}` / `\cite{a,b}` | `@a` 或 `#thucite("a")` / `#thucitet("a")` / `#thucitep("a")` / `#thucite("a", page: "42")` / `#thucite("a", "b")` |
| 切换引用风格 | `\thusetup{cite-style = super / inline / author-year}` | `#set-cite-style("super")` / `"inline"` / `"author-year"` |
| 输出参考文献 | `\bibliography{ref/refs}` | `#thesis-bibliography(bib-file: "ref/refs.bib")` |
| 脚注 | `\footnote{脚注内容}` | `#footnote[脚注内容]` |
| 致谢 / 研究成果 | `\begin{acknowledgements}` / `\begin{resume}\begin{achievements}` | `#acknowledgements[...]` / `#resume[#achievements(...)]` |
