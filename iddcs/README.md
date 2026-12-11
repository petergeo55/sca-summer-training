# IDDCS: Intelligent Document Digitization & Classification System

My internship graduation project at the Suez Canal Authority: turn paper documents into organised, searchable digital records.

## Pipeline

1. A scanned page comes in.
2. **OCR** (Tesseract) extracts the text and key fields: reference number, date, subject (`ocr_extract.py`).
3. A **CNN** classifies the document type: memo, procurement form, technical report, correspondence (`classifier_model.py`, `train_classifier.py`).
4. Low-confidence results (< 70%) are **flagged for human review** (`review_interface.py`).
5. The structured record is saved as CSV.

## Data

No real SCA documents are used: they need approval and anonymisation first. `generate_synthetic_data.py` creates fictional scanned-document images so the whole pipeline can be built and tested. The evaluation in `evidence/` is on that synthetic set, so it shows the pipeline works end to end; it is not a real-world accuracy figure.

## Run

```bash
pip install -r requirements.txt      # plus the tesseract-ocr system package
python generate_synthetic_data.py
python train_classifier.py           # writes evidence/classifier_evaluation_report.md
python review_interface.py           # writes evidence/sample_structured_output.csv
```
