#import "lib/lib.typ": *

#show: touying-quick.with(
  title: "编程设计",
  subtitle: "说清一件事，复用一套流程",
  info: info-skill,
  bgimg: bghexagon,
)

= 编程设计

== 开场提问

#align(center + horizon)[
  #set text(size: 28pt)

  同一件事，两个人问同一个模型。
  \
  \
  为什么别人问出来的结果更好？
]

== 三堂课，各管一段

#align(center + horizon)[
  #set text(size: 18pt)
  #tableq(
    (
      ([课程], [回答的问题], [交付物]),
      ([编程思维], [为什么要自动化], [一条能重放的命令]),
      ([编程环境], [在哪儿写，用什么写], [一层层配置文件]),
      ([*编程设计*], [怎么把意图说清，把流程留下], [提示词、工作流、Skill、分层图]),
    ),
    3,
    inset: (x: 0.7em, y: 0.3em),
  )
  \

  #set text(size: 18pt)
  前两课管的是*你和机器*，这一课管的是*你和 AI*。
]

== 一条主线：把对话变成接口

#columns()[
  #set text(size: 18pt)
  *对话是一次性的*

  - 每次都要重新解释背景与要求
  - 结果好坏取决于你当时的状态
  - 换个人、换一天，结果就不一样
  - 说过的经验留在聊天记录里，不再被调用

  #colbreak()

  *接口是可复用的*

  - 背景写在固定位置：角色、输入、约束
  - 输出有确定的形状，下游接得住
  - 同一份输入，换谁跑都差不多
  - 流程沉淀成 Skill，下次一句话调起
]
\

本课的目标不是「会聊天」，是*把话说成一份能被重复执行的规格*。

== 今日路线图·四个模块

#align(center + horizon)[
  #modgrid((
    (title: [模块一], topic: [提示词与工作流], note: [说清、拆开、验收]),
    (title: [模块二], topic: [Skill 是什么], note: [怎么用、怎么串]),
    (title: [模块三], topic: [写自己的 Skill], note: [何时写、怎么放]),
    (title: [模块四], topic: [代码里的分层], note: [流程与规则分开]),
  ))
  \

  #set text(size: 24pt)
  先学会*说清*，再学会*拆开*，最后才谈*复用* —— 代码里也一样。
]

== 今日所需

#[
  #set text(size: 24pt)

  - 一个能对话的 AI 客户端（本课以 WorkBuddy 为例）
  - 一个你反复做过的真实任务：写周报、改代码、查文献
  - 一份你现在正在用的提示词，越乱越好
  - 一个态度：*结果不好，先改自己的输入*
]

= 模块一 提示词与工作流

== 开场提问：你会怎么描述一件没说清的事

#align(center + horizon)[
  #set text(size: 28pt)

  「帮我写个总结。」
  \
  \
  这句话里，模型能*确定*的东西有几样？
  \
  \
  写什么、给谁看、多长、什么风格、能不能编？
]

== 同一件事，两种问法

#columns(2, gutter: 2em)[
  #set text(size: 16pt)

  *A：一句话交差*

  #[
    #set text(size: 14pt)
    ```text
    帮我总结一下这三段摘要。
    ```
  ]

  输出：

  #[
    #set text(size: 14pt)
    ```text
    本研究系统梳理了现有方法，取得丰硕成果，
    具有重要理论意义与广阔应用前景。
    ```
  ]

  #colbreak()
  #set text(size: 16pt)

  *B：四行说清*

  #[
    #set text(size: 14pt)
    ```text
    你是期刊编辑，按审稿标准读这三段摘要。
    任务：指出方法与结论不匹配之处。
    约束：只依据摘要，每条给出原句。
    输出：三条，每条不超过 30 字。
    ```
  ]

  输出：

  #[
    #set text(size: 14pt)
    ```text
    样本 300 例，却称可推广到所有设备：结论越界
    Dice 0.86 未给基线，提升多少无法判断
    结论写实时可用，全文未报单帧耗时
    ```
  ]
]

