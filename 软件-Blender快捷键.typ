#import "lib/lib.typ": *
#show: touying-quick.with(
  title: "Blender 快捷键",
  info: info-skill,
)

== 读表须知<touying:hidden>

#[
  #set text(size: 16pt)

  - 键位基准：表中一律是 Windows / Linux 键位；macOS 上把 #kbd("Ctrl") 换成 #kbd("Cmd")、#kbd("Alt") 换成 #kbd("Option")。

  - 键位版本：对照 Blender 5.0.1 默认键位整理，改过映射的以自己偏好设置为准。

  - 三列怎么看：触发键是要按的主键，功能键是要同时按住的修饰键（空着表示直接按），作用说明这组键做什么；触发键里的 `A | B` 表示两个键任选其一。

  - 同一颗键含义不同：例如 #kbd("H") 在物体模式是隐藏选中，在节点编辑器是折叠节点，在大纲视图是隐藏条目。

  - 数据来源：#link("https://blenderzen.com/shortcuts/")[blenderzen.com/shortcuts]，按分组重排并补入《Blender 基础》一讲的中文描述。
]

= 视图与导航

== 视图、光标与摄像机

#columns()[
  #set text(size: 16pt)
  === 工具 Tools
  #key3(csv("data/blender/blender-keys-view-tools.csv"))

  === 鼠标 Mouse
  #key3(csv("data/blender/blender-keys-view-mouse.csv"))

  #colbreak()

  === 导航 Navigation
  #key3(csv("data/blender/blender-keys-view-navigation.csv"))
]

#pagebreak()

#columns()[
  #set text(size: 16pt)
  === 3D 光标 3D Cursor
  #key3(csv("data/blender/blender-keys-view-3d-cursor.csv"))

  === 摄像机 Camera
  #key3(csv("data/blender/blender-keys-view-camera.csv"))

  #colbreak()

  === 视图 Views
  #key3(csv("data/blender/blender-keys-view-views.csv"))
]

= 建模

== 物体模式

#columns()[
  #set text(size: 16pt)
  === 菜单 Menus
  #key3(csv("data/blender/blender-keys-object-menus.csv"))

  #colbreak()

  === 选择 Select
  #key3(csv("data/blender/blender-keys-object-select.csv"))
]

#pagebreak()

#columns()[
  #set text(size: 16pt)
  === 编辑物体 Edit objects
  #key3(csv("data/blender/blender-keys-object-edit-objects.csv"))

  #colbreak()

  === 显示 Display
  #key3(csv("data/blender/blender-keys-object-display.csv"))
]

#pagebreak()

#columns()[
  #set text(size: 16pt)
  === 吸附与比例编辑 Snap
  #key3(csv("data/blender/blender-keys-object-snap.csv"))
]

== 编辑模式

#columns()[
  #set text(size: 16pt)
  === 选择 Select
  #key3(csv("data/blender/blender-keys-edit-select.csv"))

  #colbreak()

  === 构建 Build
  #key3(csv("data/blender/blender-keys-edit-build.csv"))
]

#pagebreak()

#columns()[
  #set text(size: 16pt)
  === 更改 Change
  #key3(csv("data/blender/blender-keys-edit-change.csv"))

  #colbreak()

  === 菜单 Menus
  #key3(csv("data/blender/blender-keys-edit-menus.csv"))
]

#pagebreak()

#columns()[
  #set text(size: 16pt)
  === 清理 Clean up
  #key3(csv("data/blender/blender-keys-edit-clean-up.csv"))
]

== 雕刻模式

#columns()[
  #set text(size: 16pt)
  === 笔刷 Brushes
  #key3(csv("data/blender/blender-keys-sculpt-brushes.csv"))

  #colbreak()

  === 笔刷设置 Brush settings
  #key3(csv("data/blender/blender-keys-sculpt-brush-settings.csv"))

  #colbreak()
  === 遮罩 Mask
  #key3(csv("data/blender/blender-keys-sculpt-mask.csv"))
]

#pagebreak()

#columns()[
  #set text(size: 16pt)
  === 面组 Face sets
  #key3(csv("data/blender/blender-keys-sculpt-face-sets.csv"))

  === 显示 Show / hide
  #key3(csv("data/blender/blender-keys-sculpt-show-hide.csv"))

  #colbreak()

  === 分辨率 Resolution
  #key3(csv("data/blender/blender-keys-sculpt-resolution.csv"))
]

== UV 编辑器

#columns()[
  #set text(size: 16pt)
  === 选择 Select
  #key3(csv("data/blender/blender-keys-uv-select.csv"))

  === 展开与编辑 Unwrap & edit
  #key3(csv("data/blender/blender-keys-uv-unwrap-edit.csv"))
]

