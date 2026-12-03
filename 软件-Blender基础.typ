#import "lib/lib.typ": *
#show: touying-quick.with(
  title: "Blender 基础",
  info: info-skill,
  bgimg: bghexagon,
)

== 教学目标 <touying:hidden>

#[
  通过本次章节的学习，了解 Blender 的软件定位与界面构成，掌握 bpy 的核心对象模型（`bpy.data` / `bpy.ops` / `bpy.context`）、类型与属性系统，以及脚本化建模、相机、灯光、材质、网格与形态键的写法与脚本的运行方式；能够用 bpy 编写可复现的渲染脚本，为后续各章的算法实验准备合成数据；并以排序为主线，用 `bar` / `swap` / `heat` 这组绘图原语把冒泡、选择、插入、希尔、堆、归并、快速七种排序的「比较与交换」直接演出来，帧号即操作次数；每个案例都是一段可在 Blender 图形界面里播放、逐帧检查、随时调整播放倍速的动画，PDF 中只保留末帧静图。
]

= Blender 简介

== 软件历史

#columns()[
  #figure(
    image("images/blender/blender-logo.png", height: 40%),
    caption: none,
  )
  #set text(size: 17pt)

  Blender 是一个开源、免费的 3D 创作套件，覆盖建模、材质、灯光、渲染、合成等能力。由Ton Roosendaal于1994年在荷兰动画工作室NeoGeo开始开发Blender，并于2002年转为开源软件。
  #colbreak()
  #figure(
    image("images/blender-neogeo.png", height: 70%),
    caption: none,
  )
]

#[
  #set text(size: 15pt)
  在本课程中，它扮演「可控、可标注的合成数据」来源，为后续各章算法提供 ground truth（真值）。
]

== 视口 & 大纲

#columns()[
  #set text(size: 16pt)
  - 视口 Viewport

  主窗口的中心区域。鼠标中键旋转、#kbd("Shift")+中键平移、滚轮缩放，建模与查看都在这里完成。

  - 大纲视图 Outliner

  列出场景中的全部对象，可选中、重命名、隐藏，是「场景里有什么」的总目录。

  #note[
    视图操作、模式切换与各编辑器的全部键位，集中放在《Blender 快捷键》一讲，可随时对照。
  ]

  #colbreak()
  #figure(
    image("images/blender/blender-ui.png", height: 85%),
    caption: none,
  )
]

== 属性 & 渲染

#columns()[
  #set text(size: 18pt)
  - 属性面板 Properties

  显示当前选中对象的参数：变换（位置 / 旋转 / 缩放）、数据、材质等分栏都在这里设置。

  - 渲染视图

  按 #kbd("F12") 渲染后弹出的独立窗口，显示渲染结果 Render Result，随后即可保存为图像文件。

  #colbreak()
  #figure(
    image("images/blender/blender-ui-camera.png", height: 100%),
    caption: none,
  )
]

= Blender Python 接口

== 整体架构

#[
  #set text(size: 18pt)

  #figure(
    image("images/blender-arch.png", height: 80%),
    caption: none,
  )
]

== 核心三件套

#block(height: 15em, [
  #set text(size: 19pt)

  - `bpy.data`：`.blend` 文件里全部数据块
    - 常见成员：`objects`、`meshes`、`materials`、`scenes`、`collections`
    - 造对象：`bpy.data.objects.new("Cube", mesh)`
  - `bpy.ops`：操作：与菜单项一一对应
    - 调用：`bpy.ops.object.select_all(action: "DESELECT")`
    - 返回：`{'FINISHED'}` 之类的动作集合
  - `bpy.context`：当前状态快照，只读
    - 常用：`context.scene`、`context.object`、`context.selected_objects`
    - 还有：`context.mode`、`context.collection`
])

#[
  #set text(size: 15pt)
  #note[
    一句话：`ops` 是「用户动作」，`data` 是「文件内容」，`context` 是「你此刻站在哪儿」。
  ]
]

== 数据块与集合

#[
  #set text(size: 16pt)

  `bpy.data` 的每个集合都是一张「按名字索引的表」，增删查改全在数据层完成，不经过界面：

  - 查：`bpy.data.objects["Cube"]`；要容错用 `.get("Cube")`，缺了返回 `None`
  - 造：`new()` 只生成数据块，还要 `collection.objects.link()` 才进入场景
  - 删：`objects.remove(ob, do_unlink=True)`，后台模式下比 `select_all` + `delete` 可靠
  - 存亡：`users` 归零的数据块下次存盘即被清掉，`use_fake_user = True` 能保命
  - 命名：重名自动加 `.001` 后缀，名字只是标签，不是唯一键
]