#v(10pt)

#align(center)[
  #set text(size: 16pt)
  同一个模型、同一段材料 —— 差的不是模型，是这四行*要求*。
]

== 五个部件：角色、任务、输入、约束、输出

#align(center + horizon)[
  #set text(size: 20pt)
  #tableq(
    (
      ([部件], [回答什么], [例子]),
      ([角色], [以什么身份处理], [你是期刊编辑，按审稿标准读]),
      ([任务], [要产出什么], [指出方法与结论不匹配之处]),
      ([输入], [依据什么], [附上的三段摘要]),
      ([约束], [边界在哪], [只依据摘要，不引入外部文献]),
      ([输出], [什么形状], [三条，每条不超过 30 字]),
    ),
    3,
    inset: (x: 0.7em, y: 0.3em),
  )
  \

  五样缺一样，模型就自己补一样 —— 补的那一样，通常不是你想要的。
]

== 把形容词换成可检验的条件

#align(center + horizon)[
  #set text(size: 16pt)
  #tableq(
    (
      ([你写的], [模型理解的], [改成]),
      ([简洁], [它认为的简洁], [不超过三条，每条 25 字内]),
      ([专业], [它认为的专业], [用领域术语，不解释基础概念]),
      ([详细一点], [篇幅翻倍], [每个结论后跟一条证据]),
      ([语气好一点], [不确定], [不用感叹号，不用「非常」]),
      ([结构清晰], [不确定], [分三级标题，每级不超过四条]),
    ),
    3,
    inset: (x: 0.7em, y: 0.3em),
  )
  \

  #set text(size: 18pt)
  *形容词是给人听的，条件才是给机器执行的。*
]

== 例子比解释更有用

#columns()[

  *说一百句「要简洁」，不如给一条反例*

  #[
    #set text(size: 14pt)
    ```text
    ✗ 本研究进行了深入探讨，取得丰硕成果。
    ✓ 300 例样本上，Dice 由 0.81 升至 0.86。
    ```
  ]

  模型靠模仿，不靠理解形容词。

  #[
    #set text(size: 16pt)
    反例还顺带划了界：什么算「不行」，它这次就知道了。
  ]

  #colbreak()

  *few-shot 的三个要点*

  - 一个正例加一个反例，胜过三个正例
  - 例子要覆盖边界：空输入、超长、字段缺失
  - 例子里的格式，就是输出的格式

  #[
    #set text(size: 14pt)
    #note[
      例子是*规格的一部分*：它比任何形容词都更接近你真正想要的东西。
    ]
  ]
]

== 说清「不要什么」

#columns()[

  *常见的越界*

  - 编造不存在的文献与数字
  - 擅自改动你给的原句
  - 结尾加一段「希望对你有所帮助」
  - 用加粗和小标题堆满整篇

  #colbreak()

  *写成硬约束*

  #[
    #set text(size: 14pt)
    ```text
    只用我给的资料，缺信息写「未提及」
    保留原文引用，改动处用 [改] 标出
    不要开场白与结束语，直接给结果
    不加粗，不用列表以外的小标题
    ```
  ]

  #[
    #set text(size: 14pt)
    #tip[
      正面要求决定下限，*禁止项决定上限*。
    ]
  ]
]

== 指定工具：解释器、检查器、格式化器

#columns()[

  *不指定，它只能猜*

  - 三套 Python 并存，它挑 PATH 里那套
  - 不点名检查器，它说「已完成」
  - 不点名格式化器，它自己重排
  - 不是它不听话，是提示词没写

  #colbreak()

  *写进提示词的四行*

  #[
    #set text(size: 14pt)
    ```text
    解释器：uv run python，依赖见 pyproject.toml
    检查器：uv run ruff check . 与 uv run ty check
    格式化器：uv run ruff format，不要手改缩进
    每条命令附退出码；非零就停下报错，不要跳过
    ```
  ]

  #[
    #set text(size: 14pt)
    #tip[
      三样写清，验收才有依据：它交的不只是结果，还有能重跑的命令。
    ]
  ]
]

