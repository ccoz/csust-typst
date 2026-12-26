// lib/bib.typ
// 长沙理工大学硕士学位论文 Typst 模板 — 参考文献与引用引擎
// 严格复刻 thuthesis-numeric.bst（GB/T 7714-2015 顺序编码制）及 natbib 引用样式
// 支持：
//   - 纯 Typst 解析 BibTeX (.bib)，零外部依赖、完全离线可编译
//   - cite-style = "super" | "inline" | "author-year" 动态切换
//   - \cite / \citet / \citep 对应函数 + 原生 Typst @key 引用语法
//   - 页码上标（如 [1]⁴²）、连续序号短横线压缩（如 [1-2]、[1-34]）
//   - 中英文混排自动切换“等”/“et al.”、英文题名句首大写（保留花括号保护）
//   - 完整文献类型标识 [J]/[M]/[C]/[D]/[P]/[S]/[R]/[N]/[EB/OL]/[CP/DK] 等
//   - 附录独立参考文献编号（如 [A.1]）

#import "fonts.typ": font-size

// ======================== 全局状态 ========================
#let bib-data-state = state("csust-bib-data", (:))
#let cite-style-state = state("csust-cite-style", "super")
#let bib-scope-state = state("csust-bib-scope", "main")

// 设置当前引用样式: "super" | "inline" | "author-year"
#let set-cite-style(style) = {
  cite-style-state.update(style)
}

// ======================== BibTeX 解析器 ========================
// 辅助：判断字符是否为空白
#let _is-space(c) = c == " " or c == "\t" or c == "\n" or c == "\r"

// 辅助：判断字符是否为字母或数字或合法键名字符
#let _is-key-char(c) = {
  let code = c.to-unicode()
  (code >= 48 and code <= 57) or (code >= 65 and code <= 90) or (code >= 97 and code <= 122) or c in ("-", "_", ":", ".", "/", "+", "*")
}

// 解析原始 BibTeX 文本，返回 key -> entry-dict 的字典
#let parse-bibtex(raw-text) = {
  let chars = raw-text.clusters()
  let n = chars.len()
  let i = 0
  let entries = (:)
  let strings = (
    jan: "January", feb: "February", mar: "March", apr: "April",
    may: "May", jun: "June", jul: "July", aug: "August",
    sep: "September", oct: "October", nov: "November", dec: "December",
  )

  while i < n {
    // 寻找 '@'
    while i < n and chars.at(i) != "@" {
      i += 1
    }
    if i >= n { break }
    i += 1 // 跳过 '@'

    // 读取条目类型
    let type-start = i
    while i < n and _is-key-char(chars.at(i)) {
      i += 1
    }
    let entry-type = lower(chars.slice(type-start, i).join())

    // 跳过空白
    while i < n and _is-space(chars.at(i)) { i += 1 }
    if i >= n { break }

    let open-delim = chars.at(i)
    if open-delim != "{" and open-delim != "(" {
      continue
    }
    let close-delim = if open-delim == "{" { "}" } else { ")" }
    i += 1

    // 忽略 @comment / @preamble
    if entry-type == "comment" or entry-type == "preamble" {
      let depth = 1
      while i < n and depth > 0 {
        let ch = chars.at(i)
        if ch == "{" { depth += 1 }
        else if ch == "}" { depth -= 1 }
        i += 1
      }
      continue
    }

    // 读取 @string
    if entry-type == "string" {
      while i < n and _is-space(chars.at(i)) { i += 1 }
      let k-start = i
      while i < n and _is-key-char(chars.at(i)) { i += 1 }
      let skey = lower(chars.slice(k-start, i).join())
      while i < n and chars.at(i) != "=" and chars.at(i) != close-delim { i += 1 }
      if i < n and chars.at(i) == "=" {
        i += 1
        while i < n and _is-space(chars.at(i)) { i += 1 }
        let val = ""
        if i < n and chars.at(i) == "{" {
          i += 1
          let depth = 1
          let v-start = i
          while i < n and depth > 0 {
            if chars.at(i) == "{" { depth += 1 }
            else if chars.at(i) == "}" { depth -= 1 }
            if depth > 0 { i += 1 }
          }
          val = chars.slice(v-start, i).join()
          if i < n { i += 1 }
        } else if i < n and chars.at(i) == "\"" {
          i += 1
          let v-start = i
          while i < n and chars.at(i) != "\"" { i += 1 }
          val = chars.slice(v-start, i).join()
          if i < n { i += 1 }
        }
        strings.insert(skey, val)
      }
      while i < n and chars.at(i) != close-delim { i += 1 }
      if i < n { i += 1 }
      continue
    }

    // 跳过空白，读取 citation key
    while i < n and _is-space(chars.at(i)) { i += 1 }
    let key-start = i
    while i < n and chars.at(i) != "," and chars.at(i) != close-delim and not _is-space(chars.at(i)) {
      i += 1
    }
    let cite-key = chars.slice(key-start, i).join()

    // 跳至 ','
    while i < n and chars.at(i) != "," and chars.at(i) != close-delim { i += 1 }
    if i < n and chars.at(i) == "," { i += 1 }

    // 读取字段列表
    let fields = (:)
    while i < n {
      while i < n and (_is-space(chars.at(i)) or chars.at(i) == ",") { i += 1 }
      if i >= n or chars.at(i) == close-delim {
        if i < n { i += 1 }
        break
      }

      // 字段名
      let f-start = i
      while i < n and _is-key-char(chars.at(i)) { i += 1 }
      let fname = lower(chars.slice(f-start, i).join())

      while i < n and _is-space(chars.at(i)) { i += 1 }
      if i >= n or chars.at(i) != "=" {
        // 容错跳过
        while i < n and chars.at(i) != "," and chars.at(i) != close-delim { i += 1 }
        continue
      }
      i += 1 // 跳过 '='

      // 解析值（支持 # 拼接）
      let val-parts = ()
      let keep-reading = true
      while keep-reading and i < n {
        while i < n and _is-space(chars.at(i)) { i += 1 }
        if i >= n { break }
        let ch = chars.at(i)
        if ch == "{" {
          i += 1
          let depth = 1
          let v-start = i
          while i < n and depth > 0 {
            let c = chars.at(i)
            if c == "{" { depth += 1 }
            else if c == "}" { depth -= 1 }
            if depth > 0 { i += 1 }
          }
          val-parts.push(chars.slice(v-start, i).join())
          if i < n { i += 1 } // 跳过匹配 '}'
        } else if ch == "\"" {
          i += 1
          let depth = 0
          let v-start = i
          while i < n and not (chars.at(i) == "\"" and depth == 0) {
            let c = chars.at(i)
            if c == "{" { depth += 1 }
            else if c == "}" { depth -= 1 }
            i += 1
          }
          val-parts.push(chars.slice(v-start, i).join())
          if i < n { i += 1 } // 跳过 '"'
        } else {
          let v-start = i
          while i < n and chars.at(i) != "," and chars.at(i) != "#" and chars.at(i) != close-delim and not _is-space(chars.at(i)) {
            i += 1
          }
          let tok = chars.slice(v-start, i).join()
          let ltok = lower(tok)
          val-parts.push(strings.at(ltok, default: tok))
        }
        while i < n and _is-space(chars.at(i)) { i += 1 }
        if i < n and chars.at(i) == "#" {
          i += 1
        } else {
          keep-reading = false
        }
      }

      // 规范化值中的多空白为单空格
      let full-val = val-parts.join().replace(regex("\s+"), " ").trim()
      if fname != "" {
        fields.insert(fname, full-val)
      }
    }

    if cite-key != "" {
      entries.insert(cite-key, (
        key: cite-key,
        type: entry-type,
        fields: fields,
      ))
    }
  }
  entries
}

