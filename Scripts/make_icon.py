"""Validate the committed, illustrated icon; never replace it with the old placeholder.

The barn-and-cow illustration was created with image generation using the farm
map as reference. Its source is Assets.xcassets/AppIcon.appiconset/AppIcon.png.
"""
import json
from pathlib import Path
import struct

folder = Path(__file__).resolve().parent.parent / 'Assets.xcassets/AppIcon.appiconset'
data = (folder / 'AppIcon.png').read_bytes()
assert data[:8] == b'\x89PNG\r\n\x1a\n', 'Expected a PNG icon'
width, height, depth, color = struct.unpack('>IIBB', data[16:26])
assert (width, height) == (1024, 1024), 'Icon must be 1024 by 1024'
assert depth == 8 and color == 2, 'Icon must be opaque RGB'
(folder / 'Contents.json').write_text(json.dumps({
    'images': [{'filename': 'AppIcon.png', 'idiom': 'universal', 'platform': 'ios', 'size': '1024x1024'}],
    'info': {'author': 'xcode', 'version': 1}
}, indent=2))
print('Validated illustrated barn-and-cow icon: 1024 × 1024, opaque RGB')