== 一次只改一个变量

#columns()[

  *同时改三处，等于什么都没学*

  - 角色、约束、例子一起改，变好了也不知道是哪条起作用
  - 一次只动一处，才能知道该留什么
  - 输入与输出都要存下来，才有得比

  #colbreak()

  *一个可操作的做法*

  - 固定一份输入：同一段材料、同一个问题
  - 写三版，每版只差一个部件
  - 并排读输出，删掉没带来差别的那句
  - 留下的版本进仓库，不再靠记忆

  #[
    #set text(size: 14pt)
    #note[
      提示词也是代码：改动要能回滚，版本之间要能对比。
    ]
  ]
]

== 拼起来长什么样

#align(center)[
  #block(width: 84%)[
    #set text(size: 13pt)
    ```text
    你是期刊编辑，按审稿标准读这三段摘要。
    任务：指出方法与结论不匹配之处，每条给出原句。
    输入：附上的三段摘要，仅此为准。
    约束：
      只用我给的材料，缺信息写「未提及」
      保留原文引用，改动处用 [改] 标出
      不要开场白与结束语，直接给结果
    输出：
      一、结论：一句话
      二、问题：三条，原句 → 为什么不匹配
      三、未提及：需要作者补充的信息
    ```
  ]
]

#v(10pt)

#columns(2, gutter: 2em)[
  #set text(size: 16pt)

  - 五样齐了：身份、任务、输入、约束、输出
  - 硬约束单独占一段，越界最容易发生在这里

  #colbreak()
  #set text(size: 16pt)

  - 输出给了骨架，下游能直接接住
  - 把这几行存成文件、加一行 `description`，就是 Skill 的正文
]

== 提问：一次说不完的任务怎么办

#align(center + horizon)[
  #set text(size: 28pt)

  「把这个项目的实验结果整理成一份报告。」
  \
  \
  模型一次做得完吗？做到哪一步，算*对*？
]

== 先要计划，再要执行

#columns()[

  *一句话就动手的代价*

  - 它按自己的理解选了结构
  - 中间某步理解错，后面全歪
  - 你拿到成品才发现方向不对
  - 返工的成本远高于先问一句

  #colbreak()

  *先要一份计划*

  #[
    #set text(size: 14pt)
    ```text
    先不要写正文。列出你打算怎么做：
    步骤、每步的输入与产出、你不确定的地方。
    等我确认后再执行。
    ```
  ]

  - 计划是给你审查的，不是给它看的
  - 确认之后一步步执行，别一口气跑完
]

== 拆成可验收的小步

#columns()[

  *粒度：一步一件事*

  - 读数据、算指标、写结论，各自成步
  - 每步都有可检查的产出：一张表、一段话
  - 每步的输入就是上一步的产出
  - 一步错了，只重跑这一步

  #colbreak()

  *判据：能回答「这步对了吗」*

  - 答不上来，说明这步还太大
  - 例：从「写报告」拆到「列出三张待填的表」
  - 再拆到「每张表的列名与单位」

  #[
    #set text(size: 14pt)
    #tip[
      拆步不是为了让它更聪明，是为了让你能在*中途叫停*。
    ]
  ]
]

== 让输出能被下游接住

#columns()[

  *什么叫接得住*

  - 下游是人：一眼看出结论与依据
  - 下游是代码：字段名与类型固定
  - 下游是下一轮对话：不带「如上所述」这类指代

  #colbreak()

  *先给一个固定形状*

  #[
    #set text(size: 14pt)
    ```text
    一、结论：一句话
    二、依据：三条，各附数据来源
    三、未解决：仍需人工判断的部分
    ```
  ]

  - 表格优于长段落：列名就是字段名
  - 要它只输出 JSON 时，先给空模板
]

#v(10pt)

#align(center)[
  #set text(size: 16pt)
  *现在做*：把你手上那份提示词按「拼起来」的形状改一版，存进仓库。
]

