// lib/floats.typ
// 长沙理工大学硕士学位论文 Typst 模板 — 插图、分图、三线表、附注表、跨页续表、算法
// 严格对应 csust-format.sty 第 7 节及 thuthesis.cls 第 1670–1870、4120–4160 行

#import "fonts.typ": font-size
#import "layout.typ": is-appendix-state, thesis-fonts-state

// ======================== 图表与算法按章编号 ========================
#let _chapter-prefix-at(loc) = {
  let ch = counter(heading).at(loc)
  let in-app = is-appendix-state.at(loc)
  if ch.len() > 0 and ch.at(0) > 0 {
    if in-app { numbering("A", ch.at(0)) + "." } else { str(ch.at(0)) + "." }
  } else {
    ""
  }
}

// 自定义 figure 编号函数（用于 figure.where(kind: image/table)）
#let figure-chapter-numbering(n) = {
  let loc = here()
  _chapter-prefix-at(loc) + str(n)
}

// ======================== 分图支持（对应 subcaptionbox） ========================
// 在 thuthesis-example.pdf 第 13 页实测：
// - 分图标题：11pt 宋体，格式 "(a) 分图 A"，居中位于分图下方 6pt
// - 主图标题：10.5pt 五号宋体，格式 "图 2.2\quad 多个分图的示例"，位于分图下方
// - 支持引用分图：如 @fig:subfig-a 自动显示为 "图 2.2(a)"
#let _subfig-counter = counter("csust-subfig")

#let subfigure(body, caption: none, lbl: none, width: auto) = {
  _subfig-counter.step()
  context {
    let fonts = thesis-fonts-state.get()
    let sub-idx = _subfig-counter.get().at(0)
    let sub-letter = "(" + numbering("a", sub-idx) + ")"
    // Typst 在执行 figure 内部之前已递增 figure 计数器，故此处直接读取当前值
    let main-fig-num = counter(figure.where(kind: image)).get().at(0)
    let ch-pre = _chapter-prefix-at(here())
    let full-ref = ch-pre + str(main-fig-num) + sub-letter

    box(width: width, {
      if lbl != none {
        [#metadata((kind: "subfig", text: full-ref)) #lbl]
      }
      align(center, {
        body
        if caption != none {
          v(8pt, weak: true)
          text(
            font: fonts.songti,
            size: 11pt,
            weight: fonts.song-weight,
            top-edge: 0.8em,
            bottom-edge: -0.2em,
          )[#sub-letter #caption]
        }
      })
    })
  }
}

// 组合多个分图为一个主 figure
// columns 可传整数（如 2）或相对宽度数组（如 (35%, 35%)，对应 LaTeX 的 width=0.35\linewidth）
#let subfig-figure(
  ..items,
  columns: auto,
  column-gutter: 6pt,
  row-gutter: 10pt,
  caption: none,
  placement: none,
) = {
  let subs = items.pos()
  let cols = if columns == auto { subs.len() } else { columns }
  _subfig-counter.update(0)
  figure(
    placement: placement,
    kind: image,
    supplement: [图],
    caption: caption,
    block(width: 100%, align(center, grid(
      columns: cols,
      column-gutter: column-gutter,
      row-gutter: row-gutter,
      align: bottom + center,
      ..subs,
    ))),
  )
}

// 便捷引用函数（支持普通图、分图、表、算法）
// 也可以直接使用 Typst 原生 @fig:example、@tab:three-line
#let subfig-ref(lbl) = context {
  let matches = query(lbl)
  if matches.len() > 0 and matches.first().func() == metadata {
    let val = matches.first().value
    if type(val) == dictionary and val.at("kind", default: "") == "subfig" {
      link(matches.first().location(), [图 #val.text])
    } else {
      ref(lbl)
    }
  } else {
    ref(lbl)
  }
}

// ======================== 三线表（对应 booktabs） ========================
// 实测 LaTeX thuthesis-example.pdf 第 13–15 页：
// - 表内字体：11pt 宋体，行基线间距 ~30.46pt（单元格上下 inset 约 8.5pt）
// - 顶线 (toprule)：1.5pt
// - 栏目线 (midrule)：1.0pt
// - 底线 (bottomrule)：1.5pt
// - 表题在表上方，五号 10.5pt 宋体，表序与表题间隔 1em (\quad)，表题与顶线间距 ~12pt
// 直接返回原生 table(...)，从而使 #figure(three-line-table(...)) 自动识别为 kind: table 并将表题置于上方！
#let three-line-table(
  columns: auto,
  align: center + horizon,
  header: (),
  ..rows,
) = {
  let col-spec = if columns == auto { header.len() } else { columns }
  table(
    columns: col-spec,
    align: align,
    stroke: none,
    inset: (x: 6pt, y: 9.5pt),
    table.hline(stroke: 1.5pt + black),
    table.header(
      ..header,
      table.hline(stroke: 1.0pt + black),
    ),
    ..rows.pos().flatten(),
    table.hline(stroke: 1.5pt + black),
  )
}

