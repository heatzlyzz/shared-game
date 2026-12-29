"""Makes every surface texture of the game from plain maths. Run inside Blender (it brings numpy).
Each surface gives three tiling pictures: _c colour, _n bumps, _r (red: corner shade, green: roughness, blue: metal)."""
import numpy as np, os, struct, sys, zlib
N = 1024
OUT = os.environ.get("TEX_OUT") or os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "world", "textures")
ONLY = [n for n in os.environ.get("TEX_ONLY", "").split(",") if n]
Y, X = np.mgrid[0:N, 0:N].astype(np.float32)
U, V = X / N, Y / N
FY, FX = np.meshgrid(np.fft.fftfreq(N) * N, np.fft.rfftfreq(N) * N, indexing="ij")
rng = np.random.default_rng(1)

def noise(lo, hi, beta=1.0, ax=1.0, ay=1.0):
    """Cloudy tiling noise, 0 to 1. lo and hi: blobs per tile. ax above 1 stretches it along x."""
    f = np.hypot(FX * ax, FY * ay); f[0, 0] = 1
    keep = 1 / (1 + (lo / f) ** 6) / (1 + (f / hi) ** 6) / f ** beta
    a = np.fft.irfft2(np.fft.rfft2(rng.standard_normal((N, N))) * keep, s=(N, N))
    return np.clip(0.5 + a / a.std() * 0.18, 0, 1).astype(np.float32)

def at(a, x, y):
    x0, y0 = np.floor(x), np.floor(y); fx, fy = x - x0, y - y0
    x0, y0 = x0.astype(int) % N, y0.astype(int) % N; x1, y1 = (x0 + 1) % N, (y0 + 1) % N
    if a.ndim == 3: fx, fy = fx[..., None], fy[..., None]
    return (a[y0, x0] * (1 - fx) + a[y0, x1] * fx) * (1 - fy) + (a[y1, x0] * (1 - fx) + a[y1, x1] * fx) * fy

def step(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def mix(a, b, t): t = t[..., None] if np.ndim(t) == 2 else t; return np.asarray(a, np.float32) * (1 - t) + np.asarray(b, np.float32) * t
def rgb(h): return np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)], np.float32)
def shade(c, k): return c * (k[..., None] if np.ndim(k) == 2 else k)

def ramp(stops, t):
    return np.stack([np.interp(t, [s[0] for s in stops], [rgb(s[1])[i] for s in stops]) for i in range(3)], -1).astype(np.float32)

def cells(nx, ny, jitter=0.9):
    """Distance to the nearest and second nearest scattered point, and that point's own random number."""
    px, py, pid = rng.random((ny, nx)) * jitter, rng.random((ny, nx)) * jitter, rng.random((ny, nx)).astype(np.float32)
    gx, gy = U * nx, V * ny; ix, iy = gx.astype(int), gy.astype(int)
    d1, d2, best = np.full((N, N), 9.0, np.float32), np.full((N, N), 9.0, np.float32), np.zeros((N, N), np.float32)
    for oy in (-1, 0, 1):
        for ox in (-1, 0, 1):
            cx, cy = ix + ox, iy + oy; mx, my = cx % nx, cy % ny
            d = np.hypot(cx + px[my, mx] + 0.05 - gx, cy + py[my, mx] + 0.05 - gy).astype(np.float32)
            near = d < d1
            d2 = np.where(near, d1, np.minimum(d2, d)); best = np.where(near, pid[my, mx], best); d1 = np.minimum(d1, d)
    return d1, d2, best

def blur(a, r):
    k = np.exp(-2 * (np.pi * r / N) ** 2 * (FX ** 2 + FY ** 2)); return np.fft.irfft2(np.fft.rfft2(a) * k, s=(N, N)).astype(np.float32)

