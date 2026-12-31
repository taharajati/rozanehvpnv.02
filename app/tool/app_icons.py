"""Makes every icon of the program from its symbol, which it draws itself
(symbol()): the Rozaneh window of the bots' pictures, an arched window with
the sun over mountains in it. From it: the symbol alone (transparent), the
tile (the symbol in a starry night, rounded), and the tray icons:

- Android (android/app/src/main/res): an adaptive icon for Android 8+, the
  night as the background layer and the symbol as the foreground layer, 108 dp
  each, which the launcher crops to its own shape; and ic_launcher.png for
  older Android, the same tile, rounded. The status bar icon
  (res/drawable/ic_stat_logo.xml) is the symbol in white, by hand, and so
  is the themed icon's monochrome layer (res/drawable/
  ic_launcher_monochrome.xml, Android 13+), its paths on the 108 dp canvas. The
  Android TV banner (res/drawable-xhdpi/banner.png, 320 x 180 px): the
  symbol and the name in white on the same night.
- macOS (macos/Runner/Assets.xcassets/AppIcon.appiconset): the tile
  in Apple's grid, a rounded square of 824 in 1024 with room for its
  shadow, the symbol in its middle, in the sizes the icon set lists.
- Windows (windows/runner/resources/app_icon.ico): the tile, in every size
  Explorer and the taskbar use; the small sizes sharpened, since the
  taskbar shows 24 or 32 px.
- The core (core/internal/desktop): appicon.ico, the same for its
  executable (tools/winres).
- The web dashboard (core/internal/service/web/icon.png): the tile, for
  the page icon and the logo.
- The app's logo (assets/logo.png): the tile, beside its name.
- The tray icons: the window's frame on a dark tile, empty while off; while
  connecting, the sun rises in it (four frames); otherwise the sun has the
  state's color. The app's tray (assets/tray: .ico for Windows, .png for
  Linux): off, busy1 to busy4, on and idle (green), error (red). The core's
  tray (core/internal/desktop/tray: .ico for Windows, .png elsewhere): one
  icon per state, green while the proxy runs, blue while Windows' system
  proxy points at it, faded while asleep, red on an error; the first frame
  while waiting.

The fox shield of the documentation is docs/images/logo.png, kept as is.

Run from app/ after changing the symbol or the colors (needs Pillow):

    python tool/app_icons.py
"""
import os

from PIL import Image, ImageDraw, ImageEnhance, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
APP = os.path.join(HERE, '..')
CORE = os.path.join(APP, '..', 'core')
RES = os.path.join(APP, 'android', 'app', 'src', 'main', 'res')

# The symbol's height as a share of the 108 dp canvas. Launchers show about
# the middle 72 dp (67%), so 0.46 makes it about 70% of the tile.
ART = 0.46
# The tile: the night, top to bottom.
NIGHT = (15, 20, 52), (44, 28, 91)
DENSITY = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}
WINDOWS_SIZES = [16, 20, 24, 32, 40, 48, 64, 128, 256]

ADAPTIVE = '''<?xml version="1.0" encoding="utf-8"?>
<!-- The launcher icon on Android 8+: the window over the night;
     the launcher crops both layers to its own shape. On Android 13+
     with themed icons, the monochrome layer in the theme's colors.
     Made by tool/app_icons.py. -->
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
    <monochrome android:drawable="@drawable/ic_launcher_monochrome" />
</adaptive-icon>
'''


# The symbol, on the 640 grid of the Rozaneh bots' picture: a window ("rozaneh")
# with an arched top and a sill, and in it the sky, the sun, and mountains.
WHITE = (240, 243, 255, 255)
SUN = (255, 240, 195, 255)
MOUNTAINS = (73, 53, 128, 255)
SKY = (127, 214, 255), (255, 205, 150)
ARCH = (205, 142, 435, 500)
SILL = (180, 492, 461, 515)
FRAME = 13
STARS = [(115, 125, 4), (165, 65, 3), (465, 45, 3), (520, 105, 6), (543, 260, 3.5), (90, 300, 3)]


def gradient(size, top, bottom):
    column = Image.new('RGBA', (1, size[1]))
    for y in range(size[1]):
        t = y / max(1, size[1] - 1)
        column.putpixel((0, y), tuple(round(p + (q - p) * t) for p, q in zip(top, bottom)) + (255,))
    return column.resize(size)


