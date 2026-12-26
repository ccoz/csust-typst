// csust-thesis.typ
// 长沙理工大学硕士学位论文 Typst 主模板
// 基于 THUThesis 7.6.0 + csust-format.sty 精确复刻，从摘要部分起与长沙理工大学论文格式规范完全一致

#import "lib/fonts.typ": font-size, resolve-fonts, sanhao, sihao, xiaosi, wuhao, xiaowu
#import "lib/layout.typ": (
  section-kind-state,
  is-appendix-state,
  thesis-fonts-state,
  thesis-config-state,
  render-page-header,
  render-page-footer,
  include-pdf,
  frontmatter,
  mainmatter,
  start-appendix,
  backmatter,
)
#import "lib/headings.typ": (
  thesis-heading-numbering,
  unnumbered-chapter,
  heading-show-rule,
  thesis-outline,
  list-of-figures,
  list-of-tables,
)
#import "lib/floats.typ": (
  figure-chapter-numbering,
  subfigure,
  subfig-figure,
  subfig-ref,
  three-line-table,
  tnote,
  three-part-table,
  long-table,
  alg-kw,
  alg-require,
  alg-ensure,
  alg-line,
  algorithm-block,
)
#import "lib/math.typ": (
  increment,
  uppi,
  symup,
  symbf,
  symbfsf,
  dif,
  uppartial,
  SI,
  si,
  SIrange,
  equation-chapter-numbering,
  eqref,
  align-eq,
  align-equations,
  assumption,
  definition,
  proposition,
  lemma,
  theorem,
  axiom,
  corollary,
  exercise,
  example,
  remark,
  problem,
  conjecture,
  proof,
)
#import "lib/bib.typ": (
  load-bibliography,
  set-cite-style,
  thucite,
  thucitet,
  thucitep,
  render-bibliography-entries,
  bib-scope-state,
)
#import "lib/utils.typ": (
  circled-numbering,
  abstract-zh,
  abstract-en,
  denotation,
  acknowledgements,
  resume,
  achievements,
  cs,
  code-inline,
  env,
  pkg,
  cls,
  file-name,
  TeX-logo,
)

// ======================== 参考文献章输出（对应 \bibliography{ref/refs}） ========================
#let thesis-bibliography(title: [参考文献], bib-file: none) = {
  unnumbered-chapter(title, outlined: true)
  render-bibliography-entries(scope: "main", baseline-skip: 24pt, item-gap: 3pt)
  // 若传入 bib-file，额外挂载隐藏的原生 bibliography 使 Typst 原生 @key 语法不报错
  if bib-file != none {
    let resolved = if type(bib-file) == str and not bib-file.starts-with("/") { "/" + bib-file } else { bib-file }
    show bibliography: none
    bibliography(resolved)
  }
}

// 附录内独立参考文献（对应附录中的 \printbibliography，标号如 [A.1]）
#let appendix-bibliography(title: [参考文献]) = {
  context {
    let scope = bib-scope-state.get()
    heading(level: 2, numbering: none, outlined: false)[#title]
    render-bibliography-entries(scope: scope, baseline-skip: 24pt, item-gap: 3pt)
  }
}

