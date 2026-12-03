import bpy

mat = bpy.data.materials.new("MyMat")
mat.use_nodes = True
nodes = mat.node_tree.nodes
bsdf = nodes["Principled BSDF"]

# Base Color 取 RGBA 四元组
bsdf.inputs["Base Color"].default_value = (
    0.8, 0.3, 0.2, 1)

obj = bpy.context.object
obj.data.materials.append(mat)