def arch(n, k, inset=0):
    """A mask of the window's opening, inset px of the 640 grid smaller."""
    x0, y0, x1, y1 = ARCH[0] + inset, ARCH[1] + inset, ARCH[2] - inset, ARCH[3]
    mask = Image.new('L', (n, n), 0)
    d = ImageDraw.Draw(mask)
    d.ellipse([x0 * k, y0 * k, x1 * k, (y0 + x1 - x0) * k], fill=255)
    d.rectangle([x0 * k, (y0 + (x1 - x0) / 2) * k, x1 * k, y1 * k], fill=255)
    return mask


def symbol(size):
    """The window in color on transparent, on a size px square, at 2x."""
    n = size * 2
    k = n / 640
    img = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    img.paste(WHITE, (0, 0), arch(n, k))
    top, bottom = round(ARCH[1] * k), round(SILL[1] * k)
    scene = Image.new('RGBA', (n, n))
    scene.paste(gradient((n, bottom - top), *SKY), (0, top))
    d = ImageDraw.Draw(scene)
    d.ellipse([262 * k, 320 * k, 378 * k, 436 * k], fill=SUN)
    d.polygon([(x * k, y * k) for x, y in [(200, 439), (275, 400), (345, 450), (395, 415), (440, 444), (440, 510), (200, 510)]], fill=MOUNTAINS)
    img.paste(scene, (0, 0), arch(n, k, FRAME))
    ImageDraw.Draw(img).rounded_rectangle([v * k for v in SILL], radius=11 * k, fill=WHITE)
    return img.resize((size, size), Image.LANCZOS)


def backdrop(n, share, shown=1.0):
    """The night behind the window, n px: the sky's gradient, a few stars,
    and the window's glow. The window will be share of n high; shown is the
    part of n that stays visible (the adaptive icon's middle)."""
    out = gradient((n, n), *NIGHT)
    see = n * shown
    off = (n - see) / 2
    d = ImageDraw.Draw(out)
    for x, y, r in STARS:
        cx, cy, r = off + see * (0.5 + (x / 640 - 0.5) * 0.92), off + see * (0.5 + (y / 640 - 0.5) * 0.85), r * see / 640
        d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(255, 255, 255, 255))
    h = n * share
    glow = Image.new('RGBA', (n, n), (255, 170, 110, 0))
    alpha = Image.new('L', (n, n), 0)
    ImageDraw.Draw(alpha).rounded_rectangle([n / 2 - h * 0.31, n / 2 - h * 0.5, n / 2 + h * 0.31, n / 2 + h * 0.5], radius=h * 0.3, fill=150)
    glow.putalpha(alpha.filter(ImageFilter.GaussianBlur(h * 0.11)))
    out.alpha_composite(glow)
    return out


def rounded(square, radius):
    mask = Image.new('L', square.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, square.width - 1, square.height - 1], radius=radius, fill=255)
    out = Image.new('RGBA', square.size, (0, 0, 0, 0))
    out.paste(square, (0, 0), mask)
    return out


def tile_art():
    """The tile (512 px): the window in the night, rounded."""
    face = backdrop(1024, 0.7)
    face.alpha_composite(art_layer(symbol(1024), 1024, 0.7))
    return rounded(face, 205).resize((512, 512), Image.LANCZOS)


