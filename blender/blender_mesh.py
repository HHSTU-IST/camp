"""网格：顶点表 + 面索引表 → from_pydata → 形态键起浪。"""

import math
import os
import sys

import bpy

sys.path.append(os.path.dirname(os.path.abspath(__file__)))

from ds_setup import paint, save, stage

stage(center=(0, 0, 0), dist=16, end=36)

N, S = 26, 0.26
xs = [(i - N / 2) * S for i in range(N)]
verts = [(x, y, 0.0) for x in xs for y in xs]  # 先给一张平板
idx = [i * N + j for i in range(N - 1) for j in range(N - 1)]
faces = [(a, a + 1, a + N + 1, a + N) for a in idx]  # 四个下标围一格

mesh = bpy.data.meshes.new("Field")  # 网格就这两张表
mesh.from_pydata(verts, [], faces)
mesh.update()

ob = bpy.data.objects.new("Field", mesh)  # 数据块 → 对象
bpy.context.collection.objects.link(ob)  # → 链入集合
paint(ob, (0.3, 0.62, 0.9))

ob.shape_key_add(name="flat")  # 第 0 个键必须是基准：平板
key = ob.shape_key_add(name="wave")  # 形态键 = 逐顶点位移
for v in key.data:
    v.co.z = 1.1 * math.sin(v.co.x) * math.cos(v.co.y)
key.value = 0
key.keyframe_insert("value", frame=1)  # 平板
key.value = 1
key.keyframe_insert("value", frame=36)  # 起浪
save("blender-mesh")
