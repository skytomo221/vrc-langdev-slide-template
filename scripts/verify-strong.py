"""Verify strong rendering after check.py; requires PyMuPDF. No repository writes.

Usage: python scripts/verify-strong.py --output build
"""
import argparse
from pathlib import Path
import pymupdf

ROOT = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument("--output", default="build")
build = (ROOT / parser.parse_args().output).resolve()

def characters(page):
    return [(char["c"], char["origin"], span["font"], span["size"], span["color"])
            for block in page.get_text("rawdict")["blocks"]
            for line in block.get("lines", []) for span in line["spans"]
            for char in span["chars"]]

def yellow(page):
    return [drawing for drawing in page.get_drawings()
            if drawing.get("fill") and all(abs(a-b) < .001
                for a, b in zip(drawing["fill"], (252/255, 238/255, 33/255))) ]

with pymupdf.open(build / "strong-marker.pdf") as marked, pymupdf.open(build / "strong-no-marker.pdf") as plain:
    assert len(marked) == len(plain) == 3
    for index, (page, reference) in enumerate(zip(marked, plain), 1):
        assert characters(page) == characters(reference), f"page {index}: marker changed text layout/style"
        fonts = {span["font"] for block in page.get_text("dict")["blocks"]
                 for line in block.get("lines", []) for span in line["spans"]
                 if span["bbox"][1] < page.rect.height - 116}
        assert "LINESeedJP_OTF-Bold" in fonts, f"page {index}: missing Bold"
        assert not any("ExtraBold" in font or "Black" in font for font in fonts), f"page {index}: excessive weight"
        assert len(yellow(page)) > len(yellow(reference)), f"page {index}: missing brand-yellow marker"
        page.get_pixmap(matrix=pymupdf.Matrix(2, 2)).save(build / f"strong-marker-{index:02}.png")
print("Passed strong checks: 3 pages; unchanged character positions, fonts, sizes and colors; Bold and brand-yellow paint")
