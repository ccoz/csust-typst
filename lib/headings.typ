// lib/headings.typ
// 长沙理工大学硕士学位论文 Typst 模板 — 各级标题、目录及图表清单
// 严格对应 csust-format.sty 第 4、6 节及 thuthesis.cls 实际编译输出

#import "fonts.typ": font-size
#import "layout.typ": (
  section-kind-state,
  is-appendix-state,
  thesis-fonts-state,
  emit-chapter-mark,
)
#import "bib.typ": bib-scope-state

// ======================== 标题编号函数 ========================
// 主正文：第 1 章 / 1.1 / 1.1.1 / 1.1.1.1
// 附录：附录 A / A.1 / A.1.1 / A.1.1.1
#let thesis-heading-numbering(..nums) = {
  let arr = nums.pos()
  let level = arr.len()
  let in-app = is-appendix-state.get()
  if level == 1 {
    if in-app {
      "附录 " + numbering("A", arr.at(0))
    } else {
      "第 " + str(arr.at(0)) + " 章"
    }
  } else {
    let ch = if in-app { numbering("A", arr.at(0)) } else { str(arr.at(0)) }
    ch + "." + arr.slice(1).map(str).join(".")
  }
}

// 构造标题编号前缀字符串（供页眉与目录复用）
#let _format-chapter-prefix(num-arr, in-app) = {
  if in-app {
    "附录 " + numbering("A", num-arr.at(0))
  } else {
    "第 " + str(num-arr.at(0)) + " 章"
  }
}

