import os

OUT_DIR = os.path.join(
    os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "images", "blender"
)
os.makedirs(OUT_DIR, exist_ok=True)