= 模块二 Skill 是什么、怎么用

== 开场提问：同一套流程，你做过第几遍了

#align(center + horizon)[
  #set text(size: 28pt)

  查文献、读 PDF、按模板写成综述 ——
  \
  \
  这个月你做了几遍？每一遍都*从头解释*吗？
]

== 提示词、Skill、工具，三者各管什么

#align(center + horizon)[
  #tableq(
    (
      ([东西], [是什么], [解决什么]),
      ([提示词], [一次对话里的输入], [这一次说清楚]),
      ([Skill], [一份写给 Agent 的说明书与资源], [同一套流程不用重说]),
      ([工具], [外部系统的能力接口], [让它读得到你的数据]),
    ),
    3,
    inset: (x: 0.7em, y: 0.3em),
  )
  \

  #set text(size: 20pt)
  提示词管*这一次*，Skill 管*这一类*，工具管*够不够得着*。
]

== 一个 Skill 的构成

#columns()[
  #set text(size: 16pt)

  #[
    #set text(size: 14pt)
    ```text
    my-skill/
      SKILL.md        # 元数据 + 指令
      references/     # 需要时才读的长文
      scripts/        # 可执行的脚本
      assets/         # 模板与示例
    ```
  ]

  只有 `SKILL.md` 必读，其余按需加载。

  #colbreak()
  #set text(size: 16pt)

  #[
    #set text(size: 14pt)
    ```markdown
    ---
    name: my-skill
    description: 什么时候该用它，一句话说清
    ---

    # 标题
    具体怎么做：步骤、判据、常见坑。
    ```
  ]

  - 目录名与 `name` 必须一致，否则不加载
  - 正文写给 Agent 看，不是写给读者看
]

== 触发靠描述，不靠列举

#columns()[

  *Agent 怎么决定用不用它*

  - 启动时只看到每个 Skill 的 `name` 与 `description`
  - 判断依据是「这次任务像不像描述里说的」
  - 正文写得再好，描述没写对也不会被调起

  #colbreak()

  *描述怎么写*

  #[
    #set text(size: 14pt)
    ```text
    description: 把 PDF 论文转成可交互的机制图；
    用户说「讲讲这篇的方法」「画个流程图」时使用。
    ```
  ]

  - 写「什么时候用」，不是「它有多强」
  - 带上用户的说法，而不只是术语

  #[
    #set text(size: 14pt)
    #warning[
      描述是*触发器*，不是广告词。
    ]
  ]
]

== 提问：装了一堆，真用上的有几个

#align(center + horizon)[
  #set text(size: 28pt)

  你装了多少个 Skill？\
  \
  上个星期真正用上的，有几个？
]

== 发现与安装：三种来源

#columns()[

  *三种来源*

  - 市场安装：搜到、装上，随客户端更新
  - 本地目录：整个文件夹放进 skills 目录
  - 链接接入：把仓库目录以链接方式挂进来

  #colbreak()

  *装之前的四个判断*

  - 描述有没有说清「什么时候用」
  - 有没有脚本要执行、要什么权限
  - 谁维护、多久没更新
  - 装完先跑一个最小例子

  #[
    #set text(size: 14pt)
    #warning[
      来源不明的 Skill 等于让陌生人往你的机器里写指令。
    ]
  ]
]

== 显式点名与自动匹配

#columns()[

  *自动匹配*

  - 你只说任务，Agent 自己挑
  - 适合描述写得准、场景好认的
  - 相似 Skill 一多，就会挑错

  #colbreak()

  *显式点名*

  - 直接说「用 xxx 这个 Skill 做」
  - 适合流程长、要求固定的任务
  - 也可以在任务描述里带上它的关键词

  #[
    #set text(size: 14pt)
    #note[
      不确定它会不会被调起时，*点名*；确认稳定之后，再交给自动。
    ]
  ]
]

== 把多个 Skill 串成一条链