#[
  #set text(size: 12pt)

  ```python
  mesh = bpy.data.meshes.new("M")            # 数据块：几何
  ob = bpy.data.objects.new("O", mesh)       # 数据块：对象
  bpy.context.collection.objects.link(ob)    # 进场，否则场景里看不见

  print("O" in bpy.data.objects)             # True
  bpy.data.objects.remove(ob, do_unlink=True)
  print("O" in bpy.data.objects)             # False
  ```
]

== 类型系统与属性

#block(height: 14em, [
  #set text(size: 16pt)
  #set par(justify: false)

  - `bpy.types`：全部类型定义
    - 数据类：`Object`、`Mesh`、`Material`、`Scene`、`Node`
    - 可继承的注册基类：`Operator`、`Panel`、`Menu`、`PropertyGroup`、`NodeTree`、`AddonPreferences`
  - `bpy.props`：声明式属性
    - 基础类型：`BoolProperty`、`IntProperty`、`FloatProperty`、`StringProperty`
    - 其他类型：`EnumProperty`、`FloatVectorProperty`、`PointerProperty`、`CollectionProperty`
    - 声明规则：只在类体里声明，不用 `__init__`
])

#[
  #set text(size: 15pt)
  #note[
    两者配合使用：`bpy.types` 提供基类，`bpy.props` 提供属性，再由 `bpy.utils.register_class` 注册生效。
  ]
]

== 运行时与工具

#block(height: 16em, [
  #set text(size: 16pt)
  #set par(justify: false)

  - `bpy.utils`：注册类与资源
    - 注册 / 注销：`register_class`、`unregister_class`
    - 自定义图标：`bpy.utils.previews`
    - 脚本与资源目录查询
  - `bpy.path`：路径处理
    - `abspath`：解析 `//` 这类「相对当前 `.blend` 文件」的路径
  - `bpy.app`：应用级数据与钩子
    - 版本与路径：`bpy.app.version`、`bpy.app.binary_path`
    - 事件回调：`bpy.app.handlers`（`load_post`、`frame_change_pre`、`depsgraph_update_post` …）
    - 定时器：`bpy.app.timers`
  - `bpy.msgbus`：数据变更订阅
    - 场景：某属性一变就响应
])

== 脚本运行方式

#[
  #set text(size: 17pt)

  - 界面内运行

  切到 `Scripting` 工作区写脚本，`Run Script`（#kbd("Alt")#h(0.12em)+#h(0.12em)#kbd("P")）即可执行。

  - 命令行无界面运行

  `blender --background --python script.py`

  - `--background`：不打开窗口，适合批量渲染
  - `--factory-startup`：跳过用户插件与偏好，保证结果可复现
  - 参数传递：`--` 之后的参数由脚本从 `sys.argv` 读取

  - 后台模式的限制

  没有 UI 就没有「当前区域」，依赖面板 / 视图的 `bpy.ops` 会失败。
]

== 基本图形

#columns()[
  #[
    #set text(size: 16pt)
    `bpy.ops.mesh.primitive_*_add` 一次调用即可生成参数化基本体，尺寸参数都有默认值；`location`、`rotation` 可在添加时直接给定。

    #align(center + horizon)[
      #figure(
        image("images/blender/blender-primitives.png", width: 100%),
        caption: none,
      )
    ]
  ]
  #colbreak()

  #[
    #set text(size: 11pt)
    #let data = csv("data/blender-primitive.csv")
    #figure(
      tableq(data, 2),
      caption: none,
    )

    #note[
      猴头 Suzanne 是固定网格，只有 `size` 一个参数，常用来快速试渲染。
    ]
  ]
]

== 物体 & 摄像机

#[
  #set text(size: 13pt)

  - 物体 Object：场景中可见的几何体

  #code(read("blender/blender_object.py"))

  - 摄像机 Camera：拍摄位置与视角

  #code(read("blender/blender_camera.py"))
]

== mathutils 与变换

