"""Генерирует иконку приложения в формате Icon Composer.

Использование: python3 Artwork/generate_icon.py KeySwap/Resources/AppIcon.icon
Превью: ictool <AppIcon.icon> --export-image --output-file Artwork/AppIcon.png \
        --platform macOS --rendition Default --width 1024 --height 1024 --scale 1
"""

import json
import os
import sys

BACKGROUND = "extended-srgb:0.12000,0.13000,0.18000,1.00000"
LATIN_COLOR = "#FFFFFF"
CYRILLIC_COLOR = "#FF8A3D"
STROKE_WIDTH = 38
STROKE_STYLE = 'stroke-linecap="round" stroke-linejoin="round" fill="none"'


def svg(body):
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" '
        f'viewBox="0 0 1024 1024">{body}</svg>'
    )


def stroke(path, color):
    return f'<path d="{path}" stroke="{color}" stroke-width="{STROKE_WIDTH}" {STROKE_STYLE}/>'


def glyph_q(x, y, size, color):
    radius = size / 2
    ring = f"M {x + radius} {y} A {radius} {radius} 0 1 1 {x + radius - 0.1} {y} Z"
    tail = f"M {x + size * 0.62} {y + size * 0.66} L {x + size * 1.02} {y + size * 1.04}"
    return stroke(f"{ring} {tail}", color)


def glyph_short_i(x, y, width, height, color):
    body = f"M {x} {y} L {x} {y + height} L {x + width} {y} L {x + width} {y + height}"
    breve = (
        f"M {x + width * 0.28} {y - height * 0.26} "
        f"A {width * 0.24} {height * 0.16} 0 0 0 {x + width * 0.72} {y - height * 0.26}"
    )
    return stroke(f"{body} {breve}", color)


def keycap():
    return '<rect x="200" y="200" width="624" height="624" rx="150" fill="#FFFFFF" fill-opacity="0.22"/>'


def write_icon(path):
    layers = [
        ("legends", False, glyph_q(292, 292, 190, LATIN_COLOR) + glyph_short_i(560, 590, 150, 170, CYRILLIC_COLOR)),
        ("keycap", True, keycap()),
    ]
    assets = os.path.join(path, "Assets")
    os.makedirs(assets, exist_ok=True)
    for name, _, body in layers:
        with open(os.path.join(assets, f"{name}.svg"), "w") as file:
            file.write(svg(body))
    document = {
        "fill": {"automatic-gradient": BACKGROUND},
        "groups": [{
            "layers": [{"glass": glass, "image-name": f"{name}.svg", "name": name} for name, glass, _ in layers],
            "shadow": {"kind": "neutral", "opacity": 0.5},
            "translucency": {"enabled": True, "value": 0.4},
        }],
        "supported-platforms": {"squares": ["macOS"]},
    }
    with open(os.path.join(path, "icon.json"), "w") as file:
        json.dump(document, file, indent=2)


if __name__ == "__main__":
    write_icon(sys.argv[1])
