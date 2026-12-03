import math

import bpy

bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)

steps, radius, rise = 36, 2.0, 0.15

for i in range(steps):
    a = i * 0.35
    x = radius * math.cos(a)
    y = radius * math.sin(a)
    z = i * rise

    bpy.ops.mesh.primitive_cube_add(size=0.4, location=(x, y, z))
    obj = bpy.context.active_object
    obj.name = f"Step_{i:02d}"
    obj.rotation_euler.z = a

    mat = bpy.data.materials.new(name=obj.name)
    mat.use_nodes = False
    mat.diffuse_color = (0.2, 0.6, 1.0 - i / steps, 1.0)
    obj.data.materials.append(mat)
