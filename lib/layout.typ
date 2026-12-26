// lib/layout.typ
// 长沙理工大学硕士学位论文 Typst 模板 — 页面布局、页眉页脚与分区切换
// 严格对应 csust-format.sty 第 1–3、8 节及 thuthesis.cls 页面机制

#import "fonts.typ": font-size
#import "bib.typ": bib-scope-state

// ======================== 全局分区状态 ========================
// section-kind: "cover" | "frontmatter" | "mainmatter" | "appendix" | "backmatter"
#let section-kind-state = state("csust-section-kind", "frontmatter")
// 当前章页眉文字（奇数页页眉）
#let chapter-mark-state = state("csust-chapter-mark", "")
// 附录章节计数器（A, B, C...）
#let is-appendix-state = state("csust-is-appendix", false)
// 论文运行时的字体与配置状态
#let thesis-fonts-state = state("csust-fonts", (:))
#let thesis-config-state = state("csust-config", (:))

// 更新当前章页眉标记
#let set-chapter-mark(mark-text) = {
  chapter-mark-state.update(mark-text)
}

// 获取当前页的章页眉文字：
// 模拟 LaTeX \leftmark 行为：
// 若本页上出现新的章标题（chapter-mark），则取本页第一个章的标记；否则沿用上一页末的标记
#let _get-page-chapter-mark() = {
  let loc = here()
  let cur-page = loc.page()
  let all-marks = query(<csust-chapter-mark-meta>)
  let on-this-page = all-marks.filter(m => m.location().page() == cur-page)
  if on-this-page.len() > 0 {
    on-this-page.first().value
  } else {
    let before = all-marks.filter(m => m.location().page() < cur-page)
    if before.len() > 0 {
      before.last().value
    } else {
      ""
    }
  }
}

// 在章开始处发出页眉元数据标记（供 _get-page-chapter-mark 读取）
#let emit-chapter-mark(mark-content) = {
  [#metadata(mark-content) <csust-chapter-mark-meta>]
}

// 渲染正文/后置页眉（严格匹配 csust-format.sty）：
// - 奇数页（按逻辑页码，即阿拉伯数字 1, 3, 5...）：章标题（如“第 1 章 绪论”），居中，宋体五号
// - 偶数页（按逻辑页码，即阿拉伯数字 2, 4, 6...）：“硕士学位论文”，居中，宋体五号
// - 页眉下横线：0.75pt，宽度 15cm 居中于纸面（精确对应 LaTeX fancyhdr headwidth=15cm，x=85.04..510.24pt）
#let render-page-header(even-header: "硕士学位论文") = {
  context {
    let kind = section-kind-state.get()
    if kind == "frontmatter" or kind == "cover" {
      return none
    }
    let fonts = thesis-fonts-state.get()
    let logical-page = counter(page).get().at(0)
    let phys-page = here().page()
    let header-text = if calc.odd(logical-page) {
      _get-page-chapter-mark()
    } else {
      even-header
    }

    // twoside 页面边距为 inside=3cm, outside=2.5cm（正文宽 15.5cm）
    // 奇数物理页左边距 3cm，align(left) 放 15cm 盒子 -> x = [85.04, 510.24]pt
    // 偶数物理页左边距 2.5cm，align(right) 放 15cm 盒子 -> x = [85.04, 510.24]pt
    let box-align = if calc.odd(phys-page) { left } else { right }
    align(box-align + bottom, block(width: 15cm, {
      set text(
        font: fonts.songti,
        size: font-size.wuhao,
        weight: fonts.song-weight,
        top-edge: 0.8em,
        bottom-edge: -0.2em,
      )
      set par(first-line-indent: 0pt, leading: 0pt, spacing: 0pt)
      align(center, header-text)
      v(2.5pt)
      line(length: 100%, stroke: 0.75pt + black)
    }))
  }
}

// 渲染页脚（严格匹配 csust-format.sty）：
// - frontmatter: 居中底部大写罗马数字（I, II, V, VI, VII...），宋体/Times 五号 (10.5pt)
// - mainmatter / appendix / backmatter: 居中底部阿拉伯数字（1, 2, 3...），五号 (10.5pt)
// - 位置：位于底边距下方 footskip = 1.2cm 处，纸面水平居中
#let render-page-footer() = {
  context {
    let kind = section-kind-state.get()
    if kind == "cover" {
      return none
    }
    let fonts = thesis-fonts-state.get()
    let phys-page = here().page()
    let box-align = if calc.odd(phys-page) { left } else { right }
    let num-fmt = if kind == "frontmatter" { "I" } else { "1" }
    let num-str = counter(page).display(num-fmt)

    align(box-align + top, block(width: 15cm, {
      set text(
        font: fonts.songti,
        size: font-size.wuhao,
        weight: fonts.song-weight,
        top-edge: 0.8em,
        bottom-edge: -0.2em,
      )
      set par(first-line-indent: 0pt, leading: 0pt, spacing: 0pt)
      align(center, num-str)
    }))
  }
}

// ======================== PDF 整页嵌入（对应 \includepdf[pages=-]{...}） ========================
// 依赖 Typst 0.14+ 原生矢量 PDF 图片支持，逐页满幅嵌入，无页眉页脚，同时正常推进页码计数器
#let include-pdf(path, pages: 1) = {
  let resolved = if type(path) == str and not path.starts-with("/") { "/" + path } else { path }
  let page-list = if type(pages) == array {
    pages
  } else {
    range(1, pages + 1)
  }
  for p in page-list {
    page(
      paper: "a4",
      margin: 0pt,
      header: none,
      footer: none,
      image(resolved, page: p, width: 100%, height: 100%),
    )
  }
}

// ======================== 分区切换命令 ========================
// 对应 LaTeX \frontmatter：无页眉，罗马数字页码，从 1 开始
#let frontmatter() = {
  section-kind-state.update("frontmatter")
  is-appendix-state.update(false)
  counter(page).update(1)
}

// 对应 LaTeX \mainmatter：启用页眉与横线，阿拉伯数字页码从 1 重新计数，重置章计数器
#let mainmatter() = {
  pagebreak(weak: true)
  section-kind-state.update("mainmatter")
  is-appendix-state.update(false)
  bib-scope-state.update("main")
  counter(page).update(1)
  counter(heading).update(0)
}

// 对应 LaTeX \appendix：附录章以 A, B, C 编号，图表公式按 A.1 编号，目录只显示章（toc-depth = 0）
#let start-appendix() = {
  pagebreak(weak: true)
  section-kind-state.update("appendix")
  is-appendix-state.update(true)
  counter(heading).update(0)
}

// 对应 LaTeX \backmatter：保持正文页眉样式，章不再编号，目录仅保留章级别（toc-depth = 0）
#let backmatter() = {
  pagebreak(weak: true)
  section-kind-state.update("backmatter")
  is-appendix-state.update(false)
  bib-scope-state.update("main")
}
