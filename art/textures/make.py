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
    tone = 0.62 + 0.34 * (patch - 0.5) + 0.3 * (fibre - 0.5) - 0.42 * line - 0.08 * pores - 0.34 * eye - 0.42 * knot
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
    return np.clip(0.6 + 0.36 * (noise(1, 6, 1.3, 3) - 0.5) + 0.32 * (noise(12, 200, 0.7, 30) - 0.5) - 0.36 * line, 0, 1), step(0.72, 0.88, noise(60, 420, 0.1, 24))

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
    """Painted boards that overlap: brushed along the board, a bright lower lip, soft shade under it, and a few nails. White, to be tinted."""
    rows = 6; f = (V * rows) % 1; r = (V * rows).astype(int) % rows; k = rng.random((rows, 3)).astype(np.float32); t = at(noise(5, 80, 0.9, 16), X + k[r, 0] * N, Y); lip = step(0.965, 0.985, f); edge = step(0.86, 0.95, f) * (1 - lip)
    u = (U + k[r, 1]) % 1; jx = np.abs(u - 0.5) * N; joint = 1 - step(1.0, 2.6, jx); nail = 1 - step(3.0, 4.6, np.hypot(jx - 16, (f - 0.8) * N / rows))
    c = shade(rgb("ece8df") * np.ones((N, N, 1), np.float32), 0.86 + 0.1 * k[r, 2] + 0.16 * (t - 0.5) + 0.05 * edge); under = step(0.2, 0.0, f)
    c = mix(c, rgb("8b8475"), 0.34 * under); c = mix(c, rgb("2f2b27"), np.clip(joint * 0.7 + lip * 0.6 + nail * 0.35, 0, 0.9))
    save("siding", 1.2, c, f * (1 - lip) * 0.85 + 0.05 * t + 0.05 * edge - 0.12 * joint - 0.06 * nail + 0.1, 0.016, 0.5 + 0.14 * t + 0.15 * under, relief=0.6)

def brick():
    """Chunky hand-laid bricks: soft pillow edges, a light brushed top, a few darker ones, clean pale mortar."""
    rows, cols = 10, 4; wx, wy = (noise(2, 14, 1.0) - 0.5) * 22, (noise(2, 14, 1.0) - 0.5) * 22; x, y = X + wx, Y + wy
    r = np.floor(y / N * rows).astype(int); cx = x / N * cols + (r % 2) * 0.5; ci = np.floor(cx).astype(int); idx = (r % rows) * cols + ci % cols
    fx, fy = cx % 1, (y / N * rows) % 1; ex, ey = np.minimum(fx, 1 - fx) * N / cols, np.minimum(fy, 1 - fy) * N / rows
    k = rng.random((rows * cols, 4)).astype(np.float32); R = 17; edge = R - np.hypot(np.maximum(R - ex, 0), np.maximum(R - ey, 0)); edge = np.where((ex > R) | (ey > R), np.minimum(np.minimum(ex, ey), R), edge)
    body = step(4, 8, edge); pillow = step(4, 17, edge); stroke = noise(6, 60, 0.9, 5); soft = noise(1, 9, 1.2); nick = step(0.8, 0.86, noise(10, 46, 0.6)) * step(16, 9, edge)
    c = ramp([(0, "6b3528"), (0.3, "87432f"), (0.65, "a3553b"), (0.9, "b86a48"), (1, "9b7560")], np.clip(k[idx, 0] * 0.85 + (soft - 0.5) * 0.3, 0, 1))
    c = shade(c, (0.93 + 0.14 * stroke) * (1.1 - 0.2 * fy) * (0.86 + 0.14 * pillow)); c = mix(c, rgb("5a2f25"), nick * 0.45)
    mortar = shade(rgb("a79c8c") * np.ones((N, N, 1), np.float32), 0.8 + 0.25 * noise(8, 90, 0.6))
    save("brick", 1.1, mix(mortar, c, body), body * (0.35 + 0.45 * pillow + 0.1 * k[idx, 1]) + 0.05 * stroke - 0.12 * nick, 0.012, 0.78 + 0.1 * stroke, relief=0.7)

