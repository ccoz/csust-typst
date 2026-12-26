// config.typ
// 论文基本信息与全局格式配置（对应 LaTeX 版本的 thusetup.tex）

#let thesis-config = (
  // 标题
  title: "自动驾驶汽车自监督点云预测算法改善及应用研究",
  title-en: "Research on the Improvement and Application of Self-Supervised Point Cloud Prediction Algorithms for Autonomous Vehicles",

  // 学位类别
  degree-category: "机械硕士",
  degree-category-en: "Master of Engineering",

  // 培养单位
  department: "汽车与机械工程学院",

  // 学科
  discipline: "机械工程",
  discipline-en: "Mechanical Engineering",

  // 姓名
  author: "冯荣英",
  author-en: "Feng Rongying",

  // 指导教师
  supervisor: "杜荣华, 教授",
  supervisor-en: "Professor Du Ronghua",

  // 副指导教师
  associate-supervisor: "高凯, 副教授",
  associate-supervisor-en: "Associate Professor Gao Kai",

  // 日期
  date: "2024-04",

  // 偶数页页眉文字
  even-header: "硕士学位论文",

  // 字体方案: "auto" | "windows" | "mac" | "ubuntu" | "fandol"
  // 可通过命令行覆盖：typst compile --input fontset=windows main.typ
  // - fandol: TeX Live 开源 Fandol 字体 + TeX Gyre（Linux 环境推荐，与 XeLaTeX fontset=fandol 完全一致）
  // - windows: Windows 系统宋体/黑体/楷体/仿宋 + Times New Roman（自动启用伪粗体匹配 XeLaTeX AutoFakeBold）
  // - mac: macOS 系统 Songti SC/Heiti SC/Kaiti SC/STFangsong + Times New Roman
  // - ubuntu: Noto Serif/Sans CJK SC + FandolKai/FandolFang + TeX Gyre
  // - auto: 跨平台字体回退链
  fontset: sys.inputs.at("fontset", default: "fandol"),

  // 数学字体: "xits" | "stix" | "libertinus" | "lm"（对应 thusetup.tex 的 math-font = xits）
  math-font: "xits",

  // 参考文献引用样式: "super"（上标顺序编码，默认）| "inline"（行内顺序编码）| "author-year"（著者-出版年制）
  cite-style: "super",

  // PDF 关键词元数据
  keywords: ("点云预测", "多目标检测与跟踪", "姿态预测", "轨迹预测"),
)