def scratches(n, length, width=1.0, angle=None):
    out = np.zeros((N, N), np.float32); s = np.arange(length)
    for _ in range(n):
        a = rng.random() * 6.28 if angle is None else angle + rng.normal() * 0.12
        bend = rng.normal() * 0.0015; L = int(length * rng.uniform(0.2, 1)); t = s[:L]
        x = rng.random() * N + np.cumsum(np.cos(a + bend * t)); y = rng.random() * N + np.cumsum(np.sin(a + bend * t))
        np.maximum.at(out, (y.astype(int) % N, x.astype(int) % N), (np.sin(np.pi * t / L) * rng.uniform(0.3, 1)).astype(np.float32))
    return np.clip(blur(out, width) * 2.2 * width, 0, 1)

def png(path, a):
    a = (np.clip(a, 0, 1) * 255 + 0.5).astype(np.uint8); h, w, c = a.shape
    raw = np.concatenate([np.zeros((h, 1), np.uint8), a.reshape(h, w * c)], 1).tobytes()
    chunk = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
    open(path, "wb").write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(raw, 4)) + chunk(b"IEND", b""))

def paint(colour, height, relief=1.0):
    """Turns a colour picture into a hand-painted one: soft patches, light upper edges, dark hollows, and an
    average brightness of 0.7, so that the game can give it any colour. relief: how strong the edges and hollows are drawn."""
    c = np.stack([0.72 * blur(colour[..., i], 3.0) + 0.28 * colour[..., i] for i in range(3)], -1)
    h = blur(height, 2.5); lit = blur(h - np.roll(h, 5, 0), 1.5); lit = np.clip(lit / (lit.std() * 3 + 1e-6), -1, 1)
    hollow = np.clip((h - blur(h, 12)) / (h.std() * 1.6 + 1e-6), -1, 1)
    c = c / c.mean((0, 1)); c = 1 + (c - 1) * 0.8
    return shade(c * 0.7, 1 + relief * (0.16 * lit + 0.12 * hollow))

def save(name, metres, colour, height, depth, rough, metal=0.0, ao=1.0, relief=1.0):
    """height 0 to 1 is depth metres high on a picture that covers metres."""
    colour = paint(colour, height, relief); height = 0.8 * blur(height, 1.8) + 0.2 * height
    s = depth * N / metres
    dx = (np.roll(height, -1, 1) - np.roll(height, 1, 1)) / 2 * s; dy = (np.roll(height, -1, 0) - np.roll(height, 1, 0)) / 2 * s
    n = np.stack([-dx, dy, np.ones_like(dx)], -1); n /= np.linalg.norm(n, axis=-1, keepdims=True)
    hollow = np.clip((blur(height, 10) - height) * depth / metres * 45, 0, 0.7)
    full = lambda v: np.broadcast_to(np.asarray(v, np.float32), (N, N))
    png(f"{OUT}/{name}_c.png", colour); png(f"{OUT}/{name}_n.png", n * 0.5 + 0.5)
    png(f"{OUT}/{name}_r.png", np.stack([full(ao) * (1 - hollow), full(rough), full(metal)], -1))
    print("made", name)

def grain(knots=3):
    """Long wood fibres along x: tone 0 to 1, and fine pores."""
    y = V + (noise(1, 5, 1.6, 5) - 0.5) * 0.17
    for _ in range(knots):
        kx, ky, r = rng.random(), rng.random(), rng.uniform(0.015, 0.03)
        dx, dy = (U - kx + 0.5) % 1 - 0.5, (V - ky + 0.5) % 1 - 0.5
        y = y + np.sign(dy) * r * 1.2 * np.exp(-(dx / 0.09) ** 2 - np.abs(dy) / 0.07)
    rings = 0.5 + 0.5 * np.sin(2 * np.pi * 15 * y + 5 * noise(1, 3, 1.5, 3))
    rings = rings ** 1.8
    tone = 0.42 * rings + 0.38 * noise(6, 200, 0.7, 28) + 0.3 * noise(1, 6, 1.2, 4)
    pores = step(0.66, 0.85, noise(60, 420, 0.1, 22))
    return np.clip(tone, 0, 1), pores

