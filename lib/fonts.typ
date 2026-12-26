// lib/fonts.typ
// 长沙理工大学硕士学位论文 Typst 模板 — 字体与字号配置
// 严格对应 thuthesis.cls 的字号体系与跨平台 fontset 自动适配

// 中文字号表（LaTeX bp 与 Typst pt 均为 1/72 英寸，完全等值）
#let font-size = (
  chuhao:  42pt,   // 初号
  xiaochu: 36pt,   // 小初
  yihao:   26pt,   // 一号
  xiaoyi:  24pt,   // 小一
  erhao:   22pt,   // 二号
  xiaoer:  18pt,   // 小二
  sanhao:  16pt,   // 三号（章标题、摘要标题、目录标题）
  xiaosan: 15pt,   // 小三
  sihao:   14pt,   // 四号（节标题）
  xiaosi:  12pt,   // 小四（正文、小节标题、小小节标题）
  wuhao:   10.5pt, // 五号（页眉、页脚、图表标题、参考文献）
  xiaowu:  9pt,    // 小五（脚注）
  liuhao:  7.5pt,  // 六号
  xiaoliu: 6.5pt,  // 小六
  qihao:   5.5pt,  // 七号
  bahao:   5pt,    // 八号
)

// 将西文字体限定为 latin-in-cjk，避免抢占中文全角引号（“”‘’）、破折号（—）、省略号（…）及带圈数字（①–⑩）
#let _latin(names) = names.map(n => (name: n, covers: "latin-in-cjk"))

// 根据 fontset 返回各类字体族配置
// 支持: "auto" | "windows" | "mac" | "ubuntu" | "fandol"
// 对应 thuthesis.cls 第 650–980 行
#let resolve-fonts(fontset: "auto", math-font: "xits") = {
  let latin-serif = if fontset == "windows" or fontset == "mac" {
    ("Times New Roman",)
  } else if fontset == "ubuntu" or fontset == "fandol" {
    ("TeX Gyre Termes",)
  } else {
    // auto: 优先 Times New Roman，回退 TeX Gyre Termes、STIX Two Text、Libertinus Serif
    ("Times New Roman", "TeX Gyre Termes", "STIX Two Text", "Libertinus Serif")
  }

  let latin-sans = if fontset == "windows" or fontset == "mac" {
    ("Arial",)
  } else if fontset == "ubuntu" or fontset == "fandol" {
    ("TeX Gyre Heros",)
  } else {
    ("Arial", "TeX Gyre Heros", "Liberation Sans", "Noto Sans")
  }

  let latin-mono = if fontset == "windows" {
    ("Courier New",)
  } else if fontset == "mac" {
    ("Menlo",)
  } else if fontset == "ubuntu" or fontset == "fandol" {
    ("TeX Gyre Cursor",)
  } else {
    ("Courier New", "Menlo", "TeX Gyre Cursor", "Noto Sans Mono", "DejaVu Sans Mono")
  }

  let cjk-song = if fontset == "windows" {
    ("SimSun",)
  } else if fontset == "mac" {
    ("Songti SC",)
  } else if fontset == "ubuntu" {
    ("Noto Serif CJK SC",)
  } else if fontset == "fandol" {
    ("FandolSong",)
  } else {
    ("SimSun", "Songti SC", "Noto Serif CJK SC", "FandolSong")
  }

  let cjk-hei = if fontset == "windows" {
    ("SimHei",)
  } else if fontset == "mac" {
    ("Heiti SC",)
  } else if fontset == "ubuntu" {
    ("Noto Sans CJK SC",)
  } else if fontset == "fandol" {
    ("FandolHei",)
  } else {
    ("SimHei", "Heiti SC", "Noto Sans CJK SC", "FandolHei")
  }

  let cjk-kai = if fontset == "windows" {
    ("KaiTi",)
  } else if fontset == "mac" {
    ("Kaiti SC",)
  } else if fontset == "ubuntu" or fontset == "fandol" {
    ("FandolKai",)
  } else {
    ("KaiTi", "Kaiti SC", "FandolKai", "AR PL UKai CN")
  }

  let cjk-fang = if fontset == "windows" {
    ("FangSong",)
  } else if fontset == "mac" {
    ("STFangsong",)
  } else if fontset == "ubuntu" or fontset == "fandol" {
    ("FandolFang R",)
  } else {
    ("FangSong", "STFangsong", "FandolFang R", "FandolFang")
  }

  let math-families = if math-font == "xits" {
    ("XITS Math",)
  } else if math-font == "stix" {
    ("STIX Two Math",)
  } else if math-font == "libertinus" {
    ("Libertinus Math",)
  } else if math-font == "lm" {
    ("Latin Modern Math",)
  } else {
    ("XITS Math", "STIX Two Math", "TeX Gyre Termes Math", "New Computer Modern Math")
  }

  // 与 thuthesis.cls 一致：Noto Serif CJK SC 在 ubuntu 模式下使用 Light (300) 作为常规体，Bold (700) 作为粗体
  // Noto Sans CJK SC 在 ubuntu 模式下使用 Regular (400) 作为常规体，Medium (500) 作为粗体
  let song-weight = if fontset == "ubuntu" { 300 } else { 400 }
  let hei-bold-weight = if fontset == "ubuntu" { 500 } else { 700 }

  (
    // 中文环境主字体（西文限定 latin-in-cjk，中文及中文标点使用宋体）
    songti: _latin(latin-serif) + cjk-song,
    // 黑体（用于各级标题、目录章条目、定理头等）
    heiti: _latin(latin-sans) + cjk-hei,
    // 楷体（用于斜体中文等）
    kaishu: _latin(latin-serif) + cjk-kai,
    // 仿宋
    fangsong: _latin(latin-mono) + cjk-fang,
    // 等宽字体（对应 \verb / \texttt）
    mono: latin-mono + cjk-fang,
    // 纯英文环境字体（英文摘要等，英文引号/破折号直接使用 Times/Termes）
    english-serif: latin-serif + cjk-song,
    english-sans: latin-sans + cjk-hei,
    // 数学字体（默认 XITS Math，对应 thusetup.tex 的 math-font = xits）
    math: math-families,
    // 字重微调
    song-weight: song-weight,
    hei-bold-weight: hei-bold-weight,
    is-windows: fontset == "windows",
  )
}

// 便捷字号切换函数（类似 LaTeX 的 \sanhao, \sihao, \xiaosi, \wuhao, \xiaowu）
#let sanhao(body) = text(size: font-size.sanhao, body)
#let sihao(body) = text(size: font-size.sihao, body)
#let xiaosi(body) = text(size: font-size.xiaosi, body)
#let wuhao(body) = text(size: font-size.wuhao, body)
#let xiaowu(body) = text(size: font-size.xiaowu, body)