def art_layer(art, size, share):
    """The art's visible part, its larger side share of size, centered."""
    art = art.crop(art.getchannel('A').getbbox())
    scale = size * share / max(art.size)
    w, h = max(1, round(art.width * scale)), max(1, round(art.height * scale))
    layer = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    layer.alpha_composite(art.resize((w, h), Image.LANCZOS), ((size - w) // 2, (size - h) // 2))
    return layer


def tile(glyph, size):
    """The visible middle of the adaptive icon, rounded."""
    canvas = round(size * 108 / 72)
    full = backdrop(canvas, ART, 72 / 108)
    full.alpha_composite(art_layer(glyph, canvas, ART))
    cut = (canvas - size) // 2
    square = full.crop((cut, cut, cut + size, cut + size))
    mask = Image.new('L', (size, size), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, size - 1, size - 1], radius=size // 5, fill=255)
    out = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    out.paste(square, (0, 0), mask)
    return out


def android(glyph):
    for dpi, k in DENSITY.items():
        folder = os.path.join(RES, 'mipmap-' + dpi)
        os.makedirs(folder, exist_ok=True)
        px = round(108 * k)
        art_layer(glyph, px, ART).save(os.path.join(folder, 'ic_launcher_foreground.png'), optimize=True)
        backdrop(px, ART, 72 / 108).save(os.path.join(folder, 'ic_launcher_background.png'), optimize=True)
        tile(glyph, round(48 * k)).save(os.path.join(folder, 'ic_launcher.png'), optimize=True)
    folder = os.path.join(RES, 'mipmap-anydpi-v26')
    os.makedirs(folder, exist_ok=True)
    with open(os.path.join(folder, 'ic_launcher.xml'), 'w', newline='\n') as f:
        f.write(ADAPTIVE)


def tv_banner(glyph):
    """Android TV's banner, which its home screen shows in the apps row:
    the symbol and the name, 320 x 180 px (160 x 90 dp at xhdpi), on the
    icon's night, which stands out from the TV's black
    home screen as the other apps' tiles do."""
    from PIL import ImageFont
    w, h = 320, 180
    top, bottom = NIGHT
    out = Image.new('RGBA', (w, h))
    for y in range(h):
        t = y / (h - 1)
        out.paste(tuple(round(a + (b - a) * t) for a, b in zip(top, bottom)) + (255,), (0, y, w, y + 1))
    symbol = art_layer(glyph, 104, 1.0)
    font = ImageFont.truetype(os.path.join(APP, 'assets', 'fonts', 'Vazirmatn-Bold.ttf'), 30)
    name = 'Rozaneh VPN'
    draw = ImageDraw.Draw(out)
    left, top, right, bottom = draw.textbbox((0, 0), name, font=font)
    gap = 4
    x = (w - (symbol.width + gap + right - left)) // 2
    out.alpha_composite(symbol, (x, (h - symbol.height) // 2))
    draw.text((x + symbol.width + gap - left, (h - (bottom - top)) // 2 - top), name, font=font, fill=(255, 255, 255, 255))
    folder = os.path.join(RES, 'drawable-xhdpi')
    os.makedirs(folder, exist_ok=True)
    out.save(os.path.join(folder, 'banner.png'), optimize=True)


def crisp(art, size):
    """A small size: shrunk from the full art, then sharpened and given a
    little more contrast and color, which a few pixels otherwise lose."""
    image = art_layer(art, size, 1.0)
    alpha = image.getchannel('A')
    rgb = image.convert('RGB').filter(ImageFilter.UnsharpMask(radius=0.6 if size <= 24 else 0.8, percent=120, threshold=0))
    rgb = ImageEnhance.Color(ImageEnhance.Contrast(rgb).enhance(1.06)).enhance(1.10)
    out = rgb.convert('RGBA')
    out.putalpha(alpha)
    return out


def write_ico(path, art):
    # Each size drawn from the full art; up to 48 px sharpened.
    images = [crisp(art, n) if n <= 48 else art_layer(art, n, 1.0) for n in WINDOWS_SIZES]
    images[-1].save(path, format='ICO', sizes=[(n, n) for n in WINDOWS_SIZES], append_images=images[:-1])


MACOS_SIZES = [16, 32, 64, 128, 256, 512, 1024]


def macos_icon(glyph):
    """The 1024 px macOS icon: the tile, 824 px with rounded corners,
    over a soft shadow, the symbol in its middle."""
    size, body = 1024, 824
    off = (size - body) // 2
    mask = Image.new('L', (body, body), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, body - 1, body - 1], radius=round(body * 0.225), fill=255)
    shadow = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    shadow.paste((0, 0, 0, 90), (off, off + 12), mask)
    out = shadow.filter(ImageFilter.GaussianBlur(14))
    face = backdrop(body, ART * 108 / 72 * 0.9)
    face.alpha_composite(art_layer(glyph, body, ART * 108 / 72 * 0.9))
    out.paste(face, (off, off), mask)
    return out


def macos(glyph):
    folder = os.path.join(APP, 'macos', 'Runner', 'Assets.xcassets', 'AppIcon.appiconset')
    big = macos_icon(glyph)
    for n in MACOS_SIZES:
        big.resize((n, n), Image.LANCZOS).save(os.path.join(folder, 'app_icon_%d.png' % n), optimize=True)


def app_logo(tile_art):
    art_layer(tile_art, 256, 1.0).save(os.path.join(APP, 'assets', 'logo.png'), optimize=True)


def windows(tile_art):
    write_ico(os.path.join(APP, 'windows', 'runner', 'resources', 'app_icon.ico'), tile_art)


def core(tile_art):
    desktop = os.path.join(CORE, 'internal', 'desktop')
    write_ico(os.path.join(desktop, 'appicon.ico'), tile_art)
    art_layer(tile_art, 192, 1.0).save(os.path.join(CORE, 'internal', 'service', 'web', 'icon.png'), optimize=True)


# The tray's state colors: green while connected, red on an error, and the
# core's own: blue while Windows' system proxy points at the proxy, faded
# while asleep.
DOT_GOOD, DOT_BAD = (63, 225, 176), (226, 40, 80)
DOT_SET = (96, 165, 250)
TRAY_SIZES = [16, 20, 24, 32, 48, 64]


def asleep(color):
    return tuple(round(c * 0.45 + g * 0.55) for c, g in zip(color, (150, 160, 158)))


TRAY_TILE = (27, 23, 68, 255)
AMBER = (255, 190, 90)


def tray_icon(sun=None, height=0.5):
    """A tray icon (80 px): the window's white frame and sill, bold enough
    for 16 px, on a dark tile; sun is the color (RGB) of the sun in it, and
    height where it stands, from 0 (the sill) to 1 (the top)."""
    n = 320
    img = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([0, 0, n - 1, n - 1], radius=round(n * 0.22), fill=TRAY_TILE)
    white = (255, 255, 255, 255)
    for inset, color in ((0, white), (26, TRAY_TILE)):
        x0, y0, x1 = 78 + inset, 34 + inset, 242 - inset
        d.ellipse([x0, y0, x1, y0 + x1 - x0], fill=color)
        d.rectangle([x0, y0 + (x1 - x0) / 2, x1, 262], fill=color)
    if sun:
        y = 218 - 92 * height
        d.ellipse([160 - 44, y - 44, 160 + 44, y + 44], fill=sun + (255,))
    d.rounded_rectangle([50, 256, 270, 286], radius=15, fill=white)
    return img.resize((80, 80), Image.LANCZOS)


def save_ico(path, big):
    images = [big.resize((n, n), Image.LANCZOS) for n in TRAY_SIZES]
    images[-1].save(path, format='ICO', sizes=[(n, n) for n in TRAY_SIZES], append_images=images[:-1])


def tray():
    # The app's tray.
    app = os.path.join(APP, 'assets', 'tray')
    for old in os.listdir(app):
        os.remove(os.path.join(app, old))
    icons = {
        'off': tray_icon(),
        'on': tray_icon(DOT_GOOD),
        'idle': tray_icon(DOT_GOOD),
        'error': tray_icon(DOT_BAD),
    }
    # Connecting: the sun rises.
    for frame in range(1, 5):
        icons['busy%d' % frame] = tray_icon(AMBER, (frame - 1) / 3)
    for name, big in icons.items():
        save_ico(os.path.join(app, name + '.ico'), big)
        # Linux (AppIndicator) takes a .png; 64 px stays sharp when scaled.
        big.resize((64, 64), Image.LANCZOS).save(os.path.join(app, name + '.png'), optimize=True)
    # The core's tray: an .ico for Windows, a 32 px .png elsewhere.
    folder = os.path.join(CORE, 'internal', 'desktop', 'tray')
    os.makedirs(folder, exist_ok=True)
    states = {
        'running': tray_icon(DOT_GOOD),
        'set': tray_icon(DOT_SET),
        'running-asleep': tray_icon(asleep(DOT_GOOD)),
        'set-asleep': tray_icon(asleep(DOT_SET)),
        'waiting': tray_icon(AMBER, 0),
        'error': tray_icon(DOT_BAD),
        'off': tray_icon(),
    }
    for name, big in states.items():
        save_ico(os.path.join(folder, name + '.ico'), big)
        big.resize((32, 32), Image.LANCZOS).save(os.path.join(folder, name + '.png'), optimize=True)


def main():
    square = tile_art()
    glyph = symbol(1024)
    android(glyph)
    tv_banner(glyph)
    macos(glyph)
    windows(square)
    core(square)
    app_logo(square)
    tray()


if __name__ == '__main__':
    main()