def wood():
    """Cartoon wood: calm long fibres, thin year lines that swell and fade, and a few knots they flow around."""
    y = V + (noise(1, 4, 1.8, 4) - 0.5) * 0.12; knot = np.zeros((N, N), np.float32); eye = knot.copy()
    for kx, ky, r in ((0.23, 0.31, 0.012), (0.71, 0.66, 0.016), (0.52, 0.93, 0.008)):
        dx, dy = (U - kx + 0.5) % 1 - 0.5, (V - ky + 0.5) % 1 - 0.5
        y = y + np.sign(dy) * r * 1.5 * np.exp(-(dx / 0.07) ** 2 - np.abs(dy) / 0.045)
        d = np.hypot(dx / 1.7, dy); knot = np.maximum(knot, step(r, r * 0.55, d)); eye = np.maximum(eye, step(r * 1.5, r, d) - step(r, r * 0.7, d))
    phase = (17 * y + 1.6 * noise(1, 3, 1.5, 4)) % 1; line = step(0.62, 0.95, phase) * step(1.0, 0.97, phase)
    line = line * step(0.36, 0.7, noise(2, 16, 0.7, 5)) * (0.4 + 0.6 * step(0.3, 0.7, noise(8, 30, 0.2, 20))); fibre = noise(12, 260, 0.6, 30); patch = noise(1, 5, 1.4, 3)
    pores = step(0.7, 0.86, noise(60, 420, 0.1, 26))
    tone = 0.62 + 0.26 * (patch - 0.5) + 0.2 * (fibre - 0.5) - 0.36 * line - 0.08 * pores - 0.3 * eye - 0.42 * knot
    c = ramp([(0, "4d2f1a"), (0.35, "7a5230"), (0.65, "9c7147"), (1, "b98d5c")], np.clip(tone, 0, 1))
    save("wood", 1.0, c, np.clip(0.75 - 0.5 * line - 0.25 * pores - 0.4 * eye + 0.12 * fibre, 0, 1), 0.0009, 0.44 + 0.2 * line + 0.14 * (1 - patch), relief=0.35)

def boards(rows, joints_per_row, gap):
    """Board number, its random numbers, and how far a point is inside the edge (in pixels)."""
    r = (V * rows).astype(int) % rows; shift = rng.random(rows)[r]
    col = ((U + shift) % 1) * joints_per_row; ci = col.astype(int) % joints_per_row; idx = r * joints_per_row + ci
    fy = (V * rows) % 1; fx = col % 1
    edge = np.minimum(np.minimum(fy, 1 - fy) * N / rows, np.minimum(fx, 1 - fx) * N / joints_per_row)
    return idx, edge, fx, fy, step(gap * 0.4, gap * 1.6, edge)

def fibres():
    """Calm wood for floors: tone 0 to 1 (1 is light), thin year lines and pores."""
    y = V + (noise(1, 4, 1.8, 4) - 0.5) * 0.1; phase = (26 * y + 1.6 * noise(1, 3, 1.5, 4)) % 1
    line = step(0.55, 0.95, phase) * step(1.0, 0.97, phase) * step(0.36, 0.7, noise(2, 18, 0.7, 5))
    return np.clip(0.6 + 0.3 * (noise(1, 6, 1.3, 3) - 0.5) + 0.22 * (noise(12, 240, 0.6, 30) - 0.5) - 0.3 * line, 0, 1), step(0.72, 0.88, noise(60, 420, 0.1, 24))

