"""
generate_synthetic_data.py

Generates SYNTHETIC, fully fictional "scanned document" images that stand in for
real SCA documents during development. No real Suez Canal Authority documents,
data, or scans are used anywhere in this repository — per the confidentiality
and academic-integrity rules in the project guidelines.

Once real anonymized samples are approved for use (see proposal Section 2.3),
replace this generator's output with that real, anonymized sample set and
re-run training/evaluation.

Categories mirror the four recurring document types named in the proposal:
  memo, procurement_form, technical_report, correspondence
"""

import os
import random
from PIL import Image, ImageDraw, ImageFont

CATEGORIES = ["memo", "procurement_form", "technical_report", "correspondence"]

OUT_DIR = os.path.join(os.path.dirname(__file__), "data", "synthetic_documents")

TEMPLATES = {
    "memo": {
        "header": "INTERNAL MEMORANDUM",
        "fields": ["Ref No: MEMO-{n}", "Date: {d}", "To: Department Head", "From: Software Unit", "Subject: {s}"],
        "subjects": ["System downtime notice", "Staff schedule update", "Policy reminder", "Meeting summary"],
    },
    "procurement_form": {
        "header": "PROCUREMENT REQUEST FORM",
        "fields": ["Ref No: PROC-{n}", "Date: {d}", "Requesting Unit: Software Dept.", "Item: {s}", "Quantity: {q}"],
        "subjects": ["Network switches", "Laptop units", "Office supplies", "Server components"],
    },
    "technical_report": {
        "header": "TECHNICAL REPORT",
        "fields": ["Ref No: TR-{n}", "Date: {d}", "Prepared by: Software Unit", "Subject: {s}", "Status: Draft"],
        "subjects": ["System performance review", "Incident analysis", "Upgrade assessment", "Test results summary"],
    },
    "correspondence": {
        "header": "OFFICIAL CORRESPONDENCE",
        "fields": ["Ref No: CORR-{n}", "Date: {d}", "To: External Vendor", "From: Software Dept.", "Subject: {s}"],
        "subjects": ["Contract follow-up", "Delivery confirmation", "Clarification request", "Meeting invitation"],
    },
}


def _font(size=22):
    try:
        return ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", size)
    except Exception:
        return ImageFont.load_default()


def make_document_image(category: str, idx: int) -> Image.Image:
    tpl = TEMPLATES[category]
    img = Image.new("L", (620, 800), color=255)
    draw = ImageDraw.Draw(img)

    # slight random "scan noise" so classification isn't trivially perfect
    for _ in range(random.randint(200, 600)):
        x, y = random.randint(0, 619), random.randint(0, 799)
        draw.point((x, y), fill=random.randint(200, 245))

    header_font = _font(26)
    body_font = _font(18)

    draw.text((40, 40), tpl["header"], font=header_font, fill=0)
    draw.line((40, 80, 580, 80), fill=0, width=2)

    subj = random.choice(tpl["subjects"])
    y = 120
    for field_tpl in tpl["fields"]:
        line = field_tpl.format(
            n=1000 + idx, d=f"2026-0{random.randint(1,9)}-{random.randint(10,28)}",
            s=subj, q=random.randint(1, 50),
        )
        draw.text((40, y), line, font=body_font, fill=0)
        y += 40

    # a body paragraph block (represented as line strokes, like scanned body text)
    y += 20
    for _ in range(random.randint(6, 12)):
        line_len = random.randint(200, 540)
        draw.line((40, y, 40 + line_len, y), fill=random.randint(60, 120), width=3)
        y += 18

    return img


def generate(n_per_category=100, seed=42):
    random.seed(seed)
    os.makedirs(OUT_DIR, exist_ok=True)
    manifest = []
    for cat in CATEGORIES:
        cat_dir = os.path.join(OUT_DIR, cat)
        os.makedirs(cat_dir, exist_ok=True)
        for i in range(n_per_category):
            img = make_document_image(cat, i)
            path = os.path.join(cat_dir, f"{cat}_{i:03d}.png")
            img.save(path)
            manifest.append((path, cat))
    print(f"Generated {len(manifest)} synthetic documents across {len(CATEGORIES)} categories in {OUT_DIR}")
    return manifest


if __name__ == "__main__":
    generate()
