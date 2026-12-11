"""
ocr_extract.py — Stage 1 (Preprocessing) + Stage 2 (OCR Field Extraction)

Reads a scanned document image, lightly preprocesses it, runs OCR, and pulls
out the key fields the proposal names: reference number, date, and subject.

Usage:
    from ocr_extract import extract_document
    result = extract_document("path/to/scan.png")
"""

import re
from PIL import Image, ImageFilter, ImageOps
import pytesseract

REF_PATTERN = re.compile(r"Ref\s*No[:\s]*([A-Z0-9\-]+)", re.IGNORECASE)
DATE_PATTERN = re.compile(r"Date[:\s]*([0-9]{4}-[0-9]{2}-[0-9]{2})", re.IGNORECASE)
SUBJECT_PATTERN = re.compile(r"Subject[:\s]*(.+)", re.IGNORECASE)


def preprocess(image: Image.Image) -> Image.Image:
    """Deskew is out of scope for the synthetic set (images aren't rotated),
    but denoise + contrast normalization mirrors the proposal's Stage 1."""
    img = image.convert("L")
    img = ImageOps.autocontrast(img)
    img = img.filter(ImageFilter.MedianFilter(size=3))
    return img


def extract_document(image_path: str) -> dict:
    img = Image.open(image_path)
    img = preprocess(img)
    raw_text = pytesseract.image_to_string(img)

    ref_match = REF_PATTERN.search(raw_text)
    date_match = DATE_PATTERN.search(raw_text)
    subj_match = SUBJECT_PATTERN.search(raw_text)

    return {
        "source_file": image_path,
        "raw_text": raw_text.strip(),
        "reference_number": ref_match.group(1) if ref_match else None,
        "date": date_match.group(1) if date_match else None,
        "subject": subj_match.group(1).strip() if subj_match else None,
    }


if __name__ == "__main__":
    import sys, json
    if len(sys.argv) < 2:
        print("Usage: python ocr_extract.py <image_path>")
        sys.exit(1)
    print(json.dumps(extract_document(sys.argv[1]), indent=2))