// ======================== 语言检测与文本清洗 ========================
// 检测字符串主语言（对应 thuthesis-numeric.bst 的 get.str.lang）
#let _detect-str-lang(s) = {
  let lang = "other"
  for ch in s.clusters() {
    let code = ch.to-unicode()
    if (code >= 0x4E00 and code <= 0x9FFF) or (code >= 0x3400 and code <= 0x4DBF) or (code >= 0xF900 and code <= 0xFAFF) or (code >= 0x3000 and code <= 0x303F) or (code >= 0xFF00 and code <= 0xFFEF) {
      return "zh"
    } else if (code >= 0x3040 and code <= 0x30FF) {
      if lang != "zh" { lang = "ja" }
    } else if (code >= 0x0400 and code <= 0x04FF) {
      if lang == "other" or lang == "en" { lang = "ru" }
    } else if (code >= 65 and code <= 90) or (code >= 97 and code <= 122) {
      if lang == "other" { lang = "en" }
    }
  }
  lang
}

#let _detect-entry-lang(entry) = {
  let f = entry.fields
  let lid = lower(f.at("langid", default: f.at("language", default: "")))
  if lid in ("english", "american", "british") { return "en" }
  if lid == "chinese" { return "zh" }
  if lid == "japanese" { return "ja" }
  if lid == "russian" { return "ru" }
  let combined = f.at("author", default: "") + f.at("title", default: "")
  let detected = _detect-str-lang(combined)
  if detected == "other" { "en" } else { detected }
}

// 清洗 LaTeX 重音命令与转义符（纯字符串，不含数学公式）
#let _decode-latex-accents(s) = {
  s
    .replace("{\\'e}", "é").replace("\\'e", "é")
    .replace("{\\'E}", "É").replace("\\'E", "É")
    .replace("{\\'a}", "á").replace("\\'a", "á")
    .replace("{\\'i}", "í").replace("\\'i", "í")
    .replace("{\\'o}", "ó").replace("\\'o", "ó")
    .replace("{\\'u}", "ú").replace("\\'u", "ú")
    .replace("{\\`e}", "è").replace("\\`e", "è")
    .replace("{\\`a}", "à").replace("\\`a", "à")
    .replace("{\\\"o}", "ö").replace("\\\"o", "ö")
    .replace("{\\\"O}", "Ö").replace("\\\"O", "Ö")
    .replace("{\\\"u}", "ü").replace("\\\"u", "ü")
    .replace("{\\\"U}", "Ü").replace("\\\"U", "Ü")
    .replace("{\\\"a}", "ä").replace("\\\"a", "ä")
    .replace("{\\\"A}", "Ä").replace("\\\"A", "Ä")
    .replace("{\\^e}", "ê").replace("\\^e", "ê")
    .replace("{\\~n}", "ñ").replace("\\~n", "ñ")
    .replace("{\\c{c}}", "ç").replace("\\c{c}", "ç")
    .replace("{\\ss}", "ß")
    .replace("\\&", "&")
    .replace("\\%", "%")
    .replace("\\_", "_")
    .replace("~", "\u{00A0}")
}

