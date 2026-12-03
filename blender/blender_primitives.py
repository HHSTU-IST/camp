"""渲染 Blender「网格基本体」图库，供课件 v01-环境搭建.typ 使用。

不依赖 Blender：用 numpy 做 SDF 光线步进 + Blinn-Phong 着色。
尺寸与参数全部照 Blender `bpy.ops.mesh.primitive_*_add` 的默认值
（立方体/平面/栅格 size=2，球与圆 radius=1，圆柱/圆锥 depth=2，圆环 major=1 minor=0.25），
因此图中各形体的相对比例与 Blender 默认添加出来的结果一致。
末位「猴头 Suzanne」是唯一非参数化网格，此处以椭球并集 + 眼窝凹陷近似其造型。

用法：
    python blender/blender_primitives.py [输出路径]
    默认输出 images/blender/blender-primitives.png
"""

from __future__ import annotations

import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

# ---------------------------------------------------------------- 画布参数
SS = 3  # 超采样倍率
CELL = 300  # 单个形体的渲染边长（px）
LABEL_H = 56  # 标签区高度
GAP = 26  # 卡片间距
MARGIN = 28  # 外边距
COLS, ROWS = 5, 2

BG = (245, 247, 250)
CARD = (255, 255, 255)
BORDER = (223, 228, 235)
NAME_C = (32, 41, 54)
EN_C = (132, 143, 158)

FONT_BOLD = "C:/Windows/Fonts/msyhbd.ttc"
FONT_REG = "C:/Windows/Fonts/msyh.ttc"

# ---------------------------------------------------------------- 几何 SDF


def _len(v):
    return np.sqrt(np.sum(v * v, axis=-1))


def sd_sphere(p, r):
    return _len(p) - r


def sd_box(p, b):
    q = np.abs(p) - b
    return _len(np.maximum(q, 0.0)) + np.minimum(np.max(q, axis=-1), 0.0)


def sd_cylinder(p, r, h):
    d = np.stack([_len(p[..., :2]) - r, np.abs(p[..., 2]) - h], axis=-1)
    return np.minimum(np.max(d, axis=-1), 0.0) + _len(np.maximum(d, 0.0))


def sd_capped_cone(p, h, r1, r2):
    """z=-h 处半径 r1，z=+h 处半径 r2（r2=0 即圆锥）。"""
    qx = _len(p[..., :2])
    qy = p[..., 2]
    k1x, k1y = r2, h
    k2x, k2y = r2 - r1, 2.0 * h
    cax = qx - np.minimum(qx, np.where(qy < 0.0, r1, r2))
    cay = np.abs(qy) - h
    t = np.clip(
        ((k1x - qx) * k2x + (k1y - qy) * k2y) / (k2x * k2x + k2y * k2y), 0.0, 1.0
    )
    cbx = qx - k1x + k2x * t
    cby = qy - k1y + k2y * t
    s = np.where((cbx < 0.0) & (cay < 0.0), -1.0, 1.0)
    return s * np.sqrt(np.minimum(cax * cax + cay * cay, cbx * cbx + cby * cby))


def sd_torus(p, R, r):
    qx = _len(p[..., :2]) - R
    return np.sqrt(qx * qx + p[..., 2] ** 2) - r


def smin(a, b, k):
    """多项式平滑并集（k 越大过渡越圆润）。"""
    h = np.clip(0.5 + 0.5 * (b - a) / k, 0.0, 1.0)
    return b * (1.0 - h) + a * h - k * h * (1.0 - h)


def smax(a, b, k):
    """平滑差集：a 减去 b。"""
    return -smin(-a, -b, k)


def sd_ellipsoid(p, center, radii):
    """把椭球当球处理：按各轴半径归一化后再求距离（保守估计，便于步进）。"""
    q = (p - np.asarray(center, dtype=np.float64)) / np.asarray(radii, dtype=np.float64)
    return (_len(q) - 1.0) * float(np.min(radii))


def rot_y(p, ang):
    """绕 Y 轴旋转（用于把耳朵向外张开）。"""
    c, s = math.cos(ang), math.sin(ang)
    x, y, z = p[..., 0], p[..., 1], p[..., 2]
    return np.stack([c * x + s * z, y, -s * x + c * z], axis=-1)


def rot_z(p, ang):
    """绕 Z 轴旋转（用于把整只猴头转向相机）。"""
    c, s = math.cos(ang), math.sin(ang)
    x, y, z = p[..., 0], p[..., 1], p[..., 2]
    return np.stack([c * x - s * y, s * x + c * y, z], axis=-1)


