// data/appendix.typ
// 附录示例（对应 data/appendix.tex，默认在 main.typ 中注释）

#import "../csust-thesis.typ": (
  three-line-table,
  uppi,
  symup,
  eqref,
  thucite,
  appendix-bibliography,
)

= 补充内容

附录是与论文内容密切相关、但编入正文又影响整篇论文编排的条理和逻辑性的资料，例如某些重要的数据表格、计算程序、统计表等，是论文主体的补充内容，可根据需要设置。

附录中的图、表、数学表达式、参考文献等另行编序号，与正文分开，一律用阿拉伯数字编码，但在数码前冠以附录的序号，例如“@fig:appendix-figure”，“@tab:appendix-table”，“式#eqref(<eq:appendix-equation>)”等。

== 插图

#figure(
  image("../figures/example-image-a.pdf", width: 60%),
  caption: [附录中的图片示例],
) <fig:appendix-figure>

== 表格

#figure(
  three-line-table(
    columns: 2,
    align: left + horizon,
    header: ([文件名], [描述]),
    [thuthesis.dtx], [模板的源文件，包括文档和注释],
    [thuthesis.cls], [模板文件],
    [thuthesis-\*.bst], [BibTeX 参考文献表样式文件],
    [thuthesis-\*.bbx], [BibLaTeX 参考文献表样式文件],
    [thuthesis-\*.cbx], [BibLaTeX 引用样式文件],
  ),
  caption: [附录中的表格示例],
) <tab:appendix-table>

== 数学表达式

$ 1 / (2 uppi symup(i)) integral_gamma f = sum_(k=1)^m n(gamma; a_k) cal(R)(f; a_k) $ <eq:appendix-equation>

== 文献引用

附录#thucite("dupont1974bone")中的参考文献引用#thucite("zhengkaiqing1987")示例#thucite("dupont1974bone", "zhengkaiqing1987")。

#appendix-bibliography()