// 移除保护花括号（用于最终显示）
#let _strip-braces(s) = {
  _decode-latex-accents(s).replace("{", "").replace("}", "")
}

// BibTeX 风格英文句首大写（change.case$ "t"）：
// 保留第一个字符、冒号后首词以及花括号内部（深度 > 0）的原始大小写
#let _sentence-case-en(s) = {
  let decoded = _decode-latex-accents(s)
  let chars = decoded.clusters()
  let n = chars.len()
  let out = ()
  let depth = 0
  let at-start = true
  let after-colon = false
  let i = 0
  while i < n {
    let ch = chars.at(i)
    if ch == "{" {
      depth += 1
      out.push(ch)
    } else if ch == "}" {
      if depth > 0 { depth -= 1 }
      out.push(ch)
    } else if depth > 0 {
      out.push(ch)
      at-start = false
      after-colon = false
    } else {
      if ch == ":" {
        out.push(ch)
        after-colon = true
      } else if _is-space(ch) {
        out.push(ch)
      } else {
        if at-start or after-colon {
          out.push(ch)
          at-start = false
          after-colon = false
        } else {
          out.push(lower(ch))
        }
      }
    }
    i += 1
  }
  out.join()
}

// 将可能包含 $...$（如 1$\Sigma$g+、3$\Pi$u--X 1$\Sigma$g+）与 -- 的 BibTeX 文本渲染为 Typst content
#let _render-bib-text(s) = {
  let clean = _strip-braces(s)
  // 若不包含 $，直接处理 -- 为 en-dash（避免破坏 URL）
  if not clean.contains("$") {
    return [#clean.replace("---", "\u{2014}").replace("--", "\u{2013}")]
  }
  // 拆分 $...$ 片段
  let parts = clean.split("$")
  let out = ()
  for (idx, part) in parts.enumerate() {
    if calc.rem(idx, 2) == 0 {
      out.push([#part.replace("---", "\u{2014}").replace("--", "\u{2013}")])
    } else {
      // 映射常见 BibTeX 标题中的希腊字母与数学符号
      let m = part.trim()
      if m == "\\Sigma" { out.push($Sigma$) }
      else if m == "\\Pi" { out.push($Pi$) }
      else if m == "\\Delta" { out.push($Delta$) }
      else if m == "\\Gamma" { out.push($Gamma$) }
      else if m == "\\Lambda" { out.push($Lambda$) }
      else if m == "\\Omega" { out.push($Omega$) }
      else if m == "\\Phi" { out.push($Phi$) }
      else if m == "\\Psi" { out.push($Psi$) }
      else if m == "\\Theta" { out.push($Theta$) }
      else if m == "\\alpha" { out.push($alpha$) }
      else if m == "\\beta" { out.push($beta$) }
      else if m == "\\gamma" { out.push($gamma$) }
      else if m == "\\mu" { out.push($mu$) }
      else { out.push([#m]) }
    }
  }
  out.join()
}

// ======================== 人名解析与格式化 ========================
// 按顶层 " and " 拆分作者列表
#let _split-authors(raw) = {
  let chars = raw.clusters()
  let n = chars.len()
  let depth = 0
  let cur = ()
  let result = ()
  let i = 0
  while i < n {
    let ch = chars.at(i)
    if ch == "{" {
      depth += 1
      cur.push(ch)
      i += 1
    } else if ch == "}" {
      if depth > 0 { depth -= 1 }
      cur.push(ch)
      i += 1
    } else if depth == 0 and i + 5 <= n and lower(chars.slice(i, i + 5).join()) == " and " {
      let item = cur.join().trim()
      if item != "" { result.push(item) }
      cur = ()
      i += 5
    } else {
      cur.push(ch)
      i += 1
    }
  }
  let tail = cur.join().trim()
  if tail != "" { result.push(tail) }
  result
}

// 按顶层逗号拆分单个人名
#let _split-commas(raw) = {
  let chars = raw.clusters()
  let n = chars.len()
  let depth = 0
  let cur = ()
  let result = ()
  for ch in chars {
    if ch == "{" { depth += 1; cur.push(ch) }
    else if ch == "}" { if depth > 0 { depth -= 1 }; cur.push(ch) }
    else if depth == 0 and ch == "," {
      result.push(cur.join().trim())
      cur = ()
    } else {
      cur.push(ch)
    }
  }
  result.push(cur.join().trim())
  result
}

// 按顶层空白拆分词元
#let _split-words-top(raw) = {
  let chars = raw.clusters()
  let depth = 0
  let cur = ()
  let result = ()
  for ch in chars {
    if ch == "{" { depth += 1; cur.push(ch) }
    else if ch == "}" { if depth > 0 { depth -= 1 }; cur.push(ch) }
    else if depth == 0 and _is-space(ch) {
      let w = cur.join().trim()
      if w != "" { result.push(w) }
      cur = ()
    } else {
      cur.push(ch)
    }
  }
  let w = cur.join().trim()
  if w != "" { result.push(w) }
  result
}

// 提取英文名的首字母缩写（对应 BibTeX 的 { f{~}}，如 {Ch} -> C，Tim P -> T P）
#let _extract-initials(first-str) = {
  let words = _split-words-top(first-str)
  let initials = ()
  for w in words {
    let clean-w = _decode-latex-accents(w)
    // 支持连字符双名，如 Jean-Luc -> J-L
    let sub = clean-w.split("-")
    let sub-init = ()
    for part in sub {
      let p = part.replace("{", "").replace("}", "").replace(".", "").trim()
      if p.len() > 0 {
        sub-init.push(p.clusters().at(0))
      }
    }
    if sub-init.len() > 0 {
      initials.push(sub-init.join("-"))
    }
  }
  initials.join(" ")
}

// 判断一个英文作者字符串是否为整段花括号包裹的团体作者
#let _is-corporate(raw) = {
  let s = raw.trim()
  if not (s.starts-with("{") and s.ends-with("}")) { return false }
  let chars = s.clusters()
  let depth = 0
  for (idx, ch) in chars.enumerate() {
    if ch == "{" { depth += 1 }
    else if ch == "}" { depth -= 1 }
    if depth == 0 and idx < chars.len() - 1 {
      return false
    }
  }
  true
}