// ======================== 无编号章标题（对应 \thu@chapter*） ========================
// 用于：中文摘要、英文摘要、目录、参考文献、致谢、攻读学位期间主要研究成果、符号表、图表清单等
// - 自动换页（新起一页）
// - 样式完全与一级章标题一致：黑体三号 (16pt) 居中加粗
// - outlined: 是否进入目录与 PDF 书签（默认 true，与 thuthesis.cls 研究生规范一致）
// - header-mark: 页眉文字（默认同 title；为空字符串表示不改或置空）
#let unnumbered-chapter(
  title,
  outlined: true,
  header-mark: auto,
  toc-title: auto,
  en: false,
) = {
  pagebreak(weak: true)
  let h-mark = if header-mark == auto { title } else { header-mark }
  emit-chapter-mark(h-mark)

  // 使用原生无编号 heading 生成目录与 PDF 书签（不内嵌粗体样式，确保目录中保持黑体常规）
  heading(level: 1, numbering: none, outlined: outlined)[#title]
}

// ======================== 标题渲染规则（show heading） ========================
// 严格对应 csust-format.sty 第 4 节：
//   chapter:       黑体三号 16pt 居中 加粗, aftername=\quad (16pt), beforeskip=24pt, afterskip=18pt
//   section:       黑体四号 14pt 左对齐 加粗, aftername=\quad (14pt), beforeskip=18pt, afterskip=6pt
//   subsection:    黑体小四 12pt 左对齐 加粗, aftername=\quad (12pt), beforeskip=12pt, afterskip=6pt
//   subsubsection: 黑体小四 12pt 左对齐 加粗, aftername=\quad (12pt), beforeskip=12pt, afterskip=6pt
// 注意：LaTeX ctexbook 中 \baselinestretch=1.5 也会放大标题的基线距；
// 我们精确对标实测的 LaTeX PDF 坐标：
//   - 章标题顶距（距页边距 top=2.5cm）：约 20pt，标题下距首行正文基线约 34pt
//   - 节标题（14pt）：上段基线到节基线约 47pt（block above 约 21pt），节基线到下段基线约 38pt（block below 约 18pt）
//   - 小节标题（12pt）：above 约 15pt，below 约 15pt
#let heading-show-rule(it) = {
  context {
    let fonts = thesis-fonts-state.get()
    let kind = section-kind-state.get()
    let in-app = is-appendix-state.get()

    if it.level == 1 {
      // 有编号的一级章标题（正文各章、附录各章）自动换页、重置图表公式定理计数器并更新页眉
      if it.numbering != none {
        pagebreak(weak: true)
        // 重置按章编号的各类计数器
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(figure.where(kind: "algorithm")).update(0)
        counter(math.equation).update(0)
        counter("csust-theorem-assumption").update(0)
        counter("csust-theorem-definition").update(0)
        counter("csust-theorem-proposition").update(0)
        counter("csust-theorem-lemma").update(0)
        counter("csust-theorem-theorem").update(0)
        counter("csust-theorem-axiom").update(0)
        counter("csust-theorem-corollary").update(0)
        counter("csust-theorem-exercise").update(0)
        counter("csust-theorem-example").update(0)
        counter("csust-theorem-remark").update(0)
        counter("csust-theorem-problem").update(0)
        counter("csust-theorem-conjecture").update(0)

        let num-arr = counter(heading).at(it.location())
        let prefix = _format-chapter-prefix(num-arr, in-app)
        if in-app {
          bib-scope-state.update(numbering("A", num-arr.at(0)))
        }
        emit-chapter-mark([#prefix#h(1em)#it.body])

        // 精确复刻 LaTeX 章标题位置（y = 91.5..112.2pt，首行正文 y = 125.7pt）
        v(23.5pt, weak: false)
        block(
          width: 100%,
          above: 0pt,
          below: 18pt,
          sticky: true,
          align(center, {
            set text(
              font: fonts.heiti,
              size: font-size.sanhao,
              weight: fonts.hei-bold-weight,
              top-edge: 0.8em,
              bottom-edge: -0.2em,
            )
            set par(first-line-indent: 0pt, leading: 10pt, spacing: 0pt)
            [#prefix#h(1em)#it.body]
          }),
        )
      } else {
        // 无编号章标题（由 unnumbered-chapter 发出，已执行换页与页眉标记）
        v(23.5pt, weak: false)
        block(
          width: 100%,
          above: 0pt,
          below: 18pt,
          sticky: true,
          align(center, {
            set text(
              font: fonts.heiti,
              size: font-size.sanhao,
              weight: fonts.hei-bold-weight,
              top-edge: 0.8em,
              bottom-edge: -0.2em,
            )
            set par(first-line-indent: 0pt, leading: 10pt, spacing: 0pt)
            it.body
          }),
        )
      }
    } else if it.level == 2 {
      // 节标题：黑体四号 (14pt) 左对齐 加粗
      // 实测 LaTeX：段前 baseline->section = 47pt（above=35pt），section->下段 = 38pt（below=24pt）
      // 紧跟章标题之后时（y 位于 95..135pt），LaTeX 抑制 beforeskip（使用 above=14pt）
      let num-str = if it.numbering != none {
        let num-arr = counter(heading).at(it.location())
        let ch = if in-app { numbering("A", num-arr.at(0)) } else { str(num-arr.at(0)) }
        ch + "." + str(num-arr.at(1))
      } else {
        none
      }
      let loc = it.location()
      let prev-chaps = query(selector(heading.where(level: 1)).before(loc))
      let right-after-chap = (
        prev-chaps.len() > 0
        and prev-chaps.last().location().page() == loc.page()
        and (loc.position().y - prev-chaps.last().location().position().y) < 55pt
      )
      let sec-above = if right-after-chap { 12pt } else { 35pt }
      block(
        width: 100%,
        above: sec-above,
        below: 24pt,
        sticky: true,
        {
          set text(
            font: fonts.heiti,
            size: font-size.sihao,
            weight: fonts.hei-bold-weight,
            top-edge: 0.8em,
            bottom-edge: -0.2em,
          )
          set par(first-line-indent: 0pt, leading: 8pt, spacing: 0pt, justify: false)
          if num-str != none {
            [#num-str#h(1em)#it.body]
          } else {
            it.body
          }
        },
      )
    } else if it.level == 3 {
      // 小节标题：黑体小四 (12pt) 左对齐 加粗
      // 注意：在 backmatter（resume 攻读学位期间主要研究成果）中，
      // thuthesis.cls 覆盖 subsection 为黑体常规 14pt + 末尾全角冒号“：”！
      if kind == "backmatter" and it.numbering == none {
        let loc = it.location()
        let prev-chaps = query(selector(heading.where(level: 1)).before(loc))
        let right-after-chap = (
          prev-chaps.len() > 0
          and prev-chaps.last().location().page() == loc.page()
          and (loc.position().y - prev-chaps.last().location().position().y) < 55pt
        )
        let sub-above = if right-after-chap { 14pt } else { 28pt }
        block(
          width: 100%,
          above: sub-above,
          below: 16pt,
          sticky: true,
          {
            set text(
              font: fonts.heiti,
              size: font-size.sihao,
              weight: 400,
              top-edge: 0.8em,
              bottom-edge: -0.2em,
            )
            set par(first-line-indent: 0pt, leading: 8pt, spacing: 0pt, justify: false)
            [#it.body：]
          },
        )
      } else {
        let num-str = if it.numbering != none {
          let num-arr = counter(heading).at(it.location())
          let ch = if in-app { numbering("A", num-arr.at(0)) } else { str(num-arr.at(0)) }
          ch + "." + num-arr.slice(1).map(str).join(".")
        } else {
          none
        }
        block(
          width: 100%,
          above: 26pt,
          below: 20pt,
          sticky: true,
          {
            set text(
              font: fonts.heiti,
              size: font-size.xiaosi,
              weight: fonts.hei-bold-weight,
              top-edge: 0.8em,
              bottom-edge: -0.2em,
            )
            set par(first-line-indent: 0pt, leading: 8pt, spacing: 0pt, justify: false)
            if num-str != none {
              [#num-str#h(1em)#it.body]
            } else {
              it.body
            }
          },
        )
      }
    } else {
      // 小小节标题（level >= 4）：黑体小四 (12pt) 左对齐 加粗
      let num-str = if it.numbering != none and it.level == 4 {
        let num-arr = counter(heading).at(it.location())
        let ch = if in-app { numbering("A", num-arr.at(0)) } else { str(num-arr.at(0)) }
        ch + "." + num-arr.slice(1).map(str).join(".")
      } else {
        none
      }
      block(
        width: 100%,
        above: 18pt,
        below: 16pt,
        sticky: true,
        {
          set text(
            font: fonts.heiti,
            size: font-size.xiaosi,
            weight: fonts.hei-bold-weight,
            top-edge: 0.8em,
            bottom-edge: -0.2em,
          )
          set par(first-line-indent: 0pt, leading: 8pt, spacing: 0pt, justify: false)
          if num-str != none {
            [#num-str#h(1em)#it.body]
          } else {
            it.body
          }
        },
      )
    }
  }
}

// ======================== 目录（严格复刻 LaTeX 实际编译输出） ========================
// 按用户确认的规范（与 thuthesis.cls 实际输出完全一致）：
// - 标题：“目\quad 录”，黑体三号 (16pt) 居中加粗，且自身也列入目录
// - 深度：到 subsection（level 1..3）；appendix 和 backmatter 仅列到 level 1（toc-depth = 0）
// - 章条目（level 1）：黑体常规 (FandolHei-Regular / TeXGyreHeros-Regular) 小四 (12pt)，不加粗，缩进 0pt
// - 节条目（level 2）：宋体常规 小四 (12pt)，缩进 1em (12pt)，编号与标题间 1em (\quad)
// - 小节条目（level 3）：宋体常规 小四 (12pt)，缩进 2em (24pt)，编号与标题间 1em (\quad)
// - 点线连接：宋体/Times 常规点线（间距 4pt），页码右对齐（罗马数字或阿拉伯数字与对应页一致）
// - 行距：30pt（与正文完全一致的 1.5 倍行距）
#let thesis-outline(title: [目#h(1em)录], depth: 3) = {
  unnumbered-chapter(title, outlined: true)

  context {
    let fonts = thesis-fonts-state.get()
    let headings = query(heading.where(outlined: true))

    set text(
      font: fonts.songti,
      size: font-size.xiaosi,
      weight: fonts.song-weight,
      top-edge: 0.8em,
      bottom-edge: -0.2em,
    )
    set par(first-line-indent: 0pt, leading: 30pt - 12pt, spacing: 30pt - 12pt)

    v(10pt)
    for (idx, item) in headings.enumerate() {
      let loc = item.location()
      let h-kind = section-kind-state.at(loc)
      let h-app = is-appendix-state.at(loc)

      // appendix 和 backmatter 对应 toc-depth = 0，只显示一级章标题
      let max-lvl = if h-kind == "appendix" or h-kind == "backmatter" { 1 } else { depth }
      if item.level > max-lvl { continue }

      // 读取该标题所在页面的逻辑页码与页码格式（罗马/阿拉伯）
      let p-fmt = if h-kind == "frontmatter" { "I" } else { "1" }
      let page-str = numbering(p-fmt, ..counter(page).at(loc))

      // 构造编号前缀
      let num-prefix = if item.numbering != none {
        let nums = counter(heading).at(loc)
        if item.level == 1 {
          _format-chapter-prefix(nums, h-app)
        } else {
          let ch = if h-app { numbering("A", nums.at(0)) } else { str(nums.at(0)) }
          ch + "." + nums.slice(1).map(str).join(".")
        }
      } else {
        none
      }

      let indent = if item.level == 1 { 0pt } else if item.level == 2 { 1em } else { 2em }

      // 目录条目渲染（章为黑体常规不加粗，节/小节为宋体常规）
      let entry-label = if item.level == 1 {
        text(font: fonts.heiti, weight: 400, {
          if num-prefix != none { [#num-prefix#h(1em)#item.body] } else { item.body }
        })
      } else {
        text(font: fonts.songti, weight: fonts.song-weight, {
          if num-prefix != none { [#num-prefix#h(1em)#item.body] } else { item.body }
        })
      }

      // 4pt 间隔的点线引导符（匹配 \titlerule*[4bp]{.}）
      let dot-leader = box(width: 1fr, repeat(gap: 0pt, box(width: 4pt, align(center, text(font: fonts.songti, weight: fonts.song-weight)[.]))))

      block(
        above: if idx == 0 { 0pt } else { 18pt },
        below: 0pt,
        inset: (left: indent),
        width: 100%,
        link(loc, {
          entry-label
          h(2pt)
          dot-leader
          h(2pt)
          text(font: fonts.songti, weight: fonts.song-weight)[#page-str]
        }),
      )
    }
  }
}

// ======================== 插图清单与附表清单（对应 \listoffigures / \listoftables） ========================
#let _thesis-list-of(kind, title, prefix-name) = {
  unnumbered-chapter(title, outlined: true)
  context {
    let fonts = thesis-fonts-state.get()
    let items = query(figure.where(kind: kind))

    set text(
      font: fonts.songti,
      size: font-size.xiaosi,
      weight: fonts.song-weight,
      top-edge: 0.8em,
      bottom-edge: -0.2em,
    )
    set par(first-line-indent: 0pt, leading: 30pt - 12pt, spacing: 30pt - 12pt)

    v(6pt)
    for fig in items {
      let loc = fig.location()
      let f-kind = section-kind-state.at(loc)
      // 遵循 thuthesis.cls appendix-figure-in-lof = false 默认设置
      if f-kind == "appendix" { continue }
      if fig.caption == none { continue }

      let ch-num = counter(heading).at(loc).at(0)
      let fig-num = counter(figure.where(kind: kind)).at(loc).at(0)
      let p-fmt = if f-kind == "frontmatter" { "I" } else { "1" }
      let page-str = numbering(p-fmt, ..counter(page).at(loc))
      let dot-leader = box(width: 1fr, repeat(gap: 0pt, box(width: 4pt, align(center)[.])))

      block(
        above: 0pt,
        below: 0pt,
        width: 100%,
        link(loc, {
          [#prefix-name #ch-num.#fig-num#h(1em)#fig.caption.body]
          h(2pt)
          dot-leader
          h(2pt)
          [#page-str]
        }),
      )
      v(18pt)
    }
  }
}

#let list-of-figures(title: [插图清单]) = _thesis-list-of(image, title, "图")
#let list-of-tables(title: [附表清单]) = _thesis-list-of(table, title, "表")