SUZANNE_SOCKETS = ((0.40, -0.62, 0.16), (-0.40, -0.62, 0.16))
SUZANNE_SOCKET_R = 0.29


def sd_suzanne(p):
    """猴头 Suzanne 的近似造型：头部 + 吻部 + 双耳，再挖出两个眼窝。

    模型按吻部朝 -y 建模，再整体绕 Z 轴转 -20° 让其正对相机（相机方位角 36°），
    使画面呈 3/4 侧脸而非纯侧影。非参数化网格，Blender 里无尺寸参数，
    仅有 `size`（默认 2）控制整体大小。
    """
    p = rot_z(p, math.radians(-20.0))
    d = sd_ellipsoid(p, (0.0, 0.0, 0.0), (1.00, 0.92, 0.82))  # 头部
    d = smin(d, sd_ellipsoid(p, (0.0, -0.72, -0.30), (0.52, 0.64, 0.42)), 0.17)  # 吻部

    for sx in (1.0, -1.0):  # 双耳：扁平椭球，绕 Y 轴外倾
        c = np.array([sx * 0.98, 0.20, 0.26])
        ear = sd_ellipsoid(
            rot_y(p - c, -sx * math.radians(22.0)), (0.0, 0.0, 0.0), (0.24, 0.52, 0.62)
        )
        d = smin(d, ear, 0.16)

    for c in SUZANNE_SOCKETS:  # 眼窝：球形凹陷（Suzanne 无独立眼球）
        socket = _len(p - np.array(c)) - SUZANNE_SOCKET_R
        d = smax(d, -socket, 0.05)
    return d


def suzanne_eye_shadow(p):
    """眼窝内的压暗遮罩 —— 无环境光遮蔽，用暗化模拟凹陷阴影。"""
    m = np.zeros(p.shape[:-1])
    p = rot_z(p, math.radians(-20.0))
    for c in SUZANNE_SOCKETS:
        dist = _len(p - np.array(c))
        m = np.maximum(m, np.clip((SUZANNE_SOCKET_R + 0.02 - dist) / 0.02, 0.0, 1.0))
    return m


# ---------------------------------------------------------------- 二十面体球


def icosphere_face_normals(subdivisions=2):
    """细分后的正二十面体面法线（单位球），用于平面着色。

    细分次数与 Blender 的对应关系：Blender `subdivisions=n` ⇔ 此处 n-1
    （Blender 默认 subdivisions=2 即 80 面）。
    """
    t = (1.0 + math.sqrt(5.0)) / 2.0
    verts = [
        (-1, t, 0),
        (1, t, 0),
        (-1, -t, 0),
        (1, -t, 0),
        (0, -1, t),
        (0, 1, t),
        (0, -1, -t),
        (0, 1, -t),
        (t, 0, -1),
        (t, 0, 1),
        (-t, 0, -1),
        (-t, 0, 1),
    ]
    faces = [
        (0, 11, 5),
        (0, 5, 1),
        (0, 1, 7),
        (0, 7, 10),
        (0, 10, 11),
        (1, 5, 9),
        (5, 11, 4),
        (11, 10, 2),
        (10, 7, 6),
        (7, 1, 8),
        (3, 9, 4),
        (3, 4, 2),
        (3, 2, 6),
        (3, 6, 8),
        (3, 8, 9),
        (4, 9, 5),
        (2, 4, 11),
        (6, 2, 10),
        (8, 6, 7),
        (9, 8, 1),
    ]
    tris = [[np.array(verts[i], dtype=np.float64) for i in f] for f in faces]
    for _ in range(subdivisions):
        cache: dict[tuple, np.ndarray] = {}

        def mid(a, b, cache=cache):
            k = tuple(sorted((tuple(np.round(a, 9)), tuple(np.round(b, 9)))))
            if k not in cache:
                cache[k] = (a + b) / 2.0
            return cache[k]

        nxt = []
        for a, b, c in tris:
            ab, bc, ca = mid(a, b), mid(b, c), mid(c, a)
            nxt += [[a, ab, ca], [ab, b, bc], [ca, bc, c], [ab, bc, ca]]
        tris = nxt

    normals = []
    for a, b, c in tris:
        nrm = np.cross(b - a, c - a)
        normals.append(nrm / np.linalg.norm(nrm))
    return np.array(normals)


# ---------------------------------------------------------------- 形体定义


