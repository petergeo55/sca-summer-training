# Classifier Evaluation Report — SYNTHETIC Demo Data

Generated: 2026-08-30T10:51:29.467134+00:00

> **Important:** this report is produced from a locally generated, fully synthetic document set (see `generate_synthetic_data.py`), created because no real SCA documents may be used without approval and anonymization. It demonstrates that the pipeline runs end-to-end and is trainable. It is **not** a measurement of real-world accuracy and must not be quoted as such in the final submission. Re-run this script against the approved, anonymized real sample set (proposal Section 2.3) to produce the real evidence for Section 12/13.

Train samples: 320 · Test samples: 80 · Categories: memo, procurement_form, technical_report, correspondence

## Training History

| Epoch | Train Loss | Test Loss | Test Accuracy |
|---|---|---|---|
| 1 | 1.3937 | 1.3964 | 0.1375 |
| 2 | 1.3864 | 1.3884 | 0.1375 |
| 3 | 1.3813 | 1.4025 | 0.1375 |
| 4 | 1.3714 | 1.3875 | 0.1375 |
| 5 | 1.368 | 1.3595 | 0.7 |
| 6 | 1.3378 | 1.3099 | 0.7 |
| 7 | 1.2635 | 1.2305 | 0.6125 |
| 8 | 1.1014 | 0.9885 | 0.7 |
| 9 | 0.8258 | 0.6286 | 0.925 |
| 10 | 0.5644 | 0.4416 | 0.7875 |
| 11 | 0.363 | 0.3188 | 0.95 |
| 12 | 0.3076 | 0.1748 | 1.0 |
| 13 | 0.2252 | 0.1298 | 1.0 |
| 14 | 0.1482 | 0.0777 | 1.0 |
| 15 | 0.1114 | 0.0701 | 1.0 |

## Per-Category Precision / Recall / F1 (final epoch, test set)

| Category | Precision | Recall | F1 | Support |
|---|---|---|---|---|
| memo | 1.00 | 1.00 | 1.00 | 21 |
| procurement_form | 1.00 | 1.00 | 1.00 | 24 |
| technical_report | 1.00 | 1.00 | 1.00 | 11 |
| correspondence | 1.00 | 1.00 | 1.00 | 24 |

Overall accuracy: **100.00%**

## Confusion Matrix (rows = true, columns = predicted)

| | memo | procurement_form | technical_report | correspondence |
|---|---|---|---|---|
| memo | 21 | 0 | 0 | 0 |
| procurement_form | 0 | 24 | 0 | 0 |
| technical_report | 0 | 0 | 11 | 0 |
| correspondence | 0 | 0 | 0 | 24 |