// ======================== 带附注的表格（对应 threeparttable） ========================
// 实测 LaTeX 第 15 页：
// - 表格内使用 tnote("a") 渲染上标字母（7.7pt）
// - 表底线下紧跟附注区，宽度与表格本体一致，字号五号 10.5pt，行基线 ~20.5pt，上标字母悬挂对齐
#let tnote(mark) = super(size: 7.7pt)[#mark]

#let three-part-table(
  caption: none,
  columns: auto,
  align: center + horizon,
  header: (),
  rows: (),
  notes: (),
  placement: none,
) = {
  figure(
    placement: placement,
    kind: table,
    supplement: [表],
    caption: caption,
    context {
      let fonts = thesis-fonts-state.get()
      let tbl = three-line-table(columns: columns, align: align, header: header, ..rows)
      let tbl-size = measure(tbl)
      box(width: tbl-size.width, {
        set block(spacing: 0pt)
        tbl
        if notes.len() > 0 {
          v(6pt)
          set text(
            font: fonts.songti,
            size: font-size.wuhao,
            weight: fonts.song-weight,
            top-edge: 0.8em,
            bottom-edge: -0.2em,
          )
          set par(
            first-line-indent: 0pt,
            leading: 20.5pt - 10.5pt,
            spacing: 20.5pt - 10.5pt,
            justify: true,
          )
          for (idx, item) in notes.enumerate() {
            let (lbl, txt) = item
            block(
              above: if idx == 0 { 0pt } else { 8pt },
              below: 0pt,
              grid(
                columns: (0.75em, 1fr),
                column-gutter: 0pt,
                align: (left + top, left + top),
                [#super(size: 7pt)[#lbl]],
                txt,
              ),
            )
          }
        }
      })
    },
  )
}

// ======================== 跨页长表格（对应 longtable，自动续表标题 + 重复表头） ========================
// 实测 LaTeX 第 13–14 页：
// - 首页标题：“表 2.3\quad 跨页长表格的表题”
// - 跨页后的续页标题：“续表 2.3\quad 跨页长表格的表题”，且每页自动重复表头与 1.5pt 顶线 / 1.0pt 栏目线 / 1.5pt 底线！
// - 实现原理：利用 Typst table.header(repeat: true) 与 table.footer(repeat: true) + 状态追踪表首页页码：
//   在 table.header 内通过 context 判断当前页是否等于长表起始页，首页输出“表 X.Y”，续页自动输出“续表 X.Y”！
#let _longtable-counter = counter("csust-longtable-id")

#let long-table(
  caption: none,
  columns: auto,
  align: center + horizon,
  header: (),
  rows: (),
  lbl: none,
) = {
  _longtable-counter.step()
  // 使用可跨页的 figure(breakable: true)，并关闭自带 caption，把表题放入可重复 table.header 中
  show figure.where(kind: table): set block(breakable: true)
  figure(
    kind: table,
    supplement: [表],
    caption: none,
    outlined: false,
    context {
      let fonts = thesis-fonts-state.get()
      let lt-id = _longtable-counter.get().at(0)
      let start-lbl = label("csust-lt-start-" + str(lt-id))
      let ch-pre = _chapter-prefix-at(here())
      let tbl-num = counter(figure.where(kind: table)).get().at(0)
      let num-str = ch-pre + str(tbl-num)
      let col-count = if type(columns) == int { columns } else if type(columns) == array { columns.len() } else { header.len() }
      let col-spec = if columns == auto { header.len() } else { columns }

      // 记录起始页位置标记
      [#metadata(lt-id) #start-lbl]

      set text(
        font: fonts.songti,
        size: 11pt,
        weight: fonts.song-weight,
        top-edge: 0.8em,
        bottom-edge: -0.2em,
      )
      set par(first-line-indent: 0pt, leading: 12pt, spacing: 0pt)

      table(
        columns: col-spec,
        align: align,
        stroke: none,
        inset: (x: 6pt, y: 9.5pt),
        table.header(
          repeat: true,
          table.cell(
            colspan: col-count,
            inset: (x: 0pt, top: 0pt, bottom: 10pt),
            align: center,
            context {
              let starts = query(start-lbl)
              let start-page = if starts.len() > 0 { starts.first().location().page() } else { here().page() }
              let is-cont = here().page() > start-page
              set text(
                font: fonts.songti,
                size: font-size.wuhao,
                weight: fonts.song-weight,
              )
              if is-cont {
                [续表 #num-str#h(1em)#caption]
              } else {
                [表 #num-str#h(1em)#caption]
              }
            },
          ),
          table.hline(stroke: 1.5pt + black),
          ..header,
          table.hline(stroke: 1.0pt + black),
        ),
        ..rows.flatten(),
        table.footer(
          repeat: true,
          table.hline(stroke: 1.5pt + black),
        ),
      )
    },
  )
}

// ======================== 算法环境（对应 algorithm + algorithmic） ========================
// 实测 LaTeX 第 14 页：
// - 三条通栏横线：顶线 0.8pt，标题下线 0.4pt，底线 0.4pt
// - 标题行：左对齐，12pt，“算法 2.1” 宋体加粗 + 空格 + 算法名（12pt 常规）
// - 算法主体：五号 10.5pt，行基线 18.9pt（即 leading = 8.4pt），输入/输出顶格加粗，其余主体缩进 10.5pt，每层嵌套额外缩进 12pt
#let alg-kw(word) = text(weight: "bold")[#word]

#let alg-require(body) = block(above: 0pt, below: 8.4pt, inset: (left: 0pt))[#text(weight: "bold")[输入：]#body]
#let alg-ensure(body) = block(above: 0pt, below: 8.4pt, inset: (left: 0pt))[#text(weight: "bold")[输出：]#body]
#let alg-line(indent: 0, body) = block(
  above: 0pt,
  below: 8.4pt,
  inset: (left: 10.5pt + indent * 12pt),
  body,
)

#let algorithm-block(
  title: none,
  body,
  placement: none,
) = {
  figure(
    placement: placement,
    kind: "algorithm",
    supplement: [算法],
    caption: none,
    outlined: false,
    context {
      let fonts = thesis-fonts-state.get()
      let ch-pre = _chapter-prefix-at(here())
      let alg-num = counter(figure.where(kind: "algorithm")).get().at(0)
      let num-str = ch-pre + str(alg-num)

      block(width: 100%, above: 12pt, below: 12pt, {
        set block(spacing: 0pt)
        line(length: 100%, stroke: 0.8pt + black)
        v(3pt)
        align(left, {
          set text(
            font: fonts.songti,
            size: font-size.xiaosi,
            weight: fonts.song-weight,
            top-edge: 0.8em,
            bottom-edge: -0.2em,
          )
          set par(first-line-indent: 0pt, leading: 6pt, spacing: 0pt)
          [#text(weight: "bold")[算法 #num-str] #title]
        })
        v(3pt)
        line(length: 100%, stroke: 0.4pt + black)
        v(5pt)
        align(left, {
          set text(
            font: fonts.songti,
            size: font-size.wuhao,
            weight: fonts.song-weight,
            top-edge: 0.8em,
            bottom-edge: -0.2em,
          )
          set par(first-line-indent: 0pt, leading: 18.9pt - 10.5pt, spacing: 0pt)
          body
        })
        v(-3pt)
        line(length: 100%, stroke: 0.4pt + black)
      })
    },
  )
}