// ======================== 主模板包装函数 ========================
#let csust-thesis(
  config: (:),
  bib-content: none,
  body,
) = {
  let fontset = config.at("fontset", default: "auto")
  let math-font = config.at("math-font", default: "xits")
  let cite-style = config.at("cite-style", default: "super")
  let even-header = config.at("even-header", default: "硕士学位论文")
  let fonts = resolve-fonts(fontset: fontset, math-font: math-font)

  // PDF 文档元数据（对应 thuthesis.cls hyperref 设置）
  set document(
    title: config.at("title", default: ""),
    author: config.at("author", default: ""),
    keywords: config.at("keywords", default: ()),
  )

  // 写入全局运行时字体与配置状态
  thesis-fonts-state.update(fonts)
  thesis-config-state.update(config)
  set-cite-style(cite-style)
  if bib-content != none {
    load-bibliography(bib-content)
  }

  // ---------------- 1. 页面设置（对应 csust-format.sty 第 1 节 + twoside） ----------------
  // A4 纸，上 2.5cm，下 2.5cm，内侧(装订侧/奇数页左) 3cm，外侧(奇数页右) 2.5cm
  // headsep = 10pt，footskip = 1.2cm（footer 位于底边距下 1.2cm 处，即距纸底约 1.3cm）
  set page(
    paper: "a4",
    margin: (
      top: 2.5cm,
      bottom: 2.5cm,
      inside: 3cm,
      outside: 2.5cm,
    ),
    header-ascent: 10pt,
    footer-descent: 1.2cm - 8.4pt,
    header: render-page-header(even-header: even-header),
    footer: render-page-footer(),
    // 每页自动重置脚注计数器（对应 footmisc 的 perpage 选项）
    background: context {
      counter(footnote).update(0)
    },
  )

  // ---------------- 2. 正文字体与 1.5 倍行距（对应 csust-format.sty 第 2 节） ----------------
  // 实测 LaTeX：小四号 12pt，基线距 = 20bp * 1.5 = 30.00pt，段间距 = 0pt（基线距 30pt），首行缩进 2em (24pt)
  // top-edge: 0.8em, bottom-edge: -0.2em 令行框严格等于 1em，使 leading = 30pt - 12pt 精确对应 TeX baselineskip=30pt
  set text(
    font: fonts.songti,
    size: font-size.xiaosi,
    weight: fonts.song-weight,
    lang: "zh",
    region: "CN",
    top-edge: 0.8em,
    bottom-edge: -0.2em,
  )

  set par(
    leading: 30pt - 12pt,
    spacing: 30pt - 12pt,
    first-line-indent: (amount: 2em, all: true),
    justify: true,
    linebreaks: "optimized",
  )

  // 上标字号统一为 0.75em（12pt 正文下精确等于 9pt，匹配 LaTeX 引用上标与脚注上标）
  set super(size: 0.75em, typographic: false)

  // Windows 下 SimSun/SimHei 缺少原生粗体字重，按 thuthesis.cls 的 AutoFakeBold=3 启用轻微描边伪粗体
  show strong: it => {
    if fonts.is-windows {
      set text(stroke: 0.028em + black)
      it
    } else {
      it
    }
  }

  // 等宽原始文本（对应 \verb|...|）
  show raw: set text(font: fonts.mono, size: 12.95pt)

  // ---------------- 3. 各级标题（对应 csust-format.sty 第 4 节） ----------------
  set heading(numbering: thesis-heading-numbering)
  show heading: heading-show-rule

  // ---------------- 4. 列表环境（对应 thuthesis.cls \setlist{nosep}） ----------------
  // 无额外段前段后间距，保持 30pt 行距，项目符号 • 与编号 1. 精确对齐
  set list(
    marker: [•],
    indent: 19.7pt,
    body-indent: 6pt,
    spacing: 30pt - 12pt,
    tight: true,
  )
  set enum(
    numbering: "1.",
    indent: 14.9pt,
    body-indent: 6pt,
    spacing: 30pt - 12pt,
    tight: true,
  )
  show list: set par(first-line-indent: 0pt)
  show enum: set par(first-line-indent: 0pt)

  // ---------------- 5. 脚注（对应 thuthesis.cls 第 1575–1625 行） ----------------
  // 带圈数字 ①–⑩，按页重置；分隔线 0.4pt、宽 0.3*textwidth；脚注正文小五号 9pt，悬挂缩进 13.5pt
  set footnote(numbering: circled-numbering)
  set footnote.entry(
    separator: line(length: 30%, stroke: 0.4pt + black),
    clearance: 10pt,
    gap: 4.5pt,
    indent: 0pt,
  )
  show footnote.entry: it => {
    let loc = it.note.location()
    let num = numbering(it.note.numbering, ..counter(footnote).at(loc))
    set text(
      font: fonts.songti,
      size: font-size.xiaowu,
      weight: fonts.song-weight,
      top-edge: 0.8em,
      bottom-edge: -0.2em,
    )
    set par(
      first-line-indent: 0pt,
      leading: 13.6pt - 9pt,
      spacing: 13.6pt - 9pt,
      justify: true,
    )
    grid(
      columns: (13.5pt, 1fr),
      column-gutter: 0pt,
      align: (left + top, left + top),
      [#num],
      it.note.body,
    )
  }

  // ---------------- 6. 图表与标题（对应 csust-format.sty 第 7 节） ----------------
  // 图标题在图下方、表标题在表上方；五号 10.5pt 宋体；图序与图题间隔 \quad (1em)；间距 6pt
  // 默认 placement: none（不跨章标题上浮），表内字体统一 11pt 宋体
  set figure(gap: 6pt, placement: none)
  show table: set text(
    font: fonts.songti,
    size: 11pt,
    weight: fonts.song-weight,
    top-edge: 0.8em,
    bottom-edge: -0.2em,
  )
  show table: set par(first-line-indent: 0pt, leading: 12pt, spacing: 0pt)
  show figure.where(kind: image): set figure(
    supplement: [图],
    numbering: figure-chapter-numbering,
  )
  show figure.where(kind: table): set figure(
    supplement: [表],
    numbering: figure-chapter-numbering,
    gap: 10pt,
  )
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: "algorithm"): set figure(
    supplement: [算法],
    numbering: figure-chapter-numbering,
  )

  show figure.caption: it => {
    set text(
      font: fonts.songti,
      size: font-size.wuhao,
      weight: fonts.song-weight,
      top-edge: 0.8em,
      bottom-edge: -0.2em,
    )
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 0pt)
    if it.supplement != none {
      [#it.supplement #context it.counter.display(it.numbering)#h(1em)#it.body]
    } else {
      it.body
    }
  }

  // 交叉引用：支持分图、普通图表与公式
  show ref: it => {
    let el = it.element
    if el == none {
      return it
    }
    if el.func() == metadata {
      let val = el.value
      if type(val) == dictionary and val.at("kind", default: "") == "subfig" {
        return link(el.location(), [图 #val.text])
      }
      if type(val) == dictionary and val.at("kind", default: "") == "eq" {
        return eqref(it.target)
      }
    }
    if el.func() == math.equation {
      return eqref(it.target)
    }
    it
  }

  // 原生 @bibkey 引用接入 GB/T 7714-2015 引擎
  show cite: it => {
    let mode = if it.form == "prose" { "citet" } else { "cite" }
    if mode == "citet" {
      thucitet(it.key, page: it.supplement)
    } else {
      thucite(it.key, page: it.supplement)
    }
  }

  // ---------------- 7. 数学排版（GB/T 3102.11—1993，对应 thuthesis.cls + XITS Math） ----------------
  show math.equation: set text(font: fonts.math)
  set math.equation(numbering: equation-chapter-numbering, number-align: right + horizon)
  show math.equation.where(block: true): set block(above: 8pt, below: 8pt)

  // GB/T 3102.11 符号自动转换：
  // 1) 大写希腊字母默认斜体（有限增量请使用 increment，其码位 U+2206 不受影响）
  // 2) <= / >= 使用倾斜字形 ⩽ / ⩾
  // 3) 积分号使用 XITS Math Stylistic Set 8（正体）
  // 4) 偏微分符号 ∂ 使用正体
  // 5) 数学省略号居中（⋯）
  // 6) 实部 Re 与虚部 Im 使用罗马体
  show math.equation: it => {
    show regex("[ΓΔΘΛΞΠΣΥΦΨΩ]"): math.italic
    show sym.lt.eq: sym.lt.eq.slant
    show sym.gt.eq: sym.gt.eq.slant
    show sym.integral: set text(stylistic-set: 8)
    show sym.integral.double: set text(stylistic-set: 8)
    show sym.integral.triple: set text(stylistic-set: 8)
    show sym.integral.cont: set text(stylistic-set: 8)
    show sym.integral.surf: set text(stylistic-set: 8)
    show sym.integral.vol: set text(stylistic-set: 8)
    show sym.partial: math.upright
    show sym.dots.h: sym.dots.h.c
    show sym.Re: math.op("Re")
    show sym.Im: math.op("Im")
    it
  }

  body
}
