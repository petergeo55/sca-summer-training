# CNN Digit Classifier (PyTorch)

Small convolutional network trained on the scikit-learn digits dataset (1,797 grayscale 8x8 images, 10 classes). No download needed.

## Result

**95.56% accuracy on 450 unseen test images (430 correct)**, 30 epochs, 13,706 parameters, fixed seed so the run is reproducible.

| Training curves | Confusion matrix |
|---|---|
| ![](training_curves.png) | ![](confusion_matrix.png) |

Full per-class precision/recall/F1 in `results.json`.

## Run

```bash
pip install torch scikit-learn matplotlib
python cnn_digits.py
```
