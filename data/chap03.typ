// data/chap03.typ
// 第 3 章 数学符号和公式（对应 data/chap03.tex）

#import "../csust-thesis.typ": (
  cs,
  env,
  pkg,
  code-inline,
  TeX-logo,
  increment,
  uppi,
  symup,
  symbf,
  symbfsf,
  dif,
  SI,
  si,
  SIrange,
  eqref,
  align-equations,
  theorem,
  proof,
)

= 数学符号和公式

== 数学符号

中文论文的数学符号默认遵循 GB/T 3102.11—1993《物理科学和技术中使用的数学符号》#footnote[原 GB 3102.11—1993，自 2017 年 3 月 23 日起，该标准转为推荐性标准。]。该标准参照采纳 ISO 31-11:1992 #footnote[目前已更新为 ISO 80000-2:2019。]，但是与 #TeX-logo 默认的美国数学学会（AMS）的符号习惯有所区别。具体地来说主要有以下差异：
+ 大写希腊字母默认为斜体，如
  #math.equation(block: true, numbering: none)[$ Gamma Delta Theta Lambda Xi Pi Sigma Upsilon Phi Psi Omega. $]
  注意有限增量符号 $increment$ 固定使用正体，模板提供了 #cs[increment] 命令。
+ 小于等于号和大于等于号使用倾斜的字形 $<=$、$>=$。
+ 积分号使用正体，比如 $integral$、$integral.cont$。
+ 偏微分符号 $partial$ 使用正体。
+ 省略号 #cs[dots] 按照中文的习惯固定居中，比如
  #math.equation(block: true, numbering: none)[$ 1, 2, dots, n quad 1 + 2 + dots + n. $]
+ 实部 $Re$ 和虚部 $Im$ 的字体使用罗马体。

以上数学符号样式的差异可以在模板中统一设置。另外国标还有一些与 AMS 不同的符号使用习惯，需要用户在写作时进行处理：
+ 数学常数和特殊函数名用正体，如
  #math.equation(block: true, numbering: none)[$ uppi = 3.14 dots; quad symup(i)^2 = -1; quad symup(e) = lim_(n -> infinity) (1 + 1/n)^n. $]
+ 微分号使用正体，比如 $dif y \/ dif x$。
+ 向量、矩阵和张量用粗斜体（#cs[symbf]），如 $symbf(x)$、$symbf(Sigma)$、$symbfsf(T)$。
+ 自然对数用 $ln x$ 不用 $log x$。

英文论文的数学符号使用 #TeX-logo 默认的样式。如果有必要，也可以通过设置 #code-inline[math-style] 选择数学符号样式。

关于量和单位推荐使用 #link("http://mirrors.ctan.org/macros/latex/contrib/siunitx/siunitx.pdf")[#pkg[siunitx]] 宏包，可以方便地处理希腊字母以及数字与单位之间的空白，比如：#SI[$6.4 times 10^6$][m]，#SI[9][µm]，#si[kg#h(0.167em)m#h(0.167em)s#super[\u{2212}1]]，#SIrange[10][20][°C]。

== 数学公式

数学公式可以使用 #env[equation] 和 #env[equation\*] 环境。注意数学公式的引用应前后带括号，通常使用 #cs[eqref] 命令，比如式#eqref(<eq:example>)。
$ 1 / (2 uppi symup(i)) integral_gamma f = sum_(k=1)^m n(gamma; a_k) cal(R)(f; a_k). $ <eq:example>

多行公式尽可能在“=”处对齐，推荐使用 #env[align] 环境。
#align-equations(
  ($a$, ($=$, $b + c + d + e$)),
  ([], ($=$, $f + g$)),
)

== 数学定理

定理环境的格式可以使用 #pkg[amsthm] 或者 #pkg[ntheorem] 宏包配置。用户在导言区载入这两者之一后，模板会自动配置 #env[theorem]、#env[proof] 等环境。

#theorem(title: [Lindeberg–Lévy 中心极限定理])[
  设随机变量 $X_1, X_2, dots, X_n$ 独立同分布，且具有期望 $mu$ 和有限的方差 $sigma^2 != 0$，记 $overline(X)_n = 1/n sum_(i+1)^n X_i$，则
  $ lim_(n -> infinity) P ((sqrt(n)(overline(X)_n - mu)) / sigma <= z) = Phi(z), $
  其中 $Phi(z)$ 是标准正态分布的分布函数。
]
#proof[
  Trivial.
]

同时模板还提供了 #env[assumption]、#env[definition]、#env[proposition]、#env[lemma]、#env[theorem]、#env[axiom]、#env[corollary]、#env[exercise]、#env[example]、#env[remar]、#env[problem]、#env[conjecture] 这些相关的环境。
