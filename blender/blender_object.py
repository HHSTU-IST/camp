import bpy

bpy.ops.mesh.primitive_cube_add(size=2)
cube = bpy.context.object
cube.name = "MyCube"