def floor():
    """Clean floorboards. A big picture with many boards, so that the eye does not find the repeat."""
    t, p = fibres(); rows = 16; idx, edge, fx, fy, solid = boards(rows, 2, 1.5)
    k = rng.random((rows * 2, 4)).astype(np.float32); ox, oy = k[idx, 0] * N, k[idx, 1] * N
    t, p = at(t, X * 1.5 + ox, Y * 1.5 + oy), at(p, X * 1.5 + ox, Y * 1.5 + oy)
    c = ramp([(0, "4a2d18"), (0.4, "76502f"), (0.7, "94693f"), (1, "ad8253")], np.clip(t + (k[idx, 2] - 0.5) * 0.3, 0, 1))
    c = shade(c, (0.92 + 0.14 * k[idx, 3]) * (1 - 0.1 * p)); c = mix(rgb("2a190e"), c, 0.2 + 0.8 * solid)
    lip = step(1.5, 5, edge); c = shade(c, 0.93 + 0.07 * lip); nails = np.zeros_like(U)
    for ny in (0.24, 0.76): nails = np.maximum(nails, 1 - step(1.2, 2.4, np.hypot(np.minimum(fx, 1 - fx) * N / 2 - 9, (fy - ny) * N / rows)))
    c = mix(c, rgb("3a2718"), nails * 0.7); wear = noise(2, 9, 1.3)
    save("floor", 2.4, c, solid * (0.75 + 0.15 * lip + 0.06 * t) - 0.1 * nails, 0.0022, 0.34 + 0.16 * wear + 0.08 * (1 - t) + 0.3 * (1 - solid), relief=0.3)

def siding():
    """Painted boards that overlap. White, to be tinted."""
    t, p = grain(2); rows = 6; f = (V * rows) % 1; r = (V * rows).astype(int) % rows; k = rng.random((rows, 3)).astype(np.float32)
    t = at(t, X + k[r, 0] * N, Y * 1.0); lap = f ** 1.0; lip = step(0.965, 0.99, f)
    joint = 1 - step(0.8, 2.2, np.abs(((U + k[r, 1]) % 1 - 0.5) * N))
    chips = step(0.84, 0.88, 0.75 * noise(3, 60, 1.0, 2.5) + 0.25 * noise(1, 4) + 0.1 * step(0.8, 1, f))
    c = shade(rgb("e9e5dc") * np.ones((N, N, 1), np.float32), 0.9 + 0.1 * k[r, 2] + 0.06 * (t - 0.5))
    grime = step(0.25, 0, f) * 0.35 + 0.25 * step(0.55, 0.85, noise(2, 30, 1.2, 0.25))
    c = mix(c, rgb("8a7f6c"), np.clip(grime * 0.35, 0, 0.6)); c = mix(c, shade(ramp([(0, "4c4239"), (1, "8d8172")], 1 - t), 1.0), chips)
    c = mix(c, rgb("2b2722"), np.clip(joint + lip * 0.55, 0, 0.9))
    save("siding", 1.2, c, lap * (1 - lip) * 0.85 + 0.05 * (1 - t) - 0.06 * chips - 0.1 * joint + 0.1, 0.014, 0.55 + 0.3 * chips + 0.15 * grime)

def brick():
    rows, cols = 10, 4; wob = 2.6
    x, y = X + (noise(4, 40) - 0.5) * wob * 4, Y + (noise(4, 40) - 0.5) * wob * 4
    r = np.floor(y / N * rows).astype(int); cx = x / N * cols + (r % 2) * 0.5; ci = np.floor(cx).astype(int); idx = (r % rows) * cols + ci % cols
    fx, fy = cx % 1, (y / N * rows) % 1; edge = np.minimum(np.minimum(fx, 1 - fx) * N / cols, np.minimum(fy, 1 - fy) * N / rows)
    k = rng.random((rows * cols, 4)).astype(np.float32); m = noise(20, 300, 0.4); rough = noise(3, 40)
    body = step(4.5, 9, edge + (rough - 0.5) * 6)
    c = ramp([(0, "4a2a22"), (0.3, "6d3a2b"), (0.6, "8a4b36"), (0.85, "9c6146"), (1, "7a6a5c")], np.clip(k[idx, 0] + (rough - 0.5) * 0.5, 0, 1))
    c = shade(c, 0.75 + 0.5 * m); pits = step(0.82, 0.9, noise(50, 200, 0.2)); c = shade(c, 1 - 0.35 * pits)
    lime = step(0.62, 0.85, noise(2, 25, 1.1)); c = mix(c, rgb("b7aa9a"), lime * 0.1)
    mortar = shade(rgb("8f877a") * np.ones((N, N, 1), np.float32), 0.7 + 0.5 * noise(40, 400, 0.2))
    save("brick", 1.1, mix(mortar, c, body), body * (0.8 + 0.12 * k[idx, 1]) + 0.12 * m - 0.12 * pits, 0.009, 0.82 + 0.14 * m)