// 解析单个人名为 (first, von, last, jr, lang, is-others, is-corp)
#let _parse-person(raw) = {
  let trimmed = raw.trim()
  if lower(trimmed) == "others" {
    return (first: "", von: "", last: "others", jr: "", lang: "other", is-others: true, is-corp: false)
  }
  if _is-corporate(trimmed) {
    let inner = _strip-braces(trimmed.slice(1, -1))
    return (first: "", von: "", last: inner, jr: "", lang: _detect-str-lang(inner), is-others: false, is-corp: true)
  }
  let lang = _detect-str-lang(trimmed)
  if lang == "zh" or lang == "ja" {
    let clean = _strip-braces(trimmed).replace(",", "").replace(" ", "")
    return (first: "", von: "", last: clean, jr: "", lang: lang, is-others: false, is-corp: false)
  }
  let comma-parts = _split-commas(trimmed)
  if comma-parts.len() == 1 {
    // First von Last
    let words = _split-words-top(comma-parts.at(0))
    if words.len() == 1 {
      return (first: "", von: "", last: _strip-braces(words.at(0)), jr: "", lang: lang, is-others: false, is-corp: false)
    }
    let last = _strip-braces(words.last())
    let first = words.slice(0, -1).join(" ")
    return (first: first, von: "", last: last, jr: "", lang: lang, is-others: false, is-corp: false)
  } else if comma-parts.len() == 2 {
    // von Last, First
    return (first: comma-parts.at(1), von: "", last: _strip-braces(comma-parts.at(0)), jr: "", lang: lang, is-others: false, is-corp: false)
  } else {
    // von Last, Jr, First
    return (first: comma-parts.at(2), von: "", last: _strip-braces(comma-parts.at(0)), jr: _strip-braces(comma-parts.at(1)), lang: lang, is-others: false, is-corp: false)
  }
}

#let _bbl-et-al(lang) = {
  if lang == "zh" { "等" }
  else if lang == "ja" { "他" }
  else if lang == "ru" { "идр" }
  else { "et al." }
}

// 格式化参考文献表中的单个作者（对应 thuthesis-numeric.bst 的 format.name）
#let _format-bib-person(person, entry-lang) = {
  if person.is-others { return _bbl-et-al(entry-lang) }
  if person.is-corp { return person.last }
  if person.lang == "zh" or person.lang == "ja" {
    return person.last
  }
  let init = _extract-initials(person.first)
  let base = if person.von != "" { person.von + " " + person.last } else { person.last }
  let res = if init != "" { base + " " + init } else { base }
  if person.jr != "" { res = res + ", " + person.jr }
  res
}

// 格式化参考文献表中的作者列表（超过3人保留前3人 + ", 等" / ", et al."）
#let _format-bib-names(raw, entry-lang) = {
  if raw == none or raw.trim() == "" { return "" }
  let items = _split-authors(raw).map(_parse-person)
  let total = items.len()
  let out = ()
  for (idx, p) in items.enumerate() {
    if p.is-others or (total >= 4 and idx == 3) {
      out.push(_bbl-et-al(entry-lang))
      break
    }
    out.push(_format-bib-person(p, entry-lang))
  }
  out.join(", ")
}

// 格式化正文中著者-出版年引用的短作者标签（对应 citation.et.al.min = 2, use.first = 1）
#let _format-cite-authors(entry) = {
  let f = entry.fields
  let entry-lang = _detect-entry-lang(entry)
  let raw = f.at("author", default: f.at("editor", default: ""))
  if raw.trim() == "" { return entry.key }
  let items = _split-authors(raw).map(_parse-person)
  if items.len() == 0 { return entry.key }
  let first = items.at(0)
  let first-str = if first.is-corp { first.last }
    else if first.lang == "zh" or first.lang == "ja" { first.last }
    else if first.von != "" { first.von + " " + first.last }
    else { first.last }
  if items.len() >= 2 {
    let sp = if entry-lang == "zh" { "" } else { " " }
    first-str + sp + _bbl-et-al(entry-lang)
  } else {
    first-str
  }
}

// ======================== 字段辅助格式化 ========================
#let _is-digits(s) = s.len() > 0 and s.match(regex("^\d+$")) != none

