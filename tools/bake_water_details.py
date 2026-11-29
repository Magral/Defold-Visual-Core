"""Bake fixed-resolution blurred particles and swimming wake sprites."""
import argparse
from pathlib import Path

import numpy as np
from PIL import Image


def build(output):
    output.mkdir(parents=True, exist_ok=True)
    axes = np.linspace(-1, 1, 128, dtype=np.float32)
    x, y = np.meshgrid(axes, axes)
    radius = np.hypot(x, y)
    angle = np.arctan2(y, x)
    envelope = np.clip((.28 - x) * 4, 0, 1)
    irregular = np.clip(.76 + .24 * np.cos(3 * angle + .1), 0, 1)
    alpha = {
        "haze": np.interp(radius, [0, .20, .50, .80, 1.0], [.80, .68, .30, .045, 0]),
        "wake": envelope * np.exp(-np.square((radius - .72) / .025)),
        "far_body": np.clip((.77 + .08 * np.cos(3 * angle) + .045 * np.sin(5 * angle) - radius) * 10, 0, 1)
                    * irregular,
    }
    for key, opacity in alpha.items():
        rgba = np.full((128, 128, 4), 255, dtype=np.uint8)
        rgba[:, :, 3] = (np.clip(opacity, 0, 1) * 255).astype(np.uint8)
        Image.fromarray(rgba).save(output / f"water_{key}.png", optimize=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    build(parser.parse_args().output)