class Shape:
    def __init__(self, name, en, sdf, bound, facet=None, wire=None):
        self.name, self.en = name, en
        self.sdf, self.bound = sdf, bound
        self.facet = facet
        self.wire = wire

    def normal(self, p, eps=1e-3):
        g = np.empty(p.shape, dtype=np.float64)
        for i in range(3):
            d = np.zeros(3)
            d[i] = eps
            g[..., i] = self.sdf(p + d) - self.sdf(p - d)
        n = g / (np.linalg.norm(g, axis=-1, keepdims=True) + 1e-12)
        if self.facet is not None:
            flat = n.reshape(-1, 3)
            k = np.argmax(flat @ self.facet.T, axis=1)
            n = self.facet[k].reshape(n.shape)
        return n


def wire_grid(p):
    """栅格面片：size=2、10x10 细分，画出分格线。"""
    fx = np.abs(p[..., 0] / 0.2 - np.round(p[..., 0] / 0.2))
    fy = np.abs(p[..., 1] / 0.2 - np.round(p[..., 1] / 0.2))
    return np.minimum(fx, fy) < 0.035


def build_shapes():
    flat = 0.004
    return [
        Shape(
            "平面",
            "Plane",
            lambda p: sd_box(p, np.array([1.0, 1.0, flat])),
            math.sqrt(2),
        ),
        Shape(
            "立方体",
            "Cube",
            lambda p: sd_box(p, np.array([1.0, 1.0, 1.0])),
            math.sqrt(3),
        ),
        Shape("圆", "Circle", lambda p: sd_cylinder(p, 1.0, flat), 1.0),
        Shape("UV 球", "UV Sphere", lambda p: sd_sphere(p, 1.0), 1.0),
        Shape(
            "二十面体球",
            "Ico Sphere",
            lambda p: sd_sphere(p, 1.0),
            1.0,
            facet=icosphere_face_normals(1),
        ),  # Blender subdivisions=2 → 80 面
        Shape("圆柱", "Cylinder", lambda p: sd_cylinder(p, 1.0, 1.0), math.sqrt(2)),
        Shape("圆锥", "Cone", lambda p: sd_capped_cone(p, 1.0, 1.0, 0.0), math.sqrt(2)),
        Shape("圆环", "Torus", lambda p: sd_torus(p, 1.0, 0.25), 1.25),
        Shape(
            "栅格",
            "Grid",
            lambda p: sd_box(p, np.array([1.0, 1.0, flat])),
            math.sqrt(2),
            wire=wire_grid,
        ),
        Shape(
            "猴头", "Suzanne", sd_suzanne, 1.62, wire=suzanne_eye_shadow
        ),  # 非参数化，造型为近似
    ]


# ---------------------------------------------------------------- 相机与光照

AZIM, ELEV, FOV = 36.0, 24.0, 31.0
KEY = np.array([-0.55, -0.72, 0.42])
FILL = np.array([0.80, -0.30, 0.15])
RIM = np.array([0.15, 0.75, 0.64])
for _v in (KEY, FILL, RIM):
    _v /= np.linalg.norm(_v)

ALBEDO = np.array([0.36, 0.62, 0.88])
AMBIENT = np.array([0.26, 0.29, 0.34])
MAX_STEPS = 128
EPS = 1.4e-3


def camera_rays():
    a, e = math.radians(AZIM), math.radians(ELEV)
    eye_dir = np.array(
        [math.cos(e) * math.sin(a), -math.cos(e) * math.cos(a), math.sin(e)]
    )
    fwd = -eye_dir
    right = np.cross(fwd, np.array([0.0, 0.0, 1.0]))
    right /= np.linalg.norm(right)
    up = np.cross(right, fwd)
    return eye_dir, fwd, right, up


