// data/chap02.typ
// 第 2 章 图表示例（对应 data/chap02.tex）

#import "../csust-thesis.typ": (
  env,
  cs,
  pkg,
  file-name,
  subfigure,
  subfig-figure,
  three-line-table,
  tnote,
  three-part-table,
  long-table,
  algorithm-block,
  alg-kw,
  alg-require,
  alg-ensure,
  alg-line,
)

= 图表示例

== 插图

图片通常在 #env[figure] 环境中使用 #cs[includegraphics] 插入，如@fig:example 的源代码。建议矢量图片使用 PDF 格式，比如数据可视化的绘图；照片应使用 JPG 格式；其他的栅格图应使用无损的 PNG 格式。注意，LaTeX 不支持 TIFF 格式；EPS 格式已经过时。

#figure(
  image("../figures/example-image-a.pdf", width: 50%),
  caption: [示例图片标题],
) <fig:example>

若图或表中有附注，采用英文小写字母顺序编号，附注写在图或表的下方。国外的期刊习惯将图表的标题和说明文字写成一段，需要改写为标题只含图表的名称，其他说明文字以注释方式写在图表下方，或者写在正文中。

如果一个图由两个或两个以上分图组成时，各分图分别以 (a)、(b)、(c)...... 作为图序，并须有分图题。推荐使用 #pkg[subcaption] 宏包来处理，比如@fig:subfig-a 和@fig:subfig-b。

#subfig-figure(
  columns: (35%, 35%),
  subfigure(
    image("../figures/example-image-a.pdf", width: 100%),
    width: 100%,
    caption: [分图 A],
    lbl: <fig:subfig-a>,
  ),
  subfigure(
    image("../figures/example-image-b.pdf", width: 100%),
    width: 100%,
    caption: [分图 B],
    lbl: <fig:subfig-b>,
  ),
  caption: [多个分图的示例],
) <fig:multi-image>

== 表格

表应具有自明性。表中参数应标明量和单位的符号。为使表格简洁易读，均采用三线表（例如@tab:three-line）。必要时可加辅助线，三线表无法清晰表达时可采用其他格式。

表序与表题置于表的上方。表单元格中的文字一般应居中书写（上下居中，左右居中），不宜左右居中书写的，可采取两端对齐的方式书写。

#figure(
  three-line-table(
    columns: 2,
    header: ([文件名], [描述]),
    [thuthesis.dtx], [模板的源文件，包括文档和注释],
    [thuthesis.cls], [模板文件],
    [thuthesis-\*.bst], [BibTeX 参考文献表样式文件],
  ),
  caption: [三线表示例],
) <tab:three-line>

若表中有附注，采用英文小写字母顺序编号，附注写在表的下方。推荐使用 #pkg[threeparttable] 宏包。

#three-part-table(
  caption: [带附注的表格示例],
  columns: 2,
  header: ([文件名], [描述]),
  rows: (
    ([thuthesis.dtx#tnote[a]], [模板的源文件，包括文档和注释]),
    ([thuthesis.cls#tnote[b]], [模板文件]),
    ([thuthesis-\*.bst], [BibTeX 参考文献表样式文件]),
  ),
  notes: (
    ("a", [可以通过 xelatex 编译生成模板的使用说明文档；使用 xetex 编译 #file-name[thuthesis.ins] 时则会从 #file-name[.dtx] 中去除掉文档和注释，得到精简的 #file-name[.cls] 文件。]),
    ("b", [更新模板时，一定要记得编译生成 #file-name[.cls] 文件，否则编译论文时载入的依然是旧版的模板。]),
  ),
) <tab:three-part-table>

如某个表需要转页接排，可以“续表”的形式另页打印，格式同前，只需在每页表序前加“续”字即可。续表均应重复表头。推荐使用 #pkg[longtable] 宏包。

#long-table(
  caption: [跨页长表格的表题],
  columns: 4,
  header: ([表头 1], [表头 2], [表头 3], [表头 4]),
  rows: (
    ([Row 1], [], [], []),
    ([Row 2], [], [], []),
    ([Row 3], [], [], []),
    ([Row 4], [], [], []),
    ([Row 5], [], [], []),
    ([Row 6], [], [], []),
    ([Row 7], [], [], []),
    ([Row 8], [], [], []),
    ([Row 9], [], [], []),
    ([Row 10], [], [], []),
  ),
) <tab:longtable>

== 算法

算法环境可以使用 #pkg[algorithms] 或者 #pkg[algorithm2e] 宏包。

#algorithm-block(
  title: [Calculate $y = x^n$],
)[
  #alg-require[$n >= 0$]
  #alg-ensure[$y = x^n$]
  #alg-line[$y <- 1$]
  #alg-line[$X <- x$]
  #alg-line[$N <- n$]
  #alg-line[#alg-kw[while] $N != 0$ #alg-kw[do]]
  #alg-line(indent: 1)[#alg-kw[if] $N$ is even #alg-kw[then]]
  #alg-line(indent: 2)[$X <- X times X$]
  #alg-line(indent: 2)[$N <- N \/ 2$]
  #alg-line(indent: 1)[#alg-kw[else] \{$N$ is odd\}]
  #alg-line(indent: 2)[$y <- y times X$]
  #alg-line(indent: 2)[$N <- N - 1$]
  #alg-line(indent: 1)[#alg-kw[end if]]
  #alg-line[#alg-kw[end while]]
] <alg1>
