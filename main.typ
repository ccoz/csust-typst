// main.typ
// 长沙理工大学硕士学位论文 Typst 模板主文件（对应 thuthesis-example.tex）
// 编译命令：typst compile main.typ

#import "config.typ": thesis-config
#import "csust-thesis.typ": (
  csust-thesis,
  include-pdf,
  frontmatter,
  mainmatter,
  start-appendix,
  backmatter,
  thesis-outline,
  list-of-figures,
  list-of-tables,
  thesis-bibliography,
)

#show: csust-thesis.with(
  config: thesis-config,
  bib-content: read("ref/refs.bib"),
)

// ==================== 前置部分 ====================
#frontmatter()

// 封面、中文扉页、英文扉页、原创性声明与版权使用授权书（对应 \includepdf[pages=-]{data/fengmian.pdf}）
#include-pdf("data/fengmian.pdf", pages: 4)

// 中英文摘要
#include "data/abstract.typ"

// 目录
#thesis-outline()

// 插图和附表清单（根据需要取消注释）
// #list-of-figures()
// #list-of-tables()

// 符号对照表（根据需要取消注释）
// #include "data/denotation.typ"

// ==================== 正文部分 ====================
#mainmatter()

#include "data/chap01.typ"
#include "data/chap02.typ"
#include "data/chap03.typ"
#include "data/chap04.typ"
// 可根据需要添加更多章节
// #include "data/chap05.typ"
// #include "data/chap06.typ"

// 参考文献
#thesis-bibliography(bib-file: "ref/refs.bib")

// ==================== 附录 ====================
// #start-appendix()
// #include "data/appendix.typ"

// ==================== 其他部分 ====================
#backmatter()

// 致谢
#include "data/acknowledgements.typ"

// 附录A 攻读学位期间主要研究成果
#include "data/resume.typ"

// 附录B（对应 \includepdf[pages=-]{data/fub.pdf}）
#include-pdf("data/fub.pdf", pages: 1)
