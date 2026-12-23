from pathlib import Path
import json
import xml.etree.ElementTree as ET

import czifile
import numpy as np
from PIL import Image, ImageDraw, ImageFont
import tifffile

source = Path(r"\\Data-Server-2\个人数据\杨青宁\202612\vtf3005-40xczi(2).czi")
out_dir = source.parent
base = source.stem
raw_tiff = out_dir / f"{base}_ZMax_2Channel.ome.tif"
imagej_tiff = out_dir / f"{base}_ZMax_2Channel_ImageJ.tif"
rgb_tiff = out_dir / f"{base}_ZMax_Composite_50umScaleBar.tif"
report_path = out_dir / f"{base}_projection_report.json"

pixel_size_um = 0.20716064453125
z_step_um = 0.6
scale_bar_um = 50.0

with czifile.CziFile(str(source)) as czi:
    data = czi.asarray()

expected_shape = (1, 1, 2, 13, 1024, 1024, 1)
if tuple(data.shape) != expected_shape:
    raise RuntimeError(f"Unexpected CZI shape {data.shape}, expected {expected_shape}")

# CZI axes are H T C Z Y X 0. Project each channel independently across all 13 Z planes.
channel_stack = data[0, 0, :, :, :, :, 0]
projection = np.max(channel_stack, axis=1).astype(np.uint16)

tifffile.imwrite(
    raw_tiff,
    projection,
    ome=True,
    photometric="minisblack",
    metadata={
        "axes": "CYX",
        "Name": f"{base}_ZMax_2Channel",
        "PhysicalSizeX": pixel_size_um,
        "PhysicalSizeXUnit": "um",
        "PhysicalSizeY": pixel_size_um,
        "PhysicalSizeYUnit": "um",
        "PhysicalSizeZ": z_step_um,
        "PhysicalSizeZUnit": "um",
        "Channel": {
            "Name": ["mCherry", "DAPI"],
            # OME Color is signed RGBA 0xAARRGGBB.
            "Color": [-65536, -16776961],
        },
    },
    compression=None,
)

# ImageJ's native Composite Hyperstack metadata is separate from OME Channel@Color.
# Keep a second copy with explicit red/blue LUTs for opening directly in ImageJ.
red_lut = np.zeros((3, 256), dtype=np.uint8)
red_lut[0, :] = np.arange(256, dtype=np.uint8)
blue_lut = np.zeros((3, 256), dtype=np.uint8)
blue_lut[2, :] = np.arange(256, dtype=np.uint8)
tifffile.imwrite(
    imagej_tiff,
    projection,
    imagej=True,
    photometric="minisblack",
    metadata={
        "axes": "CYX",
        "mode": "composite",
        "unit": "um",
        "spacing": z_step_um,
        "LUTs": [red_lut, blue_lut],
    },
    compression=None,
)

# Display composite. mCherry is red and DAPI is blue.
def normalize(channel: np.ndarray) -> np.ndarray:
    low, high = np.percentile(channel, [0.1, 99.8])
    if high <= low:
        high = low + 1.0
    scaled = (channel.astype(np.float32) - low) / (high - low)
    return np.clip(scaled * 255.0, 0, 255).astype(np.uint8)

mcherry = normalize(projection[0])
dapi = normalize(projection[1])
rgb = np.zeros((projection.shape[1], projection.shape[2], 3), dtype=np.uint8)
rgb[..., 0] = mcherry
rgb[..., 2] = dapi

# Add only a 50 um bar. The numeric label is intentionally omitted from the image.
image = Image.fromarray(rgb, mode="RGB")
draw = ImageDraw.Draw(image)
width, height = image.size
bar_px = max(1, round(scale_bar_um / pixel_size_um))
margin_x = 35
margin_y = 45
bar_x1 = max(margin_x, width - margin_x - bar_px)
bar_x2 = width - margin_x
bar_y = height - margin_y
line_width = 8
draw.line((bar_x1, bar_y, bar_x2, bar_y), fill=(255, 255, 255), width=line_width)

rgb_array = np.asarray(image)
resolution = 10000.0 / pixel_size_um
tifffile.imwrite(
    rgb_tiff,
    rgb_array,
    photometric="rgb",
    resolution=(resolution, resolution),
    resolutionunit="CENTIMETER",
    metadata={
        "axes": "YXS",
        "PhysicalSizeX": pixel_size_um,
        "PhysicalSizeY": pixel_size_um,
        "PhysicalSizeXUnit": "um",
        "PhysicalSizeYUnit": "um",
    },
)

report = {
    "source": str(source),
    "projection": "Maximum intensity across all 13 Z planes",
    "input_shape_HTCZYX0": list(data.shape),
    "output_shape_CYX": list(projection.shape),
    "channels": [
        {"name": "mCherry", "color": "red", "ome_color": "#FF0000"},
        {"name": "DAPI", "color": "blue", "ome_color": "#0000FF"},
    ],
    "pixel_size_um": pixel_size_um,
    "z_step_um": z_step_um,
    "scale_bar_um": scale_bar_um,
    "scale_bar_label_in_image": False,
    "raw_two_channel_ome_tiff": str(raw_tiff),
    "imagej_composite_hyperstack_tiff": str(imagej_tiff),
    "rgb_composite_tiff": str(rgb_tiff),
}
report_path.write_text(json.dumps(report, indent=2, ensure_ascii=True), encoding="utf-8")
print(json.dumps(report, indent=2, ensure_ascii=True))