#[
  #set text(size: 13pt)

  #figure(
    table(
      columns: (1.15fr, 1.85fr, 1fr),
      inset: 0.3em,
      align: left + horizon,
      stroke: table-three-line(rgb("000")),
      [模块], [常用成员], [用途],
      [`mathutils.Vector`], [`length`、`normalized()`、`dot`、`cross`], [位置、方向、法线],
      [`mathutils.Matrix`], [`Translation`、`Rotation`、`Scale`、`@` 连乘], [变换链，与齐次矩阵同构],
      [`Euler` / `Quaternion`], [`to_quaternion()`、`to_euler()`、`to_track_quat()`], [姿态；四元数无万向锁],
      [`kdtree.KDTree`], [`insert`、`balance`、`find`、`find_n`、`find_range`], [最近邻与半径查询],
      [`geometry`], [`tessellate_polygon`、`intersect_line_plane`], [计算几何],
      [`noise`], [`noise`、`turbulence`、`cell`], [程序化扰动],
    ),
    caption: none,
  )
]

#[
  #set text(size: 14pt)
  #note[
    这几个模块都是 C 实现，比 numpy 逐元素循环快，而且返回值能直接塞进 bpy 属性：`ob.location = vec` 而不是 `tuple(vec)`。
  ]
]

== 灯光 & 材质

#columns()[
  - 灯光 Light：决定明暗与阴影

  #[
    #set text(size: 13pt)
    #code(read("blender/blender_light.py"))
  ]
  #colbreak()

  - 材质 Material：表面的颜色与质感

  #[
    #set text(size: 13pt)
    #code(read("blender/blender_material.py"))
  ]
]

== 渲染 & 输出

#[
  #set text(size: 15pt)

  渲染参数全在 `scene.render` 上，输出通道在 `view_layer` 上；渲染与保存一行搞定。

  ```python
  scene = bpy.context.scene
  scene.render.engine = "CYCLES"                  # 或 "BLENDER_EEVEE_NEXT"
  scene.render.resolution_x, scene.render.resolution_y = 800, 500
  scene.render.filepath = "//render/rgb.png"      # // = 当前 .blend 所在目录
  scene.render.image_settings.file_format = "PNG"
  bpy.ops.render.render(write_still=True)         # 渲染一次并落盘
  ```
]

#[
  #set text(size: 15pt)

  ```python
  view_layer = bpy.context.view_layer
  view_layer.use_pass_z = True                    # Z 通道：深度图
  view_layer.use_pass_object_index = True         # 物体索引：分割标签
  obj.pass_index = 1                              # 每个物体一个编号
  ```

  #note[
    要得到「像素值 1:1 落盘」的图（如分割标签），把图像色彩空间设为 `Non-Color`，即可绕开色彩管理。
  ]
]

== 动画与关键帧

#[
  #set text(size: 16pt)

  - 打点：`ob.keyframe_insert("location", frame=n)`，Blender 自动建 `Action` 与 F-Curve
  - 求值：`scene.frame_set(n)` 跳到某帧，属性就变成该帧的插值结果
  - 插值：F-Curve 默认 Bezier 缓入缓出，`keyframe_points[i].interpolation` 可切 `LINEAR` / `CONSTANT`
  - 批量输出：`bpy.ops.render.render(animation=True)`，帧文件落在 `render.filepath` 上
  - 依赖图：改完属性不刷新时，`context.view_layer.update()` 强制重算一次
]

#[
  #set text(size: 12pt)

  ```python
  ob.location = (0, 0, 0)
  ob.keyframe_insert("location", frame=1)      # 起手

  ob.location = (6, 0, 0)
  ob.keyframe_insert("location", frame=24)     # 只记两端，中间自动补

  bpy.context.scene.frame_end = 24
  bpy.ops.render.render(animation=True)        # 24 帧 → 一段位移
  ```
]

== 示例

#columns()[
  #[
    #set text(size: 8pt)
    #code(read("blender/bpy_spiral.py"))
  ]

  #colbreak()
  #figure(
    image("images/blender/blender-spiral.png", height: 85%),
    caption: none,
  )
]

== 网格：顶点表 + 面索引

#columns()[
  #[
    #set text(size: 7pt)
    #code(read("blender/blender_mesh.py"))
  ]
  #[
    #set text(size: 13pt)

    - 网格只有两张表：`verts` 存坐标，`faces` 存顶点下标
    - `a = i * N + j` 把二维下标压成一维，`(a, a+1, a+N+1, a+N)` 正好围出一格
    - `from_pydata(verts, [], faces)` 直接吃这两张表；改下标表就是改拓扑
    - 第一个形态键必须是基准（`flat`），第二个 `wave` 才谈得上插值
    - `value` 从 0 到 1：第 1 帧还是平板，第 36 帧起浪

    #figure(
      image("images/blender/blender-mesh.png", width: 80%),
      caption: none,
    )
  ]
]
