// lib/math.typ
// 长沙理工大学硕士学位论文 Typst 模板 — GB/T 3102.11 数学排版、公式编号、单位与定理环境
// 严格对应 thuthesis.cls 第 985–1460、1630–1670、4030–4120 行

#import "fonts.typ": font-size
#import "layout.typ": is-appendix-state, thesis-fonts-state

// ======================== GB/T 3102.11 数学辅助符号 ========================
// 有限增量符号（正体 ∆ U+2206，对应 \increment，不受斜体大写希腊字母规则影响）
#let increment = math.class("normal", text(style: "normal", "\u{2206}"))
// 正体数学常数（对应 \uppi, \symup{i}, \symup{e}）
#let uppi = math.upright(sym.pi)
#let symup(x) = math.upright(x)
// 粗斜体向量/矩阵/张量（对应 \symbf, \symbfsf）
#let symbf(x) = math.bold(math.italic(x))
#let symbfsf(x) = math.bold(math.sans(math.italic(x)))
// 正体微分号（对应 thusetup.tex 中的 \dif）
#let dif = $thin upright(d)$
// 偏微分正体（用于显式调用，全局规则亦自动将 partial 转为正体）
#let uppartial = math.class("normal", text(style: "normal", "\u{2202}"))

// ======================== siunitx 风格量与单位宏 ========================
// 对应 \SI{6.4e6}{m}, \SI{9}{\micro\meter}, \si{kg.m.s^{-1}}, \SIrange{10}{20}{\degreeCelsius}
#let SI(val, unit) = [#val#h(0.167em)#unit]
#let si(unit) = [#unit]
#let SIrange(a, b, unit) = [#a#h(0.167em)#unit～#b#h(0.167em)#unit]