#columns()[

  *串联的两种写法*

  - 一次说全：先 A 后 B，A 的产出作 B 的输入
  - 分步确认：A 做完你看一眼，再叫 B
  - 链长用分步，链短用一次说全

  #colbreak()

  *串的时候注意*

  - 两个 Skill 改同一份文件会互相覆盖
  - 各自的输出格式要能对接
  - 中间产物存成文件，别只留在对话里
  - 失败了从断点重来，不要整条重跑
]

== 验收：怎么知道它真的生效了

#columns()[
  #set text(size: 16pt)

  *三种证据*

  - 行为：输出里出现只有它才要求的字段
  - 痕迹：它读了 `references` 下的文件、跑了 `scripts`
  - 复现：换一个同类任务，仍走同一套步骤

  #colbreak()
  #set text(size: 16pt)

  *不算证据的*

  - 它说「我正在使用 xxx Skill」
  - 输出比平时长
  - 你的话被它复述了一遍

  #[
    #set text(size: 14pt)
    #warning[
      模型会声称自己在用某个工具，那不构成证据。
    ]
  ]
]

== 谁来判断对错

#columns(2, gutter: 1.6em)[
  #set text(size: 16pt)

  *先让它自查：三种问法*

  #[
    #set text(size: 14pt)
    ```text
    逐条对照我的要求，指出没做到的地方
    找出这段里没有依据的句子
    如果这段是错的，最可能错在哪
    ```
  ]

  - 换个角度重读，能看出局部矛盾
  - 问法要对着具体条目，泛泛问「对吗」没用
  - 它很少承认自己编了 —— 这是自查的上限

  #[
    #set text(size: 14pt)
    #note[
      自查是过滤器，不是担保。
    ]
  ]

  #colbreak()
  #set text(size: 16pt)

  *最后仍要人看：四个点*

  - 事实与数字：模型最容易在这里编
  - 引用与出处：它能给出格式正确的假文献
  - 对外发布：邮件、提交、上线
  - 不可逆操作：删文件、改配置

  #[
    #set text(size: 14pt)
    #warning[
      让它起草，不要让它替你*签字*。
    ]
  ]
]

#v(10pt)

#align(center)[
  #set text(size: 16pt)
  其余 —— 格式整理、批量改写、抽字段 —— 尽管放手。
  \
  *现在做*：挑一个你用过的 Skill，先验它生效，再验它的一条结论。
]

= 模块三 写一个自己的 Skill

== 开场提问：你的经验，别人能不能直接拿去用

#align(center + horizon)[
  #set text(size: 28pt)

  你踩过的那些坑 —— 字体路径、编码、某个参数的含义 ——
  \
  \
  现在还只存在*你的脑子*里吗？
]

== 什么时候才值得写一个 Skill

#columns()[

  *值得*

  - 同一套流程做过三遍以上
  - 步骤固定，判据明确
  - 有可复用的模板、脚本或清单
  - 别人或另一个 Agent 也能照着做

  #colbreak()

  *不值得*

  - 只做一次的探索
  - 每次都要重新判断，没有稳定步骤
  - 只是几句偏好，写进提示词就够
  - 连你自己都说不清「做到什么算完成」

  #[
    #set text(size: 14pt)
    #tip[
      Skill 把经验变成资产，前提是经验已经*稳定*。
    ]
  ]
]

== SKILL.md 的三段结构

#columns()[

  *三段各管一件事*

  - 元数据：`name` 与 `description`，决定能否被找到
  - 指令：步骤、判据、常见坑，决定做得对不对
  - 边界：什么时候不该用它，决定会不会被误用

  #colbreak()

  *写作顺序*

  - 先写 `description`：一句话说清触发场景
  - 再写步骤：编号、可执行、每步有产出
  - 最后补坑：把你踩过的写进去
  - 判据跟着步骤走，不要堆在文末
]

== 写给 Agent 读，不是写给人读

