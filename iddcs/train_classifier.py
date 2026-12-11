"""
train_classifier.py

Trains DocumentCNN on the synthetic document set and writes an evaluation
report to evidence/. This demonstrates the pipeline end-to-end on
SYNTHETIC data only — it is NOT a measurement of real SCA documents or a
real accuracy claim about production performance. Re-run this same script
against the real, anonymized sample set once it is approved for use.
"""

import os
import glob
import random
import json
from datetime import datetime, timezone

import torch
import torch.nn as nn
from torch.utils.data import Dataset, DataLoader
from PIL import Image
import numpy as np
from sklearn.metrics import classification_report, confusion_matrix

from classifier_model import DocumentCNN, IMG_SIZE
from generate_synthetic_data import CATEGORIES, OUT_DIR

SOURCE_DIR = os.path.dirname(__file__)
EVIDENCE_DIR = os.path.join(SOURCE_DIR, "evidence")


class DocumentDataset(Dataset):
    def __init__(self, file_label_pairs):
        self.pairs = file_label_pairs

    def __len__(self):
        return len(self.pairs)

    def __getitem__(self, idx):
        path, label = self.pairs[idx]
        img = Image.open(path).convert("L").resize((IMG_SIZE, IMG_SIZE))
        arr = np.array(img, dtype=np.float32) / 255.0
        tensor = torch.from_numpy(arr).unsqueeze(0)  # 1 x H x W
        return tensor, label


def load_dataset():
    pairs = []
    for label_idx, cat in enumerate(CATEGORIES):
        for path in sorted(glob.glob(os.path.join(OUT_DIR, cat, "*.png"))):
            pairs.append((path, label_idx))
    random.seed(42)
    random.shuffle(pairs)
    split = int(0.8 * len(pairs))
    return pairs[:split], pairs[split:]


def run_epoch(model, loader, optimizer=None, criterion=None, device="cpu"):
    is_train = optimizer is not None
    model.train() if is_train else model.eval()
    all_preds, all_labels = [], []
    total_loss = 0.0
    with torch.set_grad_enabled(is_train):
        for x, y in loader:
            x, y = x.to(device), y.to(device)
            out = model(x)
            loss = criterion(out, y)
            if is_train:
                optimizer.zero_grad()
                loss.backward()
                optimizer.step()
            total_loss += loss.item() * x.size(0)
            preds = out.argmax(dim=1)
            all_preds.extend(preds.cpu().tolist())
            all_labels.extend(y.cpu().tolist())
    avg_loss = total_loss / len(loader.dataset)
    return avg_loss, all_preds, all_labels


def main(epochs=15, batch_size=16, lr=3e-4):
    train_pairs, test_pairs = load_dataset()
    train_ds, test_ds = DocumentDataset(train_pairs), DocumentDataset(test_pairs)
    train_loader = DataLoader(train_ds, batch_size=batch_size, shuffle=True)
    test_loader = DataLoader(test_ds, batch_size=batch_size, shuffle=False)

    model = DocumentCNN(num_classes=len(CATEGORIES))
    optimizer = torch.optim.Adam(model.parameters(), lr=lr)
    criterion = nn.CrossEntropyLoss()

    history = []
    for epoch in range(1, epochs + 1):
        train_loss, _, _ = run_epoch(model, train_loader, optimizer, criterion)
        test_loss, preds, labels = run_epoch(model, test_loader, None, criterion)
        acc = np.mean(np.array(preds) == np.array(labels))
        history.append({"epoch": epoch, "train_loss": round(train_loss, 4),
                         "test_loss": round(test_loss, 4), "test_accuracy": round(float(acc), 4)})
        print(f"Epoch {epoch}/{epochs} — train_loss={train_loss:.4f} test_loss={test_loss:.4f} test_acc={acc:.4f}")

    # final evaluation
    _, preds, labels = run_epoch(model, test_loader, None, criterion)
    report = classification_report(labels, preds, target_names=CATEGORIES, output_dict=True, zero_division=0)
    cm = confusion_matrix(labels, preds).tolist()

    os.makedirs(EVIDENCE_DIR, exist_ok=True)
    model_path = os.path.join(SOURCE_DIR, "document_cnn.pt")
    torch.save(model.state_dict(), model_path)

    report_path = os.path.join(EVIDENCE_DIR, "classifier_evaluation_report.md")
    with open(report_path, "w") as f:
        f.write("# Classifier Evaluation Report — SYNTHETIC Demo Data\n\n")
        f.write(f"Generated: {datetime.now(timezone.utc).isoformat()}\n\n")
        f.write("> **Important:** this report is produced from a locally generated, fully "
                "synthetic document set (see `generate_synthetic_data.py`), created because "
                "no real SCA documents may be used without approval and anonymization. It "
                "demonstrates that the pipeline runs end-to-end and is trainable. It is **not** "
                "a measurement of real-world accuracy and must not be quoted as such in the "
                "final submission. Re-run this script against the approved, anonymized real "
                "sample set (proposal Section 2.3) to produce the real evidence for Section 12/13.\n\n")
        f.write(f"Train samples: {len(train_pairs)} · Test samples: {len(test_pairs)} · "
                f"Categories: {', '.join(CATEGORIES)}\n\n")
        f.write("## Training History\n\n")
        f.write("| Epoch | Train Loss | Test Loss | Test Accuracy |\n|---|---|---|---|\n")
        for h in history:
            f.write(f"| {h['epoch']} | {h['train_loss']} | {h['test_loss']} | {h['test_accuracy']} |\n")
        f.write("\n## Per-Category Precision / Recall / F1 (final epoch, test set)\n\n")
        f.write("| Category | Precision | Recall | F1 | Support |\n|---|---|---|---|---|\n")
        for cat in CATEGORIES:
            r = report[cat]
            f.write(f"| {cat} | {r['precision']:.2f} | {r['recall']:.2f} | {r['f1-score']:.2f} | {int(r['support'])} |\n")
        f.write(f"\nOverall accuracy: **{report['accuracy']:.2%}**\n\n")
        f.write("## Confusion Matrix (rows = true, columns = predicted)\n\n")
        f.write("| | " + " | ".join(CATEGORIES) + " |\n")
        f.write("|---" * (len(CATEGORIES) + 1) + "|\n")
        for cat, row in zip(CATEGORIES, cm):
            f.write(f"| {cat} | " + " | ".join(str(v) for v in row) + " |\n")

    print(f"\nSaved model to {model_path}")
    print(f"Saved evaluation report to {report_path}")


if __name__ == "__main__":
    main()
