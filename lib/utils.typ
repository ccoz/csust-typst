// lib/utils.typ
// 长沙理工大学硕士学位论文 Typst 模板 — 摘要、符号表、致谢、研究成果、脚注及排版辅助命令
// 严格对应 csust-format.sty 第 5 节及 thuthesis.cls 相应环境

#import "fonts.typ": font-size
#import "layout.typ": thesis-fonts-state, section-kind-state
#import "headings.typ": unnumbered-chapter

// ======================== 带圈数字（用于按页重置的脚注，对应 \thu@circled） ========================
#let circled-numbering(n) = {
  let symbols = ("①", "②", "③", "④", "⑤", "⑥", "⑦", "⑧", "⑨", "⑩")
  if n >= 1 and n <= symbols.len() {
    symbols.at(n - 1)
  } else {
    "(" + str(n) + ")"
  }
}

// ======================== 中文摘要（对应 \begin{abstract}） ========================
// 实测 LaTeX 第 5 页：
// - 标题：“摘\quad 要”，黑体三号 (16pt) 居中加粗
// - 正文：宋体小四 (12pt)，30pt 行距，首行缩进 2em
// - 关键词：空一行（60pt 基线距），顶格不缩进，“关键词：”使用黑体常规 12pt（\textsf），各词以全角分号“；”分隔
#let abstract-zh(keywords: (), body) = {
  unnumbered-chapter([摘#h(1em)要], outlined: true)
  body
  v(30pt)
  context {
    let fonts = thesis-fonts-state.get()
    par(first-line-indent: 0pt)[
      #text(font: fonts.heiti, size: font-size.xiaosi, weight: 400)[关键词：]#keywords.join("；")
    ]
  }
}

// ======================== 英文摘要（对应 \begin{abstract*}） ========================
// 实测 LaTeX 第 6 页：
// - 标题：“ABSTRACT”，无衬线粗体三号 (16pt) 居中加粗
// - 正文：Times New Roman / TeX Gyre Termes 小四 (12pt)，30pt 行距，首行缩进 2em (24pt)
// - 关键词：空一行，顶格不缩进，“Keywords:” 衬线粗体 12pt（\textbf），各词以 "; " 分隔
#let abstract-en(keywords: (), body) = {
  unnumbered-chapter([ABSTRACT], outlined: true, en: true)
  context {
    let fonts = thesis-fonts-state.get()
    set text(font: fonts.english-serif, lang: "en", size: font-size.xiaosi, weight: 400)
    body
    v(30pt)
    par(first-line-indent: 0pt)[
      #text(weight: "bold")[Keywords:] #keywords.join("; ")
    ]
  }
}

// ======================== 符号和缩略语说明（对应 \begin{denotation}[labelwidth]） ========================
#let denotation(label-width: 2.5cm, title: [符号和缩略语说明], items: ()) = {
  unnumbered-chapter(title, outlined: true)
  context {
    set par(first-line-indent: 0pt)
    for (idx, item) in items.enumerate() {
      let (sym-col, desc-col) = item
      block(
        above: if idx == 0 { 0pt } else { 18pt },
        below: 0pt,
        grid(
          columns: (label-width, 1fr),
          column-gutter: 0.5cm,
          align: (left + top, left + top),
          sym-col,
          desc-col,
        ),
      )
    }
  }
}

// ======================== 致谢（对应 \begin{acknowledgements}） ========================
#let acknowledgements(title: [致#h(1em)谢], body) = {
  unnumbered-chapter(title, outlined: true)
  body
}

// ======================== 攻读学位期间主要研究成果（对应 \begin{resume} + \begin{achievements}） ========================
// 实测 LaTeX 第 25 页：
// - 章标题：“附录 A 攻读学位期间主要研究成果”，黑体三号 (16pt) 居中加粗
// - 小节标题（使用 `=== 学术论文`）：黑体常规四号 (14pt)，左对齐，末尾自动加全角冒号“：”
// - 成果条目列表（achievements）：小四 12pt，条目内行距 24pt，条目间距 6pt（跨条目基线 30pt），
//   悬挂缩进 1cm，编号 [1], [2], ... 跨 achievements 块连续递增！
#let _achievements-counter = counter("csust-achievements")

#let resume(title: [附录 A 攻读学位期间主要研究成果], body) = {
  _achievements-counter.update(0)
  unnumbered-chapter(title, outlined: true)
  body
}

#let achievements(..items) = {
  context {
    let fonts = thesis-fonts-state.get()
    set text(
      font: fonts.songti,
      size: font-size.xiaosi,
      weight: fonts.song-weight,
      top-edge: 0.8em,
      bottom-edge: -0.2em,
    )
    set par(
      first-line-indent: 0pt,
      leading: 24pt - 12pt,
      spacing: 24pt - 12pt,
      justify: true,
    )

    for (idx, item) in items.pos().enumerate() {
      _achievements-counter.step()
      context {
        let n = _achievements-counter.get().at(0)
        // 条目内基线距 24pt（leading=12pt），条目间基线距 30pt（12pt + 6pt = 18pt）
        block(
          above: if idx == 0 { 0pt } else { 18pt },
          below: 0pt,
          grid(
            columns: (1cm, 1fr),
            column-gutter: 0pt,
            align: (left + top, left + top),
            [\[#n\]],
            item,
          ),
        )
      }
    }
  }
}

// ======================== 文档撰写辅助语义命令（对应 thuthesis.cls 第 4220–4225 行） ========================
#let cs(name) = context {
  let fonts = thesis-fonts-state.get()
  text(font: fonts.mono, size: 12.95pt)[\\#name]
}
#let code-inline(txt) = context {
  let fonts = thesis-fonts-state.get()
  text(font: fonts.mono, size: 12.95pt)[#txt]
}
#let env(name) = context {
  let fonts = thesis-fonts-state.get()
  text(font: fonts.heiti, weight: 400)[#name]
}
#let pkg(name) = context {
  let fonts = thesis-fonts-state.get()
  text(font: fonts.heiti, weight: 400)[#name]
}
#let cls(name) = context {
  let fonts = thesis-fonts-state.get()
  text(font: fonts.heiti, weight: 400)[#name]
}
#let file-name(name) = [#name]
// 经典 TeX 标志（对应 \TeX{}）
#let TeX-logo = [T#h(-0.16em)#box(baseline: 0.22em)[E]#h(-0.12em)X]
