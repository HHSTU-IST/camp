"""公共布景、绘图原语与播放控制：舞台、上色、放点、连杆、生长动画、倍速、存图。"""

import os

import bpy
from mathutils import Vector

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FPS = 24


def stage(center=(0, 0, 0), dist=14.0, lens=50, end=48):
    """清场、摆相机与太阳光、设定渲染参数与时间轴。"""
    s = bpy.context.scene
    for ob in list(bpy.data.objects):  # 数据级清场，不依赖 operator
        bpy.data.objects.remove(ob, do_unlink=True)

    loc = Vector(center) + Vector((0.55, -1, 0.45)) * dist
    bpy.ops.object.camera_add(location=loc)
    s.camera = bpy.context.object
    s.camera.data.lens = lens
    look = Vector(center) - loc
    s.camera.rotation_euler = look.to_track_quat("-Z", "Y").to_euler()

    bpy.ops.object.light_add(type="SUN", location=(4, -6, 8))
    sun = bpy.context.object
    sun.data.energy = 3.0
    sun.rotation_euler = (0.7, 0, 0.7)  # 斜射，出明暗面

    world = bpy.data.worlds.new("W")
    world.use_nodes = True
    bg = world.node_tree.nodes["Background"]
    bg.inputs[0].default_value = (0.95, 0.96, 0.98, 1)
    bg.inputs[1].default_value = 0.35  # 环境光弱一点，颜色更饱和
    s.world = world

    s.render.engine = "CYCLES"
    s.cycles.device = "CPU"
    s.cycles.samples = 24
    s.render.film_transparent = True  # 透明底，图上不出现背景色块
    s.render.resolution_x = 960
    s.render.resolution_y = 640
    s.view_settings.view_transform = "Standard"
    s.render.fps = FPS
    s.render.fps_base = 1.0
    anim(end=end)
    register()  # 侧栏面板：图形界面里直接拖倍速


def anim(start=1, end=48, fps=FPS):
    """设定播放区间与预览区间：Space 播放，拖动时间轴逐帧看。"""
    s = bpy.context.scene
    s.render.fps = fps
    s.frame_start = s.frame_preview_start = start
    s.frame_end = s.frame_preview_end = end
    s.use_preview_range = True  # 播放只在预览区间内循环
    s.frame_set(start)


def speed(x=1.0):
    """播放倍速：1.0 常速、0.5 慢放、2.0 快放。只改 fps_base，不动关键帧。"""
    s = bpy.context.scene
    s.render.fps = FPS
    s.render.fps_base = 1.0 / max(0.05, x)


def popin(ob, frame, dur=4):
    """让物体从「没有」长到原尺寸：结构逐步生成。"""
    base = ob.scale.copy()
    ob.scale = base * 0.01
    ob.keyframe_insert("scale", frame=frame)
    ob.scale = base
    ob.keyframe_insert("scale", frame=frame + dur)


def paint(ob, rgb):
    """给物体一个 Principled BSDF 材质，颜色取 RGB 三元组。"""
    mat = bpy.data.materials.new("m")
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = (*rgb, 1.0)
    bsdf.inputs["Roughness"].default_value = 0.45
    ob.data.materials.append(mat)


def heat(t):
    """把 0~1 映射成蓝到红的颜色：数值、访问次序都能直接着色。"""
    return (0.15 + 0.75 * t, 0.5 - 0.15 * t, 0.95 - 0.6 * t)


def bar(x, h, rgb=(0.3, 0.55, 0.9), w=0.5):
    """在 x 处立一根高为 h 的柱子：数组元素、直方图、排序都用它。"""
    bpy.ops.mesh.primitive_cube_add(size=1, location=(x, 0, h / 2))
    ob = bpy.context.object
    ob.scale = (w, w, h)
    paint(ob, rgb)
    return ob


def swap(a, b, frame):
    """交换两根柱子的 x 位置并各打一个关键帧：柱子一样宽，只换 x 就够。"""
    a.location.x, b.location.x = b.location.x, a.location.x
    a.keyframe_insert("location", frame=frame)
    b.keyframe_insert("location", frame=frame)


def swap_xyz(a, b, frame):
    """三维位置整体互换并各打一个关键帧：树形里的结点交换用它。"""
    a.location, b.location = b.location.copy(), a.location.copy()
    a.keyframe_insert("location", frame=frame)
    b.keyframe_insert("location", frame=frame)


def dot(co, rgb, r=0.3):
    """在 co 放一个半径为 r 的色球：节点、元素、样本点都用它。"""
    bpy.ops.mesh.primitive_uv_sphere_add(radius=r, location=co)
    ob = bpy.context.object
    paint(ob, rgb)
    return ob


def rod(a, b, rgb, r=0.04):
    """在 a、b 之间连一根杆：指针、边、连线都用它。"""
    a, b = Vector(a), Vector(b)
    v = b - a
    mid = (a + b) / 2
    bpy.ops.mesh.primitive_cylinder_add(radius=r, depth=v.length, location=mid)
    ob = bpy.context.object
    ob.rotation_euler = v.to_track_quat("Z", "Y").to_euler()
    paint(ob, rgb)
    return ob


def tree_pos(i, dx=8.0, dz=2.4):
    """完全二叉树的下标 → 树形坐标：层深决定高度，层内列号决定横向。"""
    d = (i + 1).bit_length() - 1
    col = i - 2**d + 1
    return Vector(((col - (2**d - 1) / 2) * dx / 2**d, 0, -dz * d))


def save(name):
    """跳到末帧（结构完整）后渲染一张到 images/blender/<name>.png。"""
    s = bpy.context.scene
    s.frame_set(s.frame_end)
    path = os.path.join(ROOT, "images", "blender", name + ".png")
    s.render.filepath = path
    bpy.ops.render.render(write_still=True)
    print("saved ->", path)


class DS_PT_playback(bpy.types.Panel):
    """侧栏面板：倍速滑杆 + 播放按钮，播放过程中也能调。"""

    bl_label = "DS Playback"
    bl_space_type = "VIEW_3D"
    bl_region_type = "UI"
    bl_category = "DS"

    def draw(self, context):
        s = context.scene
        col = self.layout.column(align=True)
        col.prop(s, "ds_speed", text="倍速", slider=True)
        col.operator("screen.animation_play", text="播放 / 暂停", icon="PLAY")
        self.layout.label(text="%.1f fps" % (s.render.fps / s.render.fps_base))


def _on_speed(self, context):
    speed(self.ds_speed)


def register():
    """注册倍速属性与侧栏面板；后台渲染没有界面，跳过。"""
    if bpy.app.background or hasattr(bpy.types.Scene, "ds_speed"):
        return
    bpy.types.Scene.ds_speed = bpy.props.FloatProperty(
        name="倍速", default=1.0, min=0.1, max=4.0, update=_on_speed
    )
    bpy.utils.register_class(DS_PT_playback)
