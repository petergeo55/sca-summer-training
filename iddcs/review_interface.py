"""
review_interface.py — Stage 4: Review & Structured Output

Combines OCR extraction (Stage 2) and CNN classification (Stage 3) for a
document, flags anything below a confidence threshold for human review
(never auto-files a low-confidence guess), and writes a structured,
searchable record.

This is a batch/simulated version of the "review screen" described in the
proposal (Section 7.4) — it prints what a staff member would be asked to
confirm rather than rendering a real UI, since a UI is out of scope for the
graduation-project pilot.
"""

import os
import csv
import torch
import torch.nn.functional as F
from PIL import Image
import numpy as np

from classifier_model import DocumentCNN, IMG_SIZE
from generate_synthetic_data import CATEGORIES
from ocr_extract import extract_document

SOURCE_DIR = os.path.dirname(__file__)
MODEL_PATH = os.path.join(SOURCE_DIR, "document_cnn.pt")
EVIDENCE_DIR = os.path.join(SOURCE_DIR, "evidence")
CONFIDENCE_THRESHOLD = 0.70  # below this, flag for mandatory human review


def load_model():
    model = DocumentCNN(num_classes=len(CATEGORIES))
    model.load_state_dict(torch.load(MODEL_PATH, map_location="cpu"))
    model.eval()
    return model


def classify_document(model, image_path: str):
    img = Image.open(image_path).convert("L").resize((IMG_SIZE, IMG_SIZE))
    arr = np.array(img, dtype=np.float32) / 255.0
    tensor = torch.from_numpy(arr).unsqueeze(0).unsqueeze(0)  # 1x1xHxW
    with torch.no_grad():
        logits = model(tensor)
        probs = F.softmax(logits, dim=1).squeeze(0)
    pred_idx = int(torch.argmax(probs))
    return CATEGORIES[pred_idx], float(probs[pred_idx])


def process_document(model, image_path: str) -> dict:
    ocr_result = extract_document(image_path)
    category, confidence = classify_document(model, image_path)
    needs_review = (
        confidence < CONFIDENCE_THRESHOLD
        or ocr_result["reference_number"] is None
        or ocr_result["date"] is None
    )
    return {
        "source_file": image_path,
        "predicted_category": category,
        "classifier_confidence": round(confidence, 3),
        "reference_number": ocr_result["reference_number"],
        "date": ocr_result["date"],
        "subject": ocr_result["subject"],
        "needs_human_review": needs_review,
    }


def run_batch(image_paths, output_csv):
    model = load_model()
    records = [process_document(model, p) for p in image_paths]

    os.makedirs(os.path.dirname(output_csv), exist_ok=True)
    fieldnames = ["source_file", "predicted_category", "classifier_confidence",
                  "reference_number", "date", "subject", "needs_human_review"]
    with open(output_csv, "w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(records)

    flagged = sum(1 for r in records if r["needs_human_review"])
    print(f"Processed {len(records)} documents -> {output_csv}")
    print(f"Flagged for human review: {flagged}/{len(records)} "
          f"({flagged / len(records):.0%}) — below confidence threshold or missing a key field")
    return records


if __name__ == "__main__":
    import glob
    sample_paths = []
    for cat in CATEGORIES:
        sample_paths.extend(sorted(glob.glob(
            os.path.join(SOURCE_DIR, "data", "synthetic_documents", cat, "*.png")))[:5])
    out_path = os.path.join(EVIDENCE_DIR, "sample_structured_output.csv")
    run_batch(sample_paths, out_path)