def render(shape, n):
    eye_dir, fwd, right, up = camera_rays()
    dist = shape.bound * 3.95
    origin = eye_dir * dist

    ys, xs = np.mgrid[0:n, 0:n]
    u = (xs + 0.5) / n * 2.0 - 1.0
    v = 1.0 - (ys + 0.5) / n * 2.0
    f = 1.0 / math.tan(math.radians(FOV) / 2.0)
    dirs = (
        fwd[None, None, :] * f
        + right[None, None, :] * u[..., None]
        + up[None, None, :] * v[..., None]
    )
    dirs /= np.linalg.norm(dirs, axis=-1, keepdims=True)

    t = np.zeros(dirs.shape[:2])
    hit = np.zeros(dirs.shape[:2], dtype=bool)
    dead = np.zeros(dirs.shape[:2], dtype=bool)
    # 逃逸半径要大于起始距离，否则椭球类 SDF 的保守估计会让射线提前判死
    escape_r = dist * 1.3

    for _ in range(MAX_STEPS):
        todo = ~hit & ~dead
        if not todo.any():
            break
        idx = np.nonzero(todo)
        p = origin + dirs[idx] * t[idx][..., None]
        sd = shape.sdf(p)
        near = sd < EPS
        t[idx] = t[idx] + np.where(near, 0.0, np.maximum(sd, EPS * 0.5))
        hit[idx] |= near
        moved = origin + dirs[idx] * t[idx][..., None]
        gone = (~near) & (_len(moved) > escape_r)
        dead[idx] |= gone

    pos = origin + dirs * t[..., None]
    pos[~hit] = 0.0  # 未命中处避免 NaN
    nrm = shape.normal(pos)
    nrm[~hit] = 0.0
    mask = (
        shape.wire(pos).astype(np.float64)
        if shape.wire is not None
        else np.zeros(hit.shape)
    )
    mask[~hit] = 0.0

    ndv = np.clip(np.sum(nrm * (-dirs), axis=-1), 0.0, 1.0)
    ndl_k = np.clip(nrm @ KEY, 0.0, 1.0)
    ndl_f = np.clip(nrm @ FILL, 0.0, 1.0)
    ndl_r = np.clip(nrm @ RIM, 0.0, 1.0)

    alb = (
        ALBEDO[None, None, :] * (1.0 - 0.74 * mask[..., None]) + 0.05 * mask[..., None]
    )
    col = alb * (AMBIENT + 0.92 * ndl_k[..., None] + 0.22 * ndl_f[..., None])
    col = col + (1.0 - 0.7 * mask[..., None]) * 0.30 * (ndl_k**34)[..., None]
    col = col + 0.10 * (1.0 - ndv)[..., None] ** 3 * ALBEDO[None, None, :]
    col = col + 0.16 * (ndl_r**1.6)[..., None] * np.array([0.75, 0.85, 1.0])

    col = np.nan_to_num(col, nan=0.0, posinf=0.0, neginf=0.0)
    col = np.clip(col, 0.0, 1.0) ** (1.0 / 1.9)
    col[~hit] = 1.0  # 未命中处填卡片白，避免缩放时串色
    return col, hit.astype(np.float64)


# ---------------------------------------------------------------- 排版


def main():
    out = (
        Path(sys.argv[1])
        if len(sys.argv) > 1
        else Path("images/blender/blender-primitives.png")
    )
    shapes = build_shapes()

    card_w, card_h = CELL, CELL + LABEL_H
    width = MARGIN * 2 + COLS * card_w + (COLS - 1) * GAP
    height = MARGIN * 2 + ROWS * card_h + (ROWS - 1) * GAP

    sheet = Image.new("RGB", (width, height), BG)
    draw = ImageDraw.Draw(sheet)
    f_name = ImageFont.truetype(FONT_BOLD, 26)
    f_en = ImageFont.truetype(FONT_REG, 19)

    n = CELL * SS
    last_row = len(shapes) - (ROWS - 1) * COLS  # 末行实际个数，不满则居中
    for i, shape in enumerate(shapes):
        r, c = divmod(i, COLS)
        if r == ROWS - 1 and 0 < last_row < COLS:
            c += (COLS - last_row) / 2.0
        x = MARGIN + c * (card_w + GAP)
        y = MARGIN + r * (card_h + GAP)

        draw.rounded_rectangle(
            [x, y, x + card_w, y + card_h],
            radius=12,
            fill=CARD,
            outline=BORDER,
            width=2,
        )

        col, alpha = render(shape, n)
        rgba = np.dstack([(col * 255).astype(np.uint8), (alpha * 255).astype(np.uint8)])
        img = Image.fromarray(rgba, "RGBA").resize(
            (CELL, CELL), Image.Resampling.LANCZOS
        )
        sheet.paste(img, (int(x), int(y)), img)

        cx = x + card_w / 2
        draw.text((cx, y + CELL + 6), shape.name, font=f_name, fill=NAME_C, anchor="ma")
        draw.text((cx, y + CELL + 34), shape.en, font=f_en, fill=EN_C, anchor="ma")

    out.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(out)
    print(f"{out}  ({sheet.width}x{sheet.height}, {len(shapes)} 个基本体)")


if __name__ == "__main__":
    main()
