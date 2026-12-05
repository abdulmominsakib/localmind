"""Writes the line-art brain the splash screens show, from assets/images/logo.webp.

Run from the repository root:  python3 tool/generate_splash_brain.py
Needs Pillow. The brain is cropped to the same square the ASCII logo grid
(lib/features/chat/utils/ascii_logo_data.dart) samples, so it lines up with
the ASCII logo the Flutter splash dissolves it into. SIDE must match
SplashLogo.nativeSide in lib/bootstrap/components/splash_logo.dart.
"""
import os
from collections import deque
from PIL import Image, ImageFilter
src = "assets/images/logo.webp"
im = Image.open(src).convert('L')
W = im.size[0]
a = im.load()
# Label the frame (the dark component through the left edge's middle).
frame = Image.new('L', im.size, 0); f = frame.load()
q = deque([(54, W // 2)]); f[54, W // 2] = 255
while q:
    x, y = q.popleft()
    for dx, dy in ((1,0),(-1,0),(0,1),(0,-1)):
        X, Y = x+dx, y+dy
        if 0 <= X < W and 0 <= Y < W and not f[X, Y] and a[X, Y] < 200:
            f[X, Y] = 255; q.append((X, Y))
frame = frame.filter(ImageFilter.MaxFilter(9))
ink = im.point(lambda v: 255 - v)
ink.paste(0, mask=frame)
ink = ink.crop((142, 142, 938, 938))  # the square the ASCII grid samples
S = ink.size[0]; k = ink.load(); c = S / 2; r = 0
for y in range(S):
    for x in range(S):
        if k[x, y] > 128: r = max(r, ((x-c)**2 + (y-c)**2) ** .5)
print(f'max SIDE for Android 12\'s 192dp icon circle: {96 / (r / S):.0f}')
def tinted(alpha, rgb, size):
    img = Image.new('RGBA', alpha.size, rgb + (0,)); img.putalpha(alpha)
    return img.resize((size, size), Image.LANCZOS)
L = 180  # SIDE: the brain square on the native splash, in dp/pt
white = (255, 255, 255); dark = (0x0A,)*3; light = (0xEC,)*3
tinted(ink, white, 750).save('assets/images/splash_brain.png')
res = 'android/app/src/main/res'
ios = 'ios/Runner/Assets.xcassets/LaunchBrain.imageset'
for night, rgb in ((False, dark), (True, light)):
    canvas = Image.new('RGBA', (1152, 1152), (0, 0, 0, 0))  # 288dp at xxxhdpi
    b = tinted(ink, rgb, L * 4)
    canvas.paste(b, ((1152 - L * 4) // 2,) * 2, b)
    folder = f'{res}/drawable-{"night-" if night else ""}xxxhdpi'
    os.makedirs(folder, exist_ok=True)
    canvas.save(f'{folder}/splash_brain.png')
    for s in (1, 2, 3):
        name = 'LaunchBrainDark' if night else 'LaunchBrain'
        tinted(ink, rgb, L * s).save(f'{ios}/{name}@{s}x.png')