// ======================== 公式按章编号与全角括号引用 ========================
// 实测 LaTeX 第 17 页：
// - 行间公式右对齐编号：全角括号 “（3.1）”、“（3.2）”、“（3.3）”、“（3.4）”
// - \eqref{eq:example} -> “（3.1）”
#let equation-chapter-numbering(n) = {
  let loc = here()
  let fonts = thesis-fonts-state.get()
  let ch = counter(heading).at(loc)
  let in-app = is-appendix-state.at(loc)
  let pre = if ch.len() > 0 and ch.at(0) > 0 {
    if in-app { numbering("A", ch.at(0)) + "." } else { str(ch.at(0)) + "." }
  } else {
    ""
  }
  if "songti" in fonts {
    text(font: fonts.songti, size: font-size.xiaosi, weight: fonts.song-weight)[（#pre#n）]
  } else {
    [（#pre#n）]
  }
}

// 对应 LaTeX \eqref{...}：返回全角括号编号 “（3.1）” 并带超链接
#let eqref(lbl) = context {
  let matches = query(lbl)
  if matches.len() > 0 {
    let target = matches.first()
    let loc = target.location()
    let ch = counter(heading).at(loc)
    let in-app = is-appendix-state.at(loc)
    let pre = if ch.len() > 0 and ch.at(0) > 0 {
      if in-app { numbering("A", ch.at(0)) + "." } else { str(ch.at(0)) + "." }
    } else {
      ""
    }
    let eq-n = counter(math.equation).at(loc).at(0)
    link(loc, [（#pre#eq-n）])
  } else {
    [（?）]
  }
}

// 多行对齐公式每行独立编号（对应 LaTeX \begin{align} ... \\ ... \end{align}）
// 用法：#align-eq(($a &= b + c + d + e$, <eq:a>), ($&= f + g$, none))
// 也支持直接传入不带 label 的数组元素：$a &= b$
#let align-eq(..lines) = {
  let items = lines.pos()
  // 使用 grid 精确对齐“=”并使每行拥有独立公式编号，间距贴合 LaTeX align 环境
  block(width: 100%, above: 8pt, below: 8pt, {
    for (idx, item) in items.enumerate() {
      let (eq-body, lbl) = if type(item) == array {
        (item.at(0), item.at(1, default: none))
      } else {
        (item, none)
      }
      block(above: if idx == 0 { 0pt } else { 8pt }, below: 0pt, {
        if lbl != none {
          [#math.equation(block: true, numbering: equation-chapter-numbering, eq-body) #lbl]
        } else {
          math.equation(block: true, numbering: equation-chapter-numbering, eq-body)
        }
      })
    }
  })
}

// 专门的左对齐多行编号 align（确保多行“=”垂直对齐）：
// 传入 (lhs, rhs) 或 (lhs, rhs, label) 元组列表
#let align-equations(..rows) = {
  let items = rows.pos()
  context {
    let fonts = thesis-fonts-state.get()
    // 测量每行左侧与右侧最大宽度，使整个公式块居中且等号严格垂直对齐
    let parsed = items.map(it => {
      let lhs = it.at(0)
      let rhs-pair = it.at(1)
      let op-sym = rhs-pair.at(0, default: [])
      let rhs-expr = rhs-pair.at(1, default: [])
      let lbl = it.at(2, default: none)
      let numbered = it.at(3, default: true)
      (lhs: lhs, op: op-sym, rhs: rhs-expr, lbl: lbl, numbered: numbered)
    })
    let max-l = calc.max(..parsed.map(r => measure($display(#r.lhs)$).width))
    let max-op = calc.max(..parsed.map(r => measure($display(#r.op)$).width))
    let max-r = calc.max(..parsed.map(r => measure($display(#r.rhs)$).width))

    block(width: 100%, above: 10pt, below: 10pt, {
      for (idx, r) in parsed.enumerate() {
        if r.numbered {
          counter(math.equation).step()
        }
        block(above: if idx == 0 { 0pt } else { 10pt }, below: 0pt, width: 100%, {
          context {
            let eq-num = if r.numbered {
              let ch = counter(heading).get()
              let in-app = is-appendix-state.get()
              let pre = if ch.len() > 0 and ch.at(0) > 0 {
                if in-app { numbering("A", ch.at(0)) + "." } else { str(ch.at(0)) + "." }
              } else { "" }
              let n = counter(math.equation).get().at(0)
              text(font: fonts.songti, size: font-size.xiaosi, weight: fonts.song-weight)[（#pre#n）]
            } else {
              []
            }
            if r.lbl != none {
              [#metadata((kind: "eq")) #r.lbl]
            }
            grid(
              columns: (1fr, max-l, max-op, max-r, 1fr),
              column-gutter: (0pt, 4pt, 4pt, 0pt),
              align: (left + horizon, right + horizon, center + horizon, left + horizon, right + horizon),
              [],
              $display(#r.lhs)$,
              $display(#r.op)$,
              $display(#r.rhs)$,
              eq-num,
            )
          }
        })
      }
    })
  }
}

// ======================== 定理类环境（对应 amsthm + thuthesis.cls thu 样式） ========================
// 实测 LaTeX 第 17 页：
// - 头部：“定理 3.1 (Lindeberg–Lévy 中心极限定理)：” 使用黑体常规 12pt（\normalfont\sffamily），顶格不缩进，后接 0.5em 空格
// - 正文：宋体常规 12pt，正常 30pt 行距，不倾斜
// - 证明：“证明” 使用黑体常规 12pt，顶格不缩进，后接 0.5em 空格，末尾右对齐实心方块 ∎ (U+220E)
#let _make-theorem(kind-key, display-name) = {
  (title: none, body) => {
    let ctr = counter("csust-theorem-" + kind-key)
    ctr.step()
    context {
      let fonts = thesis-fonts-state.get()
      let ch = counter(heading).get()
      let in-app = is-appendix-state.get()
      let pre = if ch.len() > 0 and ch.at(0) > 0 {
        if in-app { numbering("A", ch.at(0)) + "." } else { str(ch.at(0)) + "." }
      } else { "" }
      let num = ctr.get().at(0)
      let head-text = if title != none {
        [#display-name #pre#num (#title)：]
      } else {
        [#display-name #pre#num：]
      }
      block(width: 100%, above: 18pt, below: 18pt, {
        set par(first-line-indent: 0pt)
        text(font: fonts.heiti, size: font-size.xiaosi, weight: 400)[#head-text]
        h(0.25em)
        body
      })
    }
  }
}

#let assumption  = _make-theorem("assumption",  "假设")
#let definition  = _make-theorem("definition",  "定义")
#let proposition = _make-theorem("proposition", "命题")
#let lemma       = _make-theorem("lemma",       "引理")
#let theorem     = _make-theorem("theorem",     "定理")
#let axiom       = _make-theorem("axiom",       "公理")
#let corollary   = _make-theorem("corollary",   "推论")
#let exercise    = _make-theorem("exercise",    "练习")
#let example     = _make-theorem("example",     "例")
#let remark      = _make-theorem("remark",      "注释")
#let problem     = _make-theorem("problem",     "问题")
#let conjecture  = _make-theorem("conjecture",  "猜想")

// 证明环境（对应 \begin{proof}...\end{proof}）
#let proof(title: "证明", body) = {
  context {
    let fonts = thesis-fonts-state.get()
    block(width: 100%, above: 18pt, below: 18pt, {
      set par(first-line-indent: 0pt)
      text(font: fonts.heiti, size: font-size.xiaosi, weight: 400)[#title]
      h(0.5em)
      body
      h(1fr)
      text(font: fonts.math, size: font-size.xiaosi)[\u{220E}]
    })
  }
}