#pagebreak()

#columns()[
  #set text(size: 16pt)
  === 移动与视图 Move & view
  #key3(csv("data/blender/blender-keys-uv-move-view.csv"))
]

== 纹理绘制

#columns()[
  #set text(size: 16pt)
  === 笔刷 Brush
  #key3(csv("data/blender/blender-keys-paint-brush.csv"))

  #colbreak()

  === 笔触与遮罩 Stroke & mask
  #key3(csv("data/blender/blender-keys-paint-stroke-mask.csv"))
]

== 节点编辑器

#columns()[
  #set text(size: 16pt)
  === 添加与编辑 Add & edit
  #key3(csv("data/blender/blender-keys-node-add-edit.csv"))

  #colbreak()

  === 连线 Links
  #key3(csv("data/blender/blender-keys-node-links.csv"))
]

#pagebreak()

#columns()[
  #set text(size: 16pt)
  === 框架与组 Frames & groups
  #key3(csv("data/blender/blender-keys-node-frames-groups.csv"))

  #colbreak()

  === 选择与视图 Select & view
  #key3(csv("data/blender/blender-keys-node-select-view.csv"))
]

= 动画与视频

== 动画与关键帧

#columns()[
  #set text(size: 16pt)
  === 关键帧与播放 Keys & playback
  #key3(csv("data/blender/blender-keys-anim-keys-playback.csv"))

  #colbreak()

  === 蜡笔 Grease pencil
  #key3(csv("data/blender/blender-keys-anim-grease-pencil.csv"))
]

== 时间轴、摄影表与曲线编辑器

#columns()[
  #set text(size: 16pt)
  === 播放与帧 Play & frames
  #key3(csv("data/blender/blender-keys-timeline-play-frames.csv"))

  #colbreak()

  === 关键帧 Keyframes
  #key3(csv("data/blender/blender-keys-timeline-keyframes.csv"))
]

#pagebreak()

#columns()[
  #set text(size: 16pt)
  === 选择与移动关键帧 Select & move keys
  #key3(csv("data/blender/blender-keys-timeline-select-move-keys.csv"))

  #colbreak()

  === 曲线编辑器 Graph editor
  #key3(csv("data/blender/blender-keys-timeline-graph-editor.csv"))
]

== 视频序列编辑器

#columns()[
  #set text(size: 16pt)
  === 选择 Selection
  #key3(csv("data/blender/blender-keys-vse-selection.csv"))

  #colbreak()

  === 播放 Playback
  #key3(csv("data/blender/blender-keys-vse-playback.csv"))
]

#pagebreak()

#columns()[
  #set text(size: 16pt)
  === 片段 Strips
  #key3(csv("data/blender/blender-keys-vse-strips.csv"))

  #colbreak()

  === 标记与界面 Markers
  #key3(csv("data/blender/blender-keys-vse-markers.csv"))
]

= 界面与脚本

== 大纲视图

#columns()[
  #set text(size: 16pt)
  === 选择与查找 Select & find
  #key3(csv("data/blender/blender-keys-outliner-select-find.csv"))

  #colbreak()

  === 组织 Organise
  #key3(csv("data/blender/blender-keys-outliner-organise.csv"))
]

== 集合与文件

#columns()[
  #set text(size: 16pt)
  === 集合 Collections
  #key3(csv("data/blender/blender-keys-file-collections.csv"))

  #colbreak()

  === 文件与通用 General
  #key3(csv("data/blender/blender-keys-file-general.csv"))
]

== 编辑器切换

#columns()[
  #set text(size: 16pt)
  === 功能键 Function keys
  #key3(csv("data/blender/blender-keys-editor-function-keys.csv"))

  #colbreak()

  === 切换编辑器 Switch editor
  #key3(csv("data/blender/blender-keys-editor-switch-editor.csv"))
]

== 3D 打印

#columns()[
  #set text(size: 16pt)
  === 打印准备 Prepare to print
  #key3(csv("data/blender/blender-keys-print-prepare-to-print.csv"))

  #colbreak()

  === 修网格（编辑模式）Fix the mesh
  #key3(csv("data/blender/blender-keys-print-fix-the-mesh.csv"))
]

== Python 脚本

#columns()[
  #set text(size: 16pt)
  === 从界面复制 Copy from UI
  #key3(csv("data/blender/blender-keys-python-copy-from-ui.csv"))

  === Python 控制台 Python console
  #key3(csv("data/blender/blender-keys-python-python-console.csv"))

  #colbreak()

  === 文本编辑器 Text editor
  #key3(csv("data/blender/blender-keys-python-text-editor.csv"))
]
