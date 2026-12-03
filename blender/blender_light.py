import bpy

bpy.ops.object.light_add(
    type="SUN", location=(5, 5, 8))
sun = bpy.context.object
sun.data.energy = 3.0            # 太阳光强度

bpy.ops.object.light_add(
    type="AREA", location=(0, 0, 6))
area = bpy.context.object
area.data.energy = 200.0         # 面光强度（瓦）
area.data.size = 5.0             # 面光尺寸