#let _num-to-ordinal(s) = {
  let last = s.clusters().last()
  if s.ends-with("11") or s.ends-with("12") or s.ends-with("13") { s + "th" }
  else if last == "1" { s + "st" }
  else if last == "2" { s + "nd" }
  else if last == "3" { s + "rd" }
  else { s + "th" }
}

#let _hyphenate-pages(s) = s.replace(regex("-+"), "-")

#let _extract-before-dash(s) = {
  let idx = s.position("-")
  if idx == none { s } else { s.slice(0, idx) }
}

#let _extract-after-dash(s) = {
  let parts = s.split(regex("-+"))
  if parts.len() <= 1 { "" } else { parts.at(1) }
}

#let _extract-before-slash(s) = {
  let idx = s.position("/")
  if idx == none { s } else { s.slice(0, idx) }
}

#let _extract-after-slash(s) = {
  let parts = s.split(regex("[/-]+"))
  if parts.len() <= 1 { "" } else { parts.at(1) }
}

#let _format-year(entry) = {
  let f = entry.fields
  if "year" in f and f.year != "" { return f.year }
  if "date" in f and f.date != "" { return _extract-before-dash(f.date) }
  if "urldate" in f and f.urldate != "" { return "[" + _extract-before-dash(f.urldate) + "]" }
  ""
}

#let _format-edition(f, lang) = {
  let ed = f.at("edition", default: "").trim()
  if ed == "" { return "" }
  if _is-digits(ed) {
    if ed == "1" { return "" }
    if lang == "zh" { return ed + " 版" }
    return _num-to-ordinal(ed) + " ed."
  }
  if lang == "en" {
    let sc = _sentence-case-en(ed)
    if sc == "Revised" or sc == "Revised edition" { return "Rev. ed." }
    return sc + " ed."
  }
  ed
}

#let _format-address-publisher(f) = {
  let addr = f.at("address", default: f.at("location", default: "")).trim()
  let pub = f.at("publisher", default: f.at("school", default: f.at("organization", default: f.at("institution", default: "")))).trim()
  if addr != "" and pub != "" { addr + ": " + pub }
  else if addr != "" { addr }
  else { pub }
}

#let _format-translators(f, lang) = {
  let tr = f.at("translator", default: "").trim()
  if tr == "" { return "" }
  let formatted = _format-bib-names(tr, lang)
  if lang == "zh" {
    let cnt = _split-authors(tr).len()
    if cnt > 3 { formatted + "译" } else { formatted + ", 译" }
  } else {
    formatted
  }
}

// 将各文本块按 GB/T 7714 规则拼接：块与块之间用 ". "（不重复句号），并以 "." 结尾
#let _join-blocks(blocks) = {
  let non-empty = blocks.filter(b => b != none and b != "" and b != [])
  if non-empty.len() == 0 { return [] }
  let out = ()
  for (idx, item) in non-empty.enumerate() {
    out.push(item)
  }
  out.join()
}

