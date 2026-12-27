#!/usr/bin/env python3
"""Turns the simple SVGs in assets/svg/brand into Android vector drawables.

Only knows what those files use: g (translate + scale), path, circle, ellipse,
solid fills and strokes. Elements with an id keep it as name and data-pivot
becomes the pivot, so the splash animation can move them.

Usage: python3 tool/svg_to_drawable.py
"""
import re
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / 'android/app/src/main/res/drawable'
FILES = {
    'icon_background': ('ic_launcher_background', 108),
    'icon_foreground': ('ic_launcher_foreground', 108),
    'icon_monochrome': ('ic_launcher_monochrome', 108),
    'splash': ('splash_knars', 288),
}


def number(value):
    return f'{float(value):.3f}'.rstrip('0').rstrip('.')


def ellipse(cx, cy, rx, ry):
    return (f'M{number(cx - rx)} {number(cy)}'
            f'a{number(rx)} {number(ry)} 0 1 0 {number(2 * rx)} 0'
            f'a{number(rx)} {number(ry)} 0 1 0 {number(-2 * rx)} 0Z')


def convert(node, indent):
    tag = node.tag.split('}')[1]
    pad = '  ' * indent
    get = node.attrib.get
    name = f' android:name="{get("id")}"' if get('id') else ''
    if tag == 'g':
        attrs = ''
        transform = get('transform', '')
        if match := re.search(r'translate\(([-\d.]+) ([-\d.]+)\)', transform):
            attrs += f' android:translateX="{match[1]}" android:translateY="{match[2]}"'
        if match := re.search(r'scale\(([-\d.]+)\)', transform):
            attrs += f' android:scaleX="{match[1]}" android:scaleY="{match[1]}"'
        if pivot := get('data-pivot', '').split():
            attrs += f' android:pivotX="{pivot[0]}" android:pivotY="{pivot[1]}"'
        inner = ''.join(convert(child, indent + 1) for child in node)
        return f'{pad}<group{name}{attrs}>\n{inner}{pad}</group>\n'
    if tag == 'path':
        data = get('d')
    elif tag == 'circle':
        data = ellipse(float(get('cx')), float(get('cy')), float(get('r')), float(get('r')))
    elif tag == 'ellipse':
        data = ellipse(float(get('cx')), float(get('cy')), float(get('rx')), float(get('ry')))
    else:
        raise ValueError(f'{tag} is not supported')
    attrs = ''
    if get('fill', '#000000') != 'none':
        attrs += f' android:fillColor="{get("fill", "#000000")}"'
        if get('fill-rule') == 'evenodd':
            attrs += ' android:fillType="evenOdd"'
    if get('stroke'):
        attrs += f' android:strokeColor="{get("stroke")}" android:strokeWidth="{get("stroke-width")}"'
        for key in ('linecap', 'linejoin'):
            if get(f'stroke-{key}'):
                attrs += f' android:strokeLine{key[4:].title()}="{get(f"stroke-{key}")}"'
    return f'{pad}<path{name}{attrs}\n{pad}  android:pathData="{data}"/>\n'


for source, (target, size) in FILES.items():
    root = ET.parse(ROOT / f'assets/svg/brand/{source}.svg').getroot()
    body = ''.join(convert(child, 1) for child in root)
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / f'{target}.xml').write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        f'<!-- Generated from assets/svg/brand/{source}.svg by tool/svg_to_drawable.py -->\n'
        '<vector xmlns:android="http://schemas.android.com/apk/res/android"\n'
        f'  android:width="{size}dp" android:height="{size}dp"\n'
        f'  android:viewportWidth="{size}" android:viewportHeight="{size}">\n'
        f'{body}</vector>\n')
    print(target)