#align(center + horizon)[
  #set text(size: 16pt)
  #tableq(
    (
      ([人读的写法], [Agent 读的写法]),
      ([本文介绍了……的背景], [当用户要求……时，执行以下步骤]),
      ([需要注意的是……], [不要做 X，因为会 Y]),
      ([可以选择 A 或 B], [默认用 A；仅当 B 成立时用 B]),
      ([详见文档], [读 `references/xxx.md` 的第 2 节]),
    ),
    (0.9fr, 1.1fr),
    inset: (x: 0.7em, y: 0.3em),
  )
  \

  祈使句、可执行、带判据；不要铺垫、不要修辞、不要「众所周知」。
]

== 把脚本与模板一起打包

#columns()[

  *什么时候该放脚本*

  - 步骤里出现「运行某条命令」
  - 有确定性计算，不该让模型猜
  - 需要重复处理一批文件
  - 脚本要能在没网的机器上跑

  #colbreak()

  #[
    #set text(size: 14pt)
    ```text
    my-skill/
      SKILL.md
      scripts/check.py
      references/format.md
      assets/template.docx
    ```
  ]

  - 在 `SKILL.md` 里写清「何时读哪个文件」
  - 解释器、检查器、格式化器也写进去，别留给它猜
  - 路径相对 Skill 根，不写绝对路径
]

== 单一真源：Skill 该住在哪

#columns()[

  *三种放法*

  - 只放本地 skills 目录：简单，换机器就没了
  - 只放仓库：能版本管理，改了不生效
  - 仓库加链接：仓库是唯一真源，链接让它生效

  #colbreak()

  *链接的要点*

  - 链接指向目录，不是复制一份
  - 改仓库里的文件，等于改生效的那份
  - 目录名与 `name` 必须一致
  - 换机器：克隆仓库，重建链接，两步

  #[
    #set text(size: 14pt)
    #note[
      能进版本库的经验才是资产，其余都只是缓存。
    ]
  ]
]

== 三个常见反模式

#align(center + horizon)[
  #tableq(
    (
      ([反模式], [症状], [改法]),
      ([百科式], [把所有背景塞进 SKILL.md], [只留判据，长文放 refs]),
      ([含糊式], [描述写「一个很有用的工具」], [写清场景与用户的说法]),
      ([无门控], [做完不知道对不对], [每步给一条可检查的判据]),
    ),
    3,
    inset: (x: 0.7em, y: 0.3em),
  )
  \

  #set text(size: 18pt)
  写 Skill 的时间，一半应该花在 `description` 上。

  #v(8pt)

  #set text(size: 16pt)
  *现在做*：挑一个你重复做过的流程，先只写它的 `description` 一行。
]

= 模块四 同一套分法，用在代码里

== 开场提问：这段 if 该写在哪

#align(center + horizon)[
  #set text(size: 28pt)

  「余额不足，拒绝退款。」
  \
  \
  这句判断，该写在*处理请求的函数*里，\
  还是写在*判断规则的模块*里？
]

== 四类角色，一条调用链

#align(center + horizon)[
  #let archbox(name, role, tone) = block(
    fill: tone.fill,
    stroke: tone.stroke,
    inset: (x: 12pt, y: 6pt),
    radius: 12pt,
    width: 100%,
    align(center)[
      #set text(size: 16pt)
      *#name* —— #role
    ],
  )
  #let archarrow() = text(size: 20pt, fill: rgb("#7A7A7A"))[↓]

  #block(
    width: 90%,
    stack(
      dir: ttb,
      spacing: 4pt,
      align(center, block(width: 46%, archbox([api], [前端调用], modtones.at(0)))),
      align(center, archarrow()),
      align(center, block(width: 66%, archbox([service], [编排流程], modtones.at(1)))),
      grid(
        columns: (1fr, 1fr),
        gutter: (5em, 0pt),
        align(center, archarrow()),
        align(center, archarrow()),
      ),
      grid(
        columns: (1fr, 1fr),
        gutter: (5em, 0pt),
        align(center, block(width: 86%, archbox([domain], [领域规则], modtones.at(2)))),
        align(center, block(width: 86%, archbox([db], [操作数据库], modtones.at(3)))),
      ),
    ),
  )
  #v(8pt)
  #align(center)[
    #set text(size: 16pt)
    `api` 调 `service`，`service` 调 `domain` 与 `db` —— 没有谁绕过编排。
  ]
  #align(center)[
    #set text(size: 16pt)
    `db` 实现的接口声明在 `domain` 侧：这条反向依赖由接口挡住。
  ]
]