def plaster():
    """Hand-smoothed plaster: wide sweeps of the trowel that overlap like fans, with a fine ridge where each one stopped."""
    tone, height, ridge = np.full((N, N), 0.5, np.float32), np.zeros((N, N), np.float32), np.zeros((N, N), np.float32)
    for _ in range(85):
        cx, cy, r, a, side = rng.random(), rng.random(), rng.uniform(0.08, 0.17), rng.random() * 6.28, rng.choice([-1, 1])
        dx, dy = (U - cx + 0.5) % 1 - 0.5, (V - cy + 0.5) % 1 - 0.5; d = np.hypot(dx, dy)
        turn = np.abs((np.arctan2(dy, dx) - a + np.pi) % (2 * np.pi) - np.pi); sweep = step(1.0, 0.5, turn) * step(r, r * 0.97, d) * step(r * 0.45, r * 0.8, d)
        tone = tone * (1 - 0.6 * sweep) + (0.5 + side * 0.3) * 0.6 * sweep; ridge = ridge * (1 - 0.8 * sweep) + step(0.05, 0.0, np.abs(d / r - 0.95)) * step(0.9, 0.3, turn) * 0.35; height = np.maximum(height * (1 - 0.6 * sweep), sweep * d / r)
    fine = noise(30, 200, 0.6); soft = noise(1, 5, 1.4)
    c = shade(rgb("e8e3d8") * np.ones((N, N, 1), np.float32), 0.88 + 0.17 * (tone - 0.5) + 0.12 * (soft - 0.5) + 0.05 * (fine - 0.5) + 0.05 * np.clip(ridge, 0, 1))
    save("plaster", 2.0, c, 0.5 * blur(height, 3) + 0.12 * blur(np.clip(ridge, 0, 1), 1.5) + 0.06 * fine, 0.0024, 0.86 + 0.08 * fine, relief=0.2)

def shingles():
    """Fat rounded shingles in even rows that meet at the edges of the picture; each its own tone, with a brushed grain and a worn lip."""
    rows, cols = 6, 6; low = 0.0; best = np.zeros((N, N, 3), np.float32); high = np.zeros((N, N), np.float32); k = rng.random((rows * cols, 4)).astype(np.float32)
    grainy = noise(5, 90, 0.8, 0.16); soft = noise(1, 8, 1.2)
    for row in range(rows, -2, -1): # from the bottom up: the rounded ends of every row hang over the next one
        ri = row % rows; cx = U * cols + (ri % 2) * 0.5; ci = np.floor(cx).astype(int) % cols; fx = cx % 1; idx = ri * cols + ci
        f = V * rows - row; w = np.abs(fx - 0.5) * 2; end = 1.0 + 0.24 * k[idx, 1] * 0.35 + 0.17 * np.sqrt(np.clip(1 - w ** 3, 0, 1)); d = (end - f) * N / rows; side = np.minimum(fx, 1 - fx) * N / cols
        on = step(0, 2.5, d) * (f >= 0); lip = step(12, 2, d) * on; gap = step(5, 1.5, side)
        c = ramp([(0, "47484c"), (0.5, "57585b"), (1, "6a6864")], np.clip(0.12 + 0.76 * k[idx, 0] + 0.25 * (soft - 0.5), 0, 1))
        c = shade(c, (0.92 + 0.18 * grainy) * (0.66 + 0.4 * step(0.12, 0.62, f)) * (1 + 0.22 * lip) * (1 - 0.55 * gap)); h = (0.2 + 0.55 * np.clip(f, 0, 1.3)) * (1 - 0.35 * gap) + 0.07 * k[idx, 2]
        t = on * (f <= 1.4); best = mix(best, c, t); high = high * (1 - t) + h * t
        under = step(26, 0, -d) * (d < 0) * (f < 1.6) * (f > 0.5); under = under * (row >= 0) if row < rows else under; best = shade(best, 1 - 0.42 * under) # shadow under the end
    save("shingles", 1.0, best, high + 0.04 * grainy, 0.014, 0.86 + 0.08 * grainy, relief=0.35)

