#import "lib/lib.typ": *
#show: chapter-style.with(title: "研究预备课", info: info-paper)

= 文献
<文献>

== 通用文献库

#figure(
  table(
    columns: 5,
    align: center + horizon,
    inset: 3pt,
    stroke: table-three-line(rgb("000")),
    [国际通用], [国内对标], [类型], [多语言], [APP],
    [#link("https://scholar.google.com")[谷歌学术]], [#link("https://gfsoso.99lb.net")[谷粉学术]], [通用引擎], [✓], [×],
    [#link("https://sci-hub.se")[Sci-Hub]],
    [图书馆文献传递],
    [PDF 文献全文分享],
    [×],
    [#link("https://github.com/leovan/SciHubEVA")[✓]],

    [#link("https://zlibrary-asia.se")[Z-Library]],
    [],
    [电子图书分享],
    [✓],
    [#link("https://zlibrary-asia.se/soft/zlibrary-setup-latest.dmg")[✓]],

    [#link("https://zlib.pub")[ZLIB.PUB]], [], [电子图书分享], [×], [×],
  ),
  caption: "国内外主要通用文献库",
)

== 管理与阅读

#let data = csv("data/tools-literature.csv")
#figure(
  tableq(data, 4),
  caption: "文献管理软件",
  kind: table,
)

== 图像处理

#columns()[
  - 位图编辑器
    - 处理格式：png, jpeg
    - 适用场景：修图得
  #colbreak()
  - 矢量图编辑器
    - 处理格式：svg
    - 适用场景：图表排版、海报等
]

= 快捷键

== Windows 快捷键

#figure(
  table(
    columns: 3,
    align: center + horizon,
    inset: 3pt,
    stroke: table-three-line(rgb("000")),
    [功能键], [触发键], [功能],
    [#kbd("Ctrl")], [#kbd("A")], [全选],
    [#kbd("Ctrl")], [#kbd("C")], [复制],
    [#kbd("Ctrl")], [#kbd("V")], [粘贴],
    [#kbd("Ctrl")], [#kbd("X")], [剪切],
    [#kbd("Ctrl")], [#kbd("Y")], [重做],
    [#kbd("Ctrl")], [#kbd("Z")], [撤销],
    [#kbd("Ctrl + Alt")], [#kbd("Del")], [安全选项],
    [#kbd("Ctrl + Shift")], [#kbd("Esc")], [任务管理器],
    [#kbd("Alt")], [#kbd("F4")], [关闭窗口],
    [#kbd("Alt")], [#kbd("Tab")], [切换应用],
    [#kbd("Win")], [#kbd("←")], [窗口靠左分屏],
    [#kbd("Win")], [#kbd("→")], [窗口靠右分屏],
    [#kbd("Win")], [#kbd("D")], [显示桌面],
    [#kbd("Win")], [#kbd("Del")], [清空回收站（桌面）],
    [#kbd("Win")], [#kbd("E")], [文件资源管理器],
    [#kbd("Win")], [#kbd("I")], [系统设置],
    [#kbd("Win")], [#kbd("L")], [锁定屏幕],
    [#kbd("Win")], [#kbd("R")], [运行],
    [#kbd("Win")], [#kbd("S")], [搜索],
    [#kbd("Win")], [#kbd("Tab")], [任务视图],
    [#kbd("F2")], [], [重命名],
  ),
  caption: "Windows 系统快捷键",
)

== MacOS 快捷键

#figure(
  table(
    columns: 3,
    align: center + horizon,
    inset: 3pt,
    stroke: table-three-line(rgb("000")),
    [功能键], [触发键], [功能],
    [#kbd("Cmd")], [#kbd("A")], [全选],
    [#kbd("Cmd")], [#kbd("C")], [复制],
    [#kbd("Cmd")], [#kbd("H")], [隐藏应用],
    [#kbd("Cmd")], [#kbd("M")], [最小化窗口],
    [#kbd("Cmd")], [#kbd("Q")], [退出应用],
    [#kbd("Cmd")], [#kbd("Space")], [聚焦搜索（Spotlight）],
    [#kbd("Cmd")], [#kbd("Tab")], [切换应用],
    [#kbd("Cmd")], [#kbd("V")], [粘贴],
    [#kbd("Cmd + Option")], [#kbd("V")], [移动文件（访达中）],
    [#kbd("Cmd")], [#kbd("W")], [关闭窗口],
    [#kbd("Cmd")], [#kbd("X")], [剪切（文本）],
    [#kbd("Cmd")], [#kbd("Z")], [撤销],
    [#kbd("Cmd + Shift")], [#kbd("Z")], [重做],
    [#kbd("Cmd + Control")], [#kbd("Space")], [切换输入法],
    [#kbd("Cmd + Option")], [#kbd("Esc")], [强制退出],
    [#kbd("Cmd + Shift")], [#kbd("3")], [截取全屏],
    [#kbd("Cmd + Shift")], [#kbd("4")], [区域截图],
    [#kbd("Cmd + Shift")], [#kbd("5")], [截图与录屏工具栏],
  ),
  caption: "macOS 系统快捷键",
)

== VSCode 快捷键

#figure(
  table(
    columns: 3,
    align: center + horizon,
    inset: 3pt,
    stroke: table-three-line(rgb("000")),
    [功能键], [触发键], [功能],
    [#kbd("Cmd")], [#kbd("/")], [切换行注释],
    [#kbd("Cmd")], [#kbd("→")], [光标移动至行尾],
    [#kbd("Cmd")], [#kbd("D")], [选中下一个匹配项],
    [#kbd("Cmd")], [#kbd("F")], [查找],
    [#kbd("Cmd + Option")], [#kbd("F")], [替换],
    [#kbd("Cmd")], [#kbd("P")], [快速打开文件],
    [#kbd("Cmd + Shift")], [#kbd("P")], [打开命令面板],
    [#kbd("Cmd")], [#kbd("S")], [保存],
    [#kbd("Cmd")], [#kbd("Z")], [撤销],
    [#kbd("Cmd + Shift")], [#kbd("Z")], [重做],
    [#kbd("Cmd + Option")], [#kbd("↓")], [向下插入光标],
    [#kbd("Cmd + Shift")], [#kbd("K")], [删除整行],
    [#kbd("Cmd + Shift")], [#kbd("L")], [选中所有匹配项],
    [#kbd("Cmd + Shift")], [#kbd("V")], [Markdown 预览],
    [#kbd("Option")], [#kbd("↑")], [上移行],
    [#kbd("Option")], [#kbd("↓")], [下移行],
    [#kbd("Control")], [#kbd("`")], [打开集成终端],
    [#kbd("F1")], [], [打开命令面板],
  ),
  caption: "Visual Studio Code 快捷键（macOS）",
)

= 媒体处理

== 下载 YouTube 视频

+ 打开终端
+ 输入 `cd $HOME/Documents`
+ 输入 #raw("yt-dlp -N 50 --no-check-certificate \"视频链接\"", lang: "bash")