def plaster():
    """Hand-smoothed plaster: wide, faint sweeps of the trowel that overlap like fans."""
    tone, height = np.full((N, N), 0.5, np.float32), np.zeros((N, N), np.float32)
    for _ in range(70):
        cx, cy, r, a, side = rng.random(), rng.random(), rng.uniform(0.08, 0.17), rng.random() * 6.28, rng.choice([-1, 1])
        dx, dy = (U - cx + 0.5) % 1 - 0.5, (V - cy + 0.5) % 1 - 0.5; d = np.hypot(dx, dy)
        turn = np.abs((np.arctan2(dy, dx) - a + np.pi) % (2 * np.pi) - np.pi); sweep = step(1.0, 0.5, turn) * step(r, r * 0.97, d) * step(r * 0.45, r * 0.8, d)
        tone = tone * (1 - 0.5 * sweep) + (0.5 + side * 0.25) * 0.5 * sweep; height = np.maximum(height * (1 - 0.6 * sweep), sweep * d / r)
    fine = noise(80, 400, 0.4); soft = noise(1, 5, 1.4)
    c = shade(rgb("e8e3d8") * np.ones((N, N, 1), np.float32), 0.9 + 0.09 * (tone - 0.5) + 0.07 * (soft - 0.5) + 0.03 * (fine - 0.5))
    save("plaster", 2.0, c, 0.5 * blur(height, 3) + 0.08 * fine, 0.0011, 0.88 + 0.06 * fine, relief=0.12)

def shingles():
    rows, cols = 6, 6; r = (V * rows).astype(int) % rows; f = (V * rows) % 1; shift = (r % 2) * 0.5 + rng.random(rows)[r] * 0.2
    cx = (U * cols + shift) ; ci = np.floor(cx).astype(int) % cols; fx = cx % 1; idx = r * cols + ci; k = rng.random((rows * cols, 3)).astype(np.float32)
    gran = noise(150, 500, 0.0); gap = 1 - step(1.5, 3.5, np.minimum(fx, 1 - fx) * N / cols); low = 0.94 + 0.05 * k[idx, 1]; end = step(low - 0.02, low + 0.01, f)
    c = ramp([(0, "2c2d30"), (0.5, "45464a"), (1, "605d58")], np.clip(0.25 + 0.5 * k[idx, 0] + (gran - 0.5) * 0.7, 0, 1)); moss = step(0.62, 0.8, noise(2, 40, 1.0)) * step(0.3, 0.0, f)
    c = mix(c, rgb("4d5a36"), moss * 0.6); c = mix(c, rgb("121214"), np.clip(gap * 0.8 + end * 0.75, 0, 0.9)); c = shade(c, 0.72 + 0.32 * step(0, 0.35, f))
    save("shingles", 1.0, c, (0.25 + 0.6 * f + 0.1 * k[idx, 2]) * (1 - gap * 0.6) * (1 - end * 0.9) + 0.1 * gran, 0.009, 0.9)

def asphalt():
    d1, d2, k = cells(110, 110); stone = step(0.55, 0.15, d1); fine = noise(100, 500, 0.1); big = noise(1, 8, 1.3)
    crack = step(0.010, 0.002, np.abs(noise(2, 60, 1.7) - 0.5)) * step(0.5, 0.66, noise(1, 5))
    c = ramp([(0, "1f2022"), (0.5, "37383a"), (0.85, "56554f"), (1, "7b776d")], np.clip(0.28 + stone * (k * 0.62 - 0.05) + (fine - 0.5) * 0.4, 0, 1))
    oil = step(0.66, 0.85, noise(1, 9, 1.2)); c = shade(c, (0.85 + 0.3 * big) * (1 - 0.35 * oil)); c = mix(c, rgb("0b0b0c"), crack * 0.85)
    save("asphalt", 2.0, c, 0.45 * stone * (0.5 + 0.5 * k) + 0.2 * fine + 0.3 - 0.3 * crack, 0.006, 0.86 - 0.35 * oil + 0.08 * fine)