def asphalt():
    d1, d2, k = cells(110, 110); stone = step(0.55, 0.15, d1); fine = noise(100, 500, 0.1); big = noise(1, 8, 1.3)
    crack = step(0.010, 0.002, np.abs(noise(2, 60, 1.7) - 0.5)) * step(0.5, 0.66, noise(1, 5))
    c = ramp([(0, "1f2022"), (0.5, "37383a"), (0.85, "56554f"), (1, "7b776d")], np.clip(0.28 + stone * (k * 0.62 - 0.05) + (fine - 0.5) * 0.4, 0, 1))
    oil = step(0.66, 0.85, noise(1, 9, 1.2)); c = shade(c, (0.85 + 0.3 * big) * (1 - 0.35 * oil)); c = mix(c, rgb("0b0b0c"), crack * 0.85)
    save("asphalt", 2.0, c, 0.45 * stone * (0.5 + 0.5 * k) + 0.2 * fine + 0.3 - 0.3 * crack, 0.006, 0.86 - 0.35 * oil + 0.08 * fine)

def concrete():
    """Soft stone: big brushed patches, a few flat dents with a light edge."""
    fine = noise(20, 160, 0.6); mid = noise(3, 24, 1.0, 1.8); big = noise(1, 6, 1.4); dent = step(0.77, 0.81, noise(3, 16, 0.9)); rim = np.clip(blur(dent, 3) - np.roll(blur(dent, 3), 5, 0), -1, 1)
    c = shade(rgb("98938a") * np.ones((N, N, 1), np.float32), 0.8 + 0.2 * mid + 0.2 * big + 0.08 * fine - 0.07 * dent - 0.35 * rim)
    save("concrete", 2.0, c, 0.4 * mid - 0.3 * dent + 0.12 * fine + 0.4, 0.006, 0.8 + 0.1 * fine, relief=0.5)

def paving():
    """Big worn flagstones with soft corners, brushed tones and moss in the joints."""
    idx, edge, fx, fy, solid = boards(4, 3, 1.0); ex, ey = np.minimum(fx, 1 - fx) * N / 3, np.minimum(fy, 1 - fy) * N / 4; R = 34
    e = np.where((ex > R) | (ey > R), np.minimum(np.minimum(ex, ey), R), R - np.hypot(np.maximum(R - ex, 0), np.maximum(R - ey, 0))) + (noise(2, 22, 0.9) - 0.5) * 13
    slab = step(6, 11, e); pillow = step(6, 28, e); k = rng.random((12, 4)).astype(np.float32); stroke = noise(4, 50, 1.0, 2.5); soft = noise(1, 7, 1.3); chip = step(0.8, 0.85, noise(6, 30, 0.7)) * step(26, 12, e); line = step(0.012, 0.004, np.abs(noise(1, 14, 1.6) - 0.5)) * (k[idx, 2] > 0.6)
    c = ramp([(0, "676158"), (0.5, "8a8276"), (1, "a89c89")], np.clip(k[idx, 0] * 0.8 + 0.3 * (soft - 0.2), 0, 1)); c = shade(c, (0.9 + 0.2 * stroke) * (0.84 + 0.18 * pillow) * (1 - 0.3 * chip) * (1 - 0.35 * line))
    moss = ramp([(0, "20251a"), (0.5, "3b4a27"), (1, "5c6f35")], noise(10, 90, 0.6)); save("paving", 2.0, mix(moss, c, slab), slab * (0.4 + 0.4 * pillow + 0.1 * k[idx, 1]) + 0.05 * stroke - 0.1 * chip - 0.1 * line, 0.018, 0.8 + 0.1 * stroke, relief=0.6)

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
    """Long chunky plates of bark that split and close again, with light worn edges."""
    d1, d2, k = cells(17, 4); wob = (noise(3, 30, 0.8, 0.3) - 0.5) * 2.2; plate = step(0.03, 0.2, d2 - d1 + wob * 0.16); top = step(0.1, 0.5, d2 - d1 + wob * 0.16); line = noise(8, 90, 0.8, 0.12); hh = 0.5 * plate + 0.3 * top + 0.14 * line
    c = ramp([(0, "2a1d13"), (0.45, "513a27"), (0.8, "7a5d40"), (1, "94775a")], np.clip(0.05 + hh * 0.8 + 0.25 * (k - 0.5) * plate, 0, 1)); c = mix(c, rgb("61733c"), step(0.66, 0.85, noise(1, 6, 1.2)) * 0.16 * plate); save("bark", 0.8, c, hh, 0.02, 0.92, relief=0.6)