// 模拟 BibTeX 的 output.state 状态机渲染完整参考文献条目
// 严格对应 thuthesis-numeric.bst 的 monograph / incollection / periodical / journal.article / patent / electronic
#let format-bib-entry(entry) = {
  let f = entry.fields
  let t = entry.type
  let lang = _detect-entry-lang(entry)

  let has-url = "url" in f and f.url.trim() != ""
  let has-doi = "doi" in f and f.doi.trim() != ""
  let medium = f.at("medium", default: "").trim()
  let is-electronic = has-url or has-doi or (medium in ("MT", "DK", "CD", "OL")) or (t in ("online", "software", "database", "dataset"))
  let is-pure-electronic = t in ("online", "software", "database", "dataset")
  let is-numbered = t in ("patent", "standard", "techreport")

  // 确定文献类型标识符
  let default-mark = if t == "article" { "J" }
    else if t in ("book", "booklet", "manual", "incollection") { "M" }
    else if t == "inbook" { "M" }
    else if t in ("inproceedings", "conference", "proceedings") { "C" }
    else if t in ("mastersthesis", "phdthesis") { "D" }
    else if t == "patent" { "P" }
    else if t == "standard" { "S" }
    else if t == "techreport" { "R" }
    else if t == "periodical" { "J" }
    else if t == "newspaper" { "N" }
    else if t == "online" { "EB" }
    else if t == "software" { "CP" }
    else if t == "database" { "DB" }
    else if t == "dataset" { "DS" }
    else if t == "collection" { "G" }
    else if t in ("archive", "legislation") { "A" }
    else if t == "map" { "CM" }
    else { "Z" }
  let mark-code = f.at("mark", default: default-mark)
  let mark-full = if medium != "" {
    "[" + mark-code + "/" + medium + "]"
  } else if is-electronic {
    "[" + mark-code + "/OL]"
  } else {
    "[" + mark-code + "]"
  }

  let raw-title = f.at("title", default: "").trim()
  let cased-title = if lang == "en" { _sentence-case-en(raw-title) } else { raw-title }

  // 辅助：给字符串末尾补充句号（若末尾非 . ! ?）
  let add-dot(s) = {
    let trimmed = s.trim(at: end)
    if trimmed == "" { "" }
    else if trimmed.ends-with(".") or trimmed.ends-with("!") or trimmed.ends-with("?") { trimmed }
    else { trimmed + "." }
  }

  // 构建各 block（每个 block 是 (content, sep, ends-punct) 单元）
  let mk(content, sep: ". ", ends-punct: false) = (content: content, sep: sep, ends-punct: ends-punct)
  let parts = ()

  let authors-str = _format-bib-names(f.at("author", default: ""), lang)
  let editors-str = _format-bib-names(f.at("editor", default: ""), lang)
  let url-str = f.at("url", default: "").trim()
  let urldate-str = f.at("urldate", default: "").trim()
  let urldate-tag = if (has-url or is-pure-electronic) and urldate-str != "" { "[" + urldate-str + "]" } else { "" }
  let doi-str = f.at("doi", default: "").trim()

  // ---------------- 1. 期刊论文 & 报纸文章 ----------------
  if t == "article" or t == "newspaper" {
    if authors-str != "" { parts.push(mk([#authors-str], ends-punct: authors-str.ends-with("."))) }
    parts.push(mk([#_render-bib-text(cased-title)#mark-full]))

    let journal = f.at("journal", default: f.at("journaltitle", default: "")).trim()
    let dt = if t == "newspaper" and "date" in f and f.date != "" { f.date } else { _format-year(entry) }
    let vol = f.at("volume", default: "").trim()
    let num = f.at("number", default: "").trim()
    let pages = _hyphenate-pages(f.at("pages", default: "").trim())

    let pub-line = journal
    if dt != "" { pub-line = if pub-line != "" { pub-line + ", " + dt } else { dt } }
    if vol != "" { pub-line = pub-line + ", " + vol }
    if num != "" { pub-line = pub-line + "(" + num + ")" }
    if pages != "" { pub-line = pub-line + ": " + pages }
    if urldate-tag != "" { pub-line = pub-line + urldate-tag }
    if pub-line != "" { parts.push(mk([#_render-bib-text(pub-line)])) }
    if has-url { parts.push(mk([#url-str])) }
    if has-doi { parts.push(mk([DOI: #doi-str])) }
  }
  // ---------------- 2. 会议论文 / 论文集析出文献 ----------------
  else if t in ("inproceedings", "conference", "incollection") or (t == "inbook" and "booktitle" in f) {
    if authors-str != "" { parts.push(mk([#authors-str], ends-punct: authors-str.ends-with("."))) }
    // 析出题名 + [C/M] + // + 编者
    let title-with-mark = [#_render-bib-text(cased-title)#mark-full]
    parts.push(mk(title-with-mark, sep: "//"))
    if editors-str != "" {
      parts.push(mk([#editors-str], ends-punct: editors-str.ends-with(".")))
    }
    let btitle = f.at("booktitle", default: "").trim()
    if btitle != "" { parts.push(mk([#_render-bib-text(btitle)])) }
    let ed = _format-edition(f, lang)
    if ed != "" { parts.push(mk([#ed], ends-punct: ed.ends-with("."))) }

    let ap = _format-address-publisher(f)
    let yr = _format-year(entry)
    let pages = _hyphenate-pages(f.at("pages", default: "").trim())
    let tail = ap
    if yr != "" { tail = if tail != "" { tail + ", " + yr } else { yr } }
    if pages != "" { tail = tail + ": " + pages }
    if urldate-tag != "" { tail = tail + urldate-tag }
    if tail != "" { parts.push(mk([#_render-bib-text(tail)])) }
    if has-url { parts.push(mk([#url-str])) }
    if has-doi { parts.push(mk([DOI: #doi-str])) }
  }
  // ---------------- 3. 专利 ----------------
  else if t == "patent" {
    if authors-str != "" { parts.push(mk([#authors-str], ends-punct: authors-str.ends-with("."))) }
    let country = f.at("address", default: f.at("location", default: if lang == "zh" { "中国" } else { "" })).trim()
    let num = f.at("number", default: "").trim()
    let pat-title = cased-title
    if num != "" {
      pat-title = pat-title + ": " + (if country != "" { country + ", " } else { "" }) + num
    }
    parts.push(mk([#_render-bib-text(pat-title)#mark-full]))
    let dt = f.at("date", default: _format-year(entry)).trim()
    if dt != "" { parts.push(mk([#dt#urldate-tag])) }
    if has-url { parts.push(mk([#url-str])) }
    if has-doi { parts.push(mk([DOI: #doi-str])) }
  }
  // ---------------- 4. 连续出版物（periodical） ----------------
  else if t == "periodical" {
    if authors-str != "" { parts.push(mk([#authors-str], ends-punct: authors-str.ends-with("."))) }
    parts.push(mk([#_render-bib-text(cased-title)#mark-full]))

    let yr-raw = f.at("year", default: "").trim()
    let vol-raw = f.at("volume", default: "").trim()
    let num-raw = f.at("number", default: "").trim()
    let y1 = _extract-before-slash(yr-raw)
    let y2 = _extract-after-slash(yr-raw)
    let v1 = _extract-before-dash(vol-raw)
    let v2 = _extract-after-dash(vol-raw)
    let n1 = _extract-before-dash(num-raw)
    let n2 = _extract-after-dash(num-raw)

    let span = y1
    if v1 != "" { span = span + ", " + v1 }
    if n1 != "" { span = span + "(" + n1 + ")" }
    span = span + "\u{2013}"
    if y2 != "" or v2 != "" or n2 != "" {
      span = span + (if y2 != "" { y2 } else { y1 })
      if vol-raw != "" and v2 != "" { span = span + ", " + v2 }
      if num-raw != "" and n2 != "" { span = span + "(" + n2 + ")" }
    }
    parts.push(mk([#span]))

    let ap = _format-address-publisher(f)
    let pyr = y1 + "\u{2013}" + y2
    let tail = if ap != "" { ap + ", " + pyr } else { pyr }
    if urldate-tag != "" { tail = tail + urldate-tag }
    parts.push(mk([#_render-bib-text(tail)]))
    if has-url { parts.push(mk([#url-str])) }
    if has-doi { parts.push(mk([DOI: #doi-str])) }
  }
  // ---------------- 5. 电子文献 / 软件（online / software） ----------------
  else if t in ("online", "software", "database", "dataset") {
    if authors-str != "" { parts.push(mk([#authors-str], ends-punct: authors-str.ends-with("."))) }
    parts.push(mk([#_render-bib-text(cased-title)#mark-full]))
    let ap = _format-address-publisher(f)
    let dt = f.at("date", default: "").trim()
    let yr = if dt == "" { _format-year(entry) } else { "" }
    let pages = _hyphenate-pages(f.at("pages", default: "").trim())
    let tail = ap
    if yr != "" { tail = if tail != "" { tail + ", " + yr } else { yr } }
    if pages != "" { tail = tail + ": " + pages }
    if dt != "" { tail = tail + "(" + dt + ")" }
    if urldate-tag != "" { tail = tail + urldate-tag }
    if tail != "" { parts.push(mk([#_render-bib-text(tail)])) }
    if has-url { parts.push(mk([#url-str])) }
    if has-doi { parts.push(mk([DOI: #doi-str])) }
  }
  // ---------------- 6. 专著 / 学位论文 / 标准 / 报告 / 其他 ----------------
  else {
    let lead = if authors-str != "" { authors-str } else { editors-str }
    if lead != "" { parts.push(mk([#lead], ends-punct: lead.ends-with("."))) }
    let num = f.at("number", default: "").trim()
    let full-title = if is-numbered and num != "" { cased-title + ": " + num } else { cased-title }
    parts.push(mk([#_render-bib-text(full-title)#mark-full]))

    let tr = _format-translators(f, lang)
    if tr != "" { parts.push(mk([#tr], ends-punct: tr.ends-with("."))) }
    let ed = _format-edition(f, lang)
    if ed != "" { parts.push(mk([#ed], ends-punct: ed.ends-with("."))) }

    let ap = _format-address-publisher(f)
    let yr = _format-year(entry)
    let pages = _hyphenate-pages(f.at("pages", default: "").trim())
    let tail = ap
    if yr != "" { tail = if tail != "" { tail + ", " + yr } else { yr } }
    if pages != "" { tail = tail + ": " + pages }
    if urldate-tag != "" { tail = tail + urldate-tag }
    if tail != "" { parts.push(mk([#_render-bib-text(tail)])) }
    if has-url { parts.push(mk([#url-str])) }
    if has-doi { parts.push(mk([DOI: #doi-str])) }
  }

  // 拼接所有部分并在末尾补句号
  let out = ()
  let total = parts.len()
  for (idx, p) in parts.enumerate() {
    out.push(p.content)
    if idx < total - 1 {
      if p.sep == "//" {
        out.push(text("//"))
      } else if p.ends-punct {
        out.push([ ])
      } else {
        out.push([. ])
      }
    } else {
      if not p.ends-punct {
        out.push([.])
      }
    }
  }
  out.join()
}

// ======================== 引用顺序编号与压缩 ========================
// 收集指定 scope 内全部引用顺序，返回 (order: array of keys, index-map: dict key -> 1-based int)
#let _collect-citations(scope) = {
  let markers = query(<csust-cite-marker>)
  let order = ()
  let index-map = (:)
  for m in markers {
    let info = m.value
    if info.scope != scope { continue }
    for k in info.keys {
      if not (k in index-map) {
        order.push(k)
        index-map.insert(k, order.len())
      }
    }
  }
  (order: order, index-map: index-map)
}

// 按 thuthesis.cls（研究生规范）将连续序号压缩为短横线范围：如 (1, 2) -> "1-2", (1..34) -> "1-34"
#let _compress-nums(nums, prefix: "") = {
  let sorted = nums.sorted().dedup()
  if sorted.len() == 0 { return "" }
  let groups = ()
  let start = sorted.at(0)
  let prev = sorted.at(0)
  for n in sorted.slice(1) {
    if n == prev + 1 {
      prev = n
    } else {
      groups.push((start, prev))
      start = n
      prev = n
    }
  }
  groups.push((start, prev))
  groups.map(g => {
    if g.at(0) == g.at(1) {
      prefix + str(g.at(0))
    } else {
      prefix + str(g.at(0)) + "-" + prefix + str(g.at(1))
    }
  }).join(", ")
}

// 统一规范 keys 参数（支持字符串、label、或列表）
#let _normalize-keys(keys) = {
  let arr = if type(keys) == array { keys } else { (keys,) }
  arr.map(k => if type(k) == label { str(k) } else { str(k) })
}

// 内部核心渲染函数
// mode: "cite" | "citet" | "citep"
#let _render-cite(keys, mode: "cite", page: none, style-override: none) = {
  let key-list = _normalize-keys(keys)
  context {
    let scope = bib-scope-state.get()
    [#metadata((keys: key-list, scope: scope)) <csust-cite-marker>]

    let style = if style-override != none { style-override } else { cite-style-state.get() }
    let entries = bib-data-state.get()
    let collected = _collect-citations(scope)
    let idx-map = collected.index-map
    let prefix = if scope == "main" { "" } else { scope + "." }

    if style == "author-year" {
      // 著者-出版年制（对应 thuthesis.cls 的 bibstyle@author-year + natbib）
      // \cite 无页码时等同于 \citet；\citep 或带可选页码参数的 \cite[42] 使用括号形式
      let is-paren = (mode == "citep") or (mode == "cite" and page != none)
      let items = key-list.map(k => {
        if k in entries {
          let e = entries.at(k)
          let a = _format-cite-authors(e)
          let y = _format-year(e)
          if is-paren { a + ", " + y } else { a + " (" + y + ")" }
        } else {
          "?"
        }
      })
      if is-paren {
        [(#items.join("; "))]
        if page != none { super[#page] }
      } else {
        [#items.join("; ")]
        if page != none { super[#page] }
      }
    } else if style == "inline" {
      // 顺序编码制（行内，非上标）
      if mode == "citet" {
        let items = key-list.map(k => {
          let num = idx-map.at(k, default: none)
          let num-str = if num != none { "[" + prefix + str(num) + "]" } else { "[?]" }
          let author-str = if k in entries { _format-cite-authors(entries.at(k)) } else { "?" }
          author-str + " " + num-str
        })
        [#items.join(", ")]
        if page != none { super[#page] }
      } else {
        let nums = key-list.map(k => idx-map.at(k, default: none)).filter(x => x != none)
        let txt = if nums.len() > 0 { "[" + _compress-nums(nums, prefix: prefix) + "]" } else { "[?]" }
        [#txt]
        if page != none { super[#page] }
      }
    } else {
      // 默认: style == "super"（顺序编码制上标，对应 thuthesis.cls 的 NAT@citesuper）
      if mode == "citet" {
        let items = key-list.map(k => {
          let num = idx-map.at(k, default: none)
          let num-str = if num != none { "[" + prefix + str(num) + "]" } else { "[?]" }
          let author-str = if k in entries { _format-cite-authors(entries.at(k)) } else { "?" }
          [#author-str#h(1pt)#super[#num-str]#h(1pt)]
        })
        items.join([, ])
        if page != none { super[#page] }
      } else {
        let nums = key-list.map(k => idx-map.at(k, default: none)).filter(x => x != none)
        let txt = if nums.len() > 0 { "[" + _compress-nums(nums, prefix: prefix) + "]" } else { "[?]" }
        let sup-content = if page != none { [#txt#page] } else { [#txt] }
        [#h(1pt)#super(sup-content)#h(1pt)]
      }
    }
  }
}

// ======================== 对外引用命令 ========================
// 对应 LaTeX \cite[page]{key1,key2}
#let thucite(..args, page: none, style: none) = {
  let keys = args.pos().flatten()
  _render-cite(keys, mode: "cite", page: page, style-override: style)
}

// 对应 LaTeX \citet[page]{key}
#let thucitet(..args, page: none, style: none) = {
  let keys = args.pos().flatten()
  _render-cite(keys, mode: "citet", page: page, style-override: style)
}

// 对应 LaTeX \citep[page]{key1,key2}
#let thucitep(..args, page: none, style: none) = {
  let keys = args.pos().flatten()
  _render-cite(keys, mode: "citep", page: page, style-override: style)
}

// 注册 .bib 数据源（通常由 csust-thesis 模板自动调用）
#let load-bibliography(raw-bib-text) = {
  let parsed = parse-bibtex(raw-bib-text)
  bib-data-state.update(parsed)
}

// ======================== 参考文献列表渲染 ========================
// 对应 thuthesis.cls 第 3375–3430 行：
// - 字号：10.5bp（五号），行距基线：16bp * 1.5 = 24pt（将在编译对比中精校）
// - 条目间距：3bp
// - 悬挂缩进：leftmargin = 1cm，labelwidth = 0.9cm，labelsep = 0.1cm，标号 [N] 左对齐
#let render-bibliography-entries(scope: "main", baseline-skip: 24pt, item-gap: 3pt) = {
  context {
    let entries = bib-data-state.get()
    let collected = _collect-citations(scope)
    let prefix = if scope == "main" { "" } else { scope + "." }

    set text(size: font-size.wuhao)
    set par(
      first-line-indent: 0pt,
      leading: baseline-skip - font-size.wuhao,
      spacing: baseline-skip - font-size.wuhao,
      justify: true,
    )

    for (idx, k) in collected.order.enumerate() {
      let num-label = "[" + prefix + str(idx + 1) + "]"
      let body = if k in entries {
        format-bib-entry(entries.at(k))
      } else {
        text(fill: red)[[未找到文献条目: #k]]
      }
      // 条目内基线距 24pt（leading=13.5pt），条目间基线距 27pt（13.5pt + 3pt = 16.5pt）
      block(
        above: if idx == 0 { 0pt } else { (baseline-skip - font-size.wuhao) + item-gap },
        below: 0pt,
        breakable: false,
        grid(
          columns: (0.9cm, 1fr),
          column-gutter: 0.1cm,
          align: (left + top, left + top),
          [#num-label],
          body,
        )
      )
    }
  }
}