== 两端：api 与 db

#columns()[
  #set text(size: 16pt)

  *api —— 前端调用，接入层*

  把外部请求翻成用例调用，再把结果翻回契约。

  - 该做：协议适配、身份与权限校验、入参校验、错误码映射、序列化、幂等键
  - 不该做：业务判断、跨资源的流程控制、直接拼 SQL 或碰 ORM
  - 判据：换一种传输协议，业务逻辑一行都不用改

  #colbreak()
  #set text(size: 16pt)

  *db —— 操作数据库，持久化访问*

  在对象与存储之间转换，管住读写细节。

  - 该做：CRUD、查询条件组装、索引友好、连接与批量、存储层的事务原语
  - 不该做：业务规则校验（余额不能为负）、跨聚合的流程
  - 判据：把关系库换成文档库，改动止步于这一层
]

== 流程与规则：service 与 domain

#columns()[
  #set text(size: 16pt)

  *service —— 编排流程，用例层*

  唯一知道「一次动作由哪些步骤组成」的地方。

  - 该做：按顺序与条件调用、划分事务边界、补偿与重试、发布事件、并发与锁粒度
  - 不该做：具体的判断逻辑（下沉到 `domain`）、HTTP 细节
  - 判据：方法名是一句业务话（下单、退款、审批），读起来像流程说明

  #colbreak()
  #set text(size: 16pt)

  *domain —— 领域规则，领域层*

  最稳定、也最该被单独测试的部分。

  - 该做：实体与值对象的约束、状态迁移合法性、计价与权限判断、事件定义
  - 不该做：任何 IO —— 不查库、不发请求、不读配置、不打日志
  - 判据：不启数据库、不启框架，纯内存就能跑完全部单测
]

== 为什么是这几个箭头

#columns()[
  #set text(size: 16pt)

  *只有 `api` 碰得到外面*

  - `api` 调 `service`：它只做翻译，不做决定
  - `api` 直连 `db` 是一条绕过编排的捷径
  - 同一条规则会被复制进每个接口，改一处漏三处
  - 事务、审计、限流、事件，只有 `service` 一个挂载点

  #colbreak()
  #set text(size: 16pt)

  *`service` 往下分两路，`domain` 没有出边*

  - 判断归 `domain`，存取归 `db`，顺序与事务留在 `service`
  - `service` 只认接口：换库、换协议，它不必改
  - `domain` 只回答「业务上是否允许」，无 IO、无出边
  - `db` 实现的接口声明在领域侧 —— 依赖倒置，`domain` 不必知道 `db`
]

== 这条链路换来的五个性质

#align(center + horizon)[
  #set text(size: 16pt)
  #tableq(
    (
      ([性质], [来源]),
      ([可测试], [`domain` 无 IO，纯内存即可覆盖全部规则分支]),
      ([可替换], [换存储只改 `db`，换协议只改 `api`]),
      ([可演进], [新增接口不动领域模型，新增规则不改调用方]),
      ([事务清晰], [边界唯一地落在 `service`，不散在接口或 DAO 里]),
      ([故障可定位], [规则错→`domain`，流程错→`service`，数据错→`db`，契约错→`api`]),
    ),
    (0.32fr, 1.68fr),
    inset: (x: 0.7em, y: 0.3em),
  )
]

== 五种退化形态