def concrete():
    fine = noise(60, 500, 0.3); mid = noise(4, 60, 1.0); big = noise(1, 6, 1.4); d1, _, k = cells(46, 46); hole = step(0.13, 0.05, d1) * (k > 0.95)
    drip = step(0.55, 0.9, noise(3, 60, 1.0, 0.12, 1.0).T if False else noise(3, 60, 1.0, 0.2))
    c = shade(rgb("8e8a82") * np.ones((N, N, 1), np.float32), 0.72 + 0.25 * mid + 0.2 * big + 0.14 * fine); c = mix(c, rgb("4b463e"), drip * 0.08); c = shade(c, 1 - 0.4 * hole)
    save("concrete", 2.0, c, 0.35 * fine + 0.4 * mid - 0.5 * hole + 0.3, 0.004, 0.84 + 0.1 * fine)

def paving():
    idx, edge, fx, fy, solid = boards(4, 3, 1.0); e = edge + (noise(4, 60) - 0.5) * 10; slab = step(5, 14, e); k = rng.random((12, 3)).astype(np.float32); m = noise(5, 120, 0.8); fine = noise(80, 500, 0.2)
    c = ramp([(0, "5d5a54"), (0.5, "7d776d"), (1, "998f80")], np.clip(k[idx, 0] * 0.7 + 0.3 * m, 0, 1)); c = shade(c, 0.75 + 0.3 * m + 0.2 * fine)
    soil = ramp([(0, "1d1812"), (0.6, "3a3020"), (1, "46502c")], noise(20, 200, 0.5)); save("paving", 2.0, mix(soil, c, slab), slab * (0.75 + 0.15 * k[idx, 1]) + 0.12 * m, 0.012, 0.85 + 0.1 * fine)

def fabric():
    T = 104; a, b = U * T, V * T; over = ((np.floor(a) + np.floor(b)) % 2); wa, wb = np.sin(np.pi * (a % 1)), np.sin(np.pi * (b % 1)); h = np.where(over > 0, wa * (0.55 + 0.45 * wb), wb * (0.55 + 0.45 * wa))
    thread = np.where(over > 0, rng.random(T)[a.astype(int) % T], rng.random(T)[b.astype(int) % T]).astype(np.float32); fuzz = noise(150, 500, 0.0); wear = noise(1, 9, 1.3)
    c = shade(rgb("d9d4ca") * np.ones((N, N, 1), np.float32), (0.7 + 0.2 * h) * (0.89 + 0.14 * thread) * (0.88 + 0.2 * wear) + 0.07 * (fuzz - 0.5)); save("fabric", 0.6, c, h * 0.85 + 0.15 * fuzz, 0.0008, 0.93, relief=0.3)

def knit():
    cols, rows = 32, 40; a, b = (U * cols) % 1, V * rows; side = np.where(a < 0.5, 1.0, -1.0); s = np.abs(a - 0.5) * 2; loop = (b + s * 0.9) % 1
    h = np.clip(np.sin(np.pi * loop), 0, 1) ** 0.7 * np.clip(np.sin(np.pi * np.clip(s, 0.04, 0.98)), 0, 1) ** 0.6; ply = 0.5 + 0.5 * np.sin(2 * np.pi * (loop * 2.5 + s * 2)); fuzz = noise(120, 500, 0.0)
    c = shade(rgb("dedad2") * np.ones((N, N, 1), np.float32), 0.38 + 0.52 * h + 0.07 * ply * h + 0.14 * (fuzz - 0.5)); save("knit", 0.22, c, 0.8 * h + 0.1 * ply * h + 0.1 * fuzz, 0.002, 0.95, relief=0.35)