def grass():
    """A painted lawn: calm patches of tone with loose tufts of wide, tapering blades laid over them."""
    tone = noise(1, 6, 1.3); mid = noise(4, 26, 0.9); h = 0.25 * mid
    stops = [(0, "2c4419"), (0.35, "44632a"), (0.7, "5f8138"), (1, "86a04c")]; col = ramp(stops, np.clip(0.3 + 0.35 * (tone - 0.5) + 0.3 * (mid - 0.5), 0, 1))
    n = 1500; order = np.sort(rng.random(n)); bx, by = rng.random(n) * N, rng.random(n) * N
    for i in range(n):
        lean = rng.normal(0, 0.35); base = 0.25 + 0.4 * order[i] + 0.35 * (tone[int(by[i]), int(bx[i])] - 0.5)
        for b in range(rng.integers(3, 6)):
            a = -np.pi / 2 + lean + (b - 2) * 0.33 + rng.normal(0, 0.1); L = int(rng.uniform(34, 62)); w0 = rng.uniform(3.2, 5.2); t = np.arange(L) / L; bend = rng.normal(0, 0.5)
            px = bx[i] + np.cumsum(np.cos(a + bend * t)); py = by[i] + np.cumsum(np.sin(a + bend * t)); wide = np.maximum(w0 * (1 - t) ** 0.8, 0.7)
            for o in range(-5, 6):
                ok = np.abs(o) <= wide; ix = (px - np.sin(a) * o)[ok].astype(int) % N; iy = (py + np.cos(a) * o)[ok].astype(int) % N
                g = np.clip(base + 0.32 * t[ok] - 0.1 + 0.05 * np.sign(o), 0, 1); col[iy, ix] = ramp(stops, g); h[iy, ix] = 0.3 + 0.3 * order[i] + 0.35 * t[ok]
    save("grass", 2.0, col, blur(h, 1.2), 0.016, 0.9, relief=0.45)

def soil():
    """Loose garden soil: round crumbs in a few sizes and the odd pebble."""
    d1, _, k = cells(26, 26); d3, _, k2 = cells(60, 60); big = step(0.5, 0.1, d1) * (0.4 + 0.6 * k); small = step(0.5, 0.1, d3) * k2; m = noise(2, 24, 1.0); peb = step(0.28, 0.2, d1) * (k > 0.94)
    c = ramp([(0, "21170f"), (0.45, "412f1f"), (1, "6d5538")], np.clip(0.3 + 0.18 * big + 0.1 * small + 0.3 * (m - 0.4), 0, 1)); c = mix(c, rgb("9a9184"), peb * 0.6); save("soil", 1.0, c, 0.55 * big + 0.25 * small + 0.2 * m, 0.014, 0.95, relief=0.3)

def painted():
    """Painted wood: long brush strokes you can follow, a hint of grain, and thin worn streaks. White, to be tinted."""
    brush = noise(8, 110, 0.8, 26); soft = noise(1, 6, 1.4); run = step(0.7, 0.86, noise(6, 60, 0.6, 30)); worn = step(0.8, 0.9, noise(5, 50, 0.7, 14))
    save("painted", 1.0, shade(rgb("e8e6e0") * np.ones((N, N, 1), np.float32), 0.87 + 0.13 * (brush - 0.5) + 0.16 * (soft - 0.5) - 0.08 * run + 0.07 * worn), 0.55 * brush + 0.3 * (1 - run) - 0.1 * worn, 0.0008, 0.44 + 0.2 * brush + 0.1 * worn, relief=0.25)

ALL = [wood, floor, siding, brick, plaster, shingles, asphalt, concrete, paving, fabric, knit, carpet, leather, metal, steel, tiles, bark, grass, soil, painted]
os.makedirs(OUT, exist_ok=True)
for i, make in enumerate(ALL):
    if ONLY and make.__name__ not in ONLY: continue
    rng = np.random.default_rng(100 + i)
    make()