#align(center + horizon)[
  #set text(size: 16pt)
  #tableq(
    (
      ([退化], [在代码里长什么样]),
      ([短路], [`api` 里直接查库或写 SQL，同一校验在多个接口重复出现]),
      ([规则外泄], [`domain` 里 `import` 了 ORM 实体或 HTTP 客户端，领域单测必须起容器]),
      ([贫血编排], [`service` 只剩一行 `return repo.xxx()`，流程知识散在 `api` 与 `db` 两端]),
      ([双向依赖], [`api` 与 `service` 互相回调，成环后任何一层都无法独立发布]),
      ([编排过重], [`service` 里堆满 `if/else` 业务判断，判断本该属于 `domain`]),
    ),
    (auto, auto),
    inset: (x: 0.7em, y: 0.3em),
  )
  \
  #set text(size: 16pt)
  五种退化指向同一件事：*流程与规则又糊在一起了*。
]

== 换个名字，还是这个模型

#align(center + horizon)[
  #set text(size: 16pt)
  #tableq(
    (
      ([本模型], [Clean / Hexagonal], [DDD 分层], [MVC]),
      ([`api`], [入站适配器], [接口层 / 用户界面层], [Controller]),
      ([`db`], [出站适配器], [基础设施层], [Model 的持久化部分]),
      ([`service`], [用例 Use Case], [应用层], [（MVC 没有）]),
      ([`domain`], [实体 / 内层核心], [领域层], [Model 的业务部分]),
    ),
    4,
    inset: (x: 0.7em, y: 0.3em),
  )
  \

  #set text(size: 16pt)
  MVC 把流程与规则一起塞进 Model；这里拆成两层 ——\
  *流程会变，规则相对稳定，变化频率不同就该分开。*
]

== 落地清单

#columns()[
  #set text(size: 16pt)
  #set list(marker: [□])

  - 任意 `api` 处理函数里，没有 SQL、ORM 调用或跨表事务
  - 任意 `domain` 文件里，没有 IO 相关的 `import`
  - 每个 `service` 方法能用一句业务话命名，方法体里没有业务判断常量

  #colbreak()
  #set text(size: 16pt)
  #set list(marker: [□])

  - `db` 的每个方法都能换成另一种存储实现，而不触碰上层
  - 依赖图上不存在环，`domain` 的出度为 0
  - 新增一个接口时，`domain` 与 `db` 的改动量为 0 或接近 0
]

#v(12pt)

#align(center)[
  #set text(size: 16pt)
  *课后作业*：拿你手上一个真项目，画出这四层、标出所有环 —— 找不到环，说明它已经够干净。
]

= 小结

== 掌握度自查

#columns(2, gutter: 1.5em)[
  #set text(size: 16pt)

  *提示词*

  - ✓ 五个部件一口气说全
  - ✓ 把三个形容词换成可检验条件
  - ✓ 一次只改一个变量，留版本

  #v(6pt)
  *工作流*

  - ✓ 先要计划，再让它执行
  - ✓ 拆到能用一句话验收的粒度
  - ✓ 输出带固定骨架，下游接得住

  #v(10pt)
  #set text(size: 16pt)
  检验只有一条：*换个人照做，\
  能否得到同样的结果*。

  #colbreak()
  #set text(size: 16pt)

  *Skill 是什么、怎么用*

  - ✓ 分清提示词、Skill、工具
  - ✓ 从三种来源装一个，并验收生效
  - ✓ 把两个 Skill 串成一条链
  - ✓ 知道哪些结论仍要人看

  #v(6pt)
  *写自己的*

  - ✓ 写出可被触发的 `description`
  - ✓ 步骤里带判据，坑写在坑边上
  - ✓ 用链接接到仓库，保持单一真源

  #v(6pt)
  *代码里的分层*

  - ✓ 说清四类角色各自不该做什么
  - ✓ 看到一个 `if`，判断它该住哪一层
  - ✓ 在依赖图上找环，确认 `domain` 出度为 0
]

== 带回家的一句话

#align(center + horizon)[
  #set text(size: 24pt)

  提示词是*这一次*的说清，\
  Skill 是*下一次*的复用。
  \
  \
  先学会说清，再谈复用；\
  先让它被找到，再让它变聪明。
]