def carpet():
    """Deep pile: soft tufts brushed a little this way and that."""
    d1, _, k = cells(110, 110); wear = noise(1, 7, 1.4); brushed = noise(5, 28, 0.8); h = step(0.85, 0.1, d1)
    c = shade(rgb("d2ccc0") * np.ones((N, N, 1), np.float32), 0.74 + 0.14 * h + 0.1 * (k - 0.5) + 0.12 * (wear - 0.5) + 0.12 * (brushed - 0.5)); save("carpet", 1.2, c, 0.8 * h + 0.3 * brushed, 0.003, 0.97, relief=0.3)

def leather():
    x = noise(3, 20); d1, d2, k = cells(64, 64); d3, d4, _ = cells(150, 150); crease = step(0.22, 0.02, d2 - d1); fine = step(0.25, 0.02, d4 - d3); wear = noise(1, 10, 1.3); fold = step(0.02, 0.004, np.abs(noise(1, 16, 1.6) - 0.5))
    c = ramp([(0, "2b1710"), (0.5, "5a3322"), (1, "87553a")], np.clip(0.35 + 0.5 * wear - 0.3 * crease - 0.12 * fine - 0.2 * fold + 0.1 * k, 0, 1)); save("leather", 0.5, c, 0.85 - 0.45 * crease - 0.18 * fine - 0.25 * fold, 0.0012, 0.42 + 0.3 * crease + 0.2 * (1 - wear))

def metal():
    """Painted metal, chipped to rust at worn spots. White paint, to be tinted."""
    n = 0.7 * noise(3, 80, 1.1) + 0.3 * noise(1, 5); chip = step(0.8, 0.82, n); halo = step(0.77, 0.8, n); scr = scratches(18, 260, 0.7); rust = noise(10, 250, 0.7); drip = step(0.5, 0.8, noise(2, 40, 1.0, 0.12) if False else noise(3, 30, 1.0, 0.3)) * halo
    peel = noise(80, 300, 0.4); c = shade(rgb("e4e1da") * np.ones((N, N, 1), np.float32), 0.9 + 0.1 * noise(1, 10)); c = mix(c, rgb("8e6a48"), np.clip(halo * 0.4 + drip * 0.3, 0, 0.7)); c = mix(c, rgb("77746e"), scr * 0.55)
    c = mix(c, ramp([(0, "2e1a12"), (0.5, "61361f"), (1, "8f5a33")], rust), chip); save("metal", 1.2, c, 0.8 - 0.35 * chip + 0.25 * chip * rust - 0.12 * scr + 0.04 * peel, 0.0018, 0.34 + 0.5 * chip + 0.2 * halo + 0.2 * scr, 0.0)

def steel():
    """Bare brushed metal. Neutral, to be tinted brass, steel or copper."""
    b = noise(100, 500, 0.2, 60); wear = noise(2, 30, 1.2); scr = scratches(20, 220, 0.8); c = shade(rgb("cfcdc8") * np.ones((N, N, 1), np.float32), 0.84 + 0.07 * b + 0.10 * wear); c = mix(c, rgb("4a4338"), step(0.62, 0.95, wear) * 0.1)
    save("steel", 0.6, c, 0.5 + 0.3 * b - 0.3 * scr, 0.0003, 0.26 + 0.16 * b + 0.3 * step(0.5, 0.85, wear) + 0.15 * scr, 1.0, relief=0.15)

def tiles():
    n = 5; r, q = (V * n).astype(int) % n, (U * n).astype(int) % n; fx, fy = (U * n) % 1, (V * n) % 1; k = rng.random((n * n, 3)).astype(np.float32)[r * n + q]; dx, dy = np.abs(fx - 0.5), np.abs(fy - 0.5)
    edge = (0.5 - np.maximum(dx, dy)) * N / n; tile = step(3, 7.5, edge); wavy = noise(2, 14, 1.4); craze = step(0.03, 0.008, np.abs(noise(6, 70, 1.4) - 0.5)) * (k[..., 0] > 0.7)
    c = shade(rgb("e8e4da") * np.ones((N, N, 1), np.float32), 0.86 + 0.12 * k[..., 1] + 0.05 * wavy); c = mix(c, rgb("a89c86"), craze * 0.0); grout = shade(rgb("8d857a") * np.ones((N, N, 1), np.float32), 0.65 + 0.5 * noise(30, 300, 0.4))
    save("tiles", 0.75, mix(grout, c, tile), tile * 0.85 + 0.08 * wavy + 0.04 * k[..., 2], 0.0025, 0.88 * (1 - tile) + tile * (0.12 + 0.12 * wavy + 0.2 * craze))

def bark():
    h = np.abs(noise(4, 60, 1.0, 0.22) - 0.5) * 2; d1, d2, k = cells(18, 7); plate = step(0.02, 0.3, d2 - d1 + (noise(6, 80) - 0.5) * 0.3); fine = noise(40, 400, 0.4, 0.3); hh = 0.65 * plate + 0.25 * h + 0.1 * fine
    c = ramp([(0, "15100b"), (0.4, "3b2d20"), (0.8, "65513b"), (1, "807258")], np.clip(hh * 0.9 + 0.1 * k, 0, 1)); c = mix(c, rgb("55613a"), step(0.6, 0.8, noise(2, 25)) * 0.35 * plate); save("bark", 0.8, c, hh, 0.02, 0.95)

def grass():
    h = np.zeros((N, N), np.float32); col = ramp([(0, "17130c"), (1, "33291a")], noise(10, 200, 0.6)); tone = noise(1, 9, 1.2); L = 46
    for layer in range(5):
        n = 5200; x, y = rng.random(n) * N, rng.random(n) * N; a = rng.random(n) * 6.28; b = rng.normal(0, 0.02, n); w = rng.uniform(0.5, 1.0, n); hue = rng.random(n)
        for t in range(L):
            x += np.cos(a + b * t); y += np.sin(a + b * t); top = 0.15 + 0.17 * layer + 0.12 * t / L
            for o in ((0, 0), (1, 0), (0, 1))[: 3 if t < L * 0.65 else 1]:
                iy, ix = (y + o[1]).astype(int) % N, (x + o[0]).astype(int) % N; h[iy, ix] = np.maximum(h[iy, ix], top)
                g = np.clip(0.12 + 0.13 * layer + 0.25 * t / L + 0.3 * (hue - 0.5) + 0.35 * (tone[iy, ix] - 0.5), 0, 1); col[iy, ix] = ramp([(0, "1c2712"), (0.35, "344520"), (0.7, "56692f"), (0.92, "7d8446"), (1, "9a905a")], g)
    save("grass", 2.0, col, h, 0.03, 0.92)

def soil():
    d1, _, k = cells(40, 40); clod = step(0.6, 0.1, d1) * k; m = noise(6, 200, 0.8); c = ramp([(0, "17110b"), (0.5, "352819"), (1, "5c4932")], np.clip(0.5 * m + 0.4 * clod, 0, 1)); save("soil", 1.0, c, 0.5 * m + 0.5 * clod, 0.02, 0.96)

def painted():
    """Painted wood: long soft brush strokes and a hint of grain. White, to be tinted."""
    brush = noise(10, 160, 0.7, 34); soft = noise(1, 6, 1.4); run = step(0.72, 0.9, noise(8, 90, 0.4, 40))
    save("painted", 1.0, shade(rgb("e8e6e0") * np.ones((N, N, 1), np.float32), 0.88 + 0.09 * (brush - 0.5) + 0.12 * (soft - 0.5) - 0.05 * run), 0.5 * brush + 0.3 * (1 - run), 0.0004, 0.5 + 0.14 * brush, relief=0.16)

ALL = [wood, floor, siding, brick, plaster, shingles, asphalt, concrete, paving, fabric, knit, carpet, leather, metal, steel, tiles, bark, grass, soil, painted]
os.makedirs(OUT, exist_ok=True)
for i, make in enumerate(ALL):
    if ONLY and make.__name__ not in ONLY: continue
    rng = np.random.default_rng(100 + i)
    make()
