"""
Small CNN image classifier (PyTorch) on the scikit-learn digits dataset.
- 1797 grayscale images, 8x8 pixels, 10 classes (digits 0-9)
- Bundled with scikit-learn, so no download is needed (works offline / on Colab)

Run:  pip install torch scikit-learn matplotlib
      python cnn_digits.py
"""
import json
import numpy as np
import torch
import torch.nn as nn
from sklearn.datasets import load_digits
from sklearn.metrics import classification_report, confusion_matrix
from sklearn.model_selection import train_test_split

SEED = 42
EPOCHS = 30
BATCH = 64
LR = 1e-3

torch.manual_seed(SEED)
np.random.seed(SEED)

# 1) Data: split into train / test, scale pixels from 0..16 to 0..1
digits = load_digits()
X = (digits.images / 16.0).astype("float32")[:, None, :, :]  # (N, 1, 8, 8)
y = digits.target.astype("int64")
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.25, stratify=y, random_state=SEED
)
X_train, X_test = torch.from_numpy(X_train), torch.from_numpy(X_test)
y_train, y_test = torch.from_numpy(y_train), torch.from_numpy(y_test)


# 2) Model: Conv -> ReLU -> Pool -> Conv -> ReLU -> Pool -> Dense
class SmallCNN(nn.Module):
    def __init__(self):
        super().__init__()
        self.features = nn.Sequential(
            nn.Conv2d(1, 16, kernel_size=3, padding=1),  # 8x8 -> 8x8
            nn.ReLU(),
            nn.MaxPool2d(2),                             # 8x8 -> 4x4
            nn.Conv2d(16, 32, kernel_size=3, padding=1), # 4x4 -> 4x4
            nn.ReLU(),
            nn.MaxPool2d(2),                             # 4x4 -> 2x2
        )
        self.classifier = nn.Sequential(
            nn.Flatten(),
            nn.Linear(32 * 2 * 2, 64),
            nn.ReLU(),
            nn.Dropout(0.25),
            nn.Linear(64, 10),
        )

    def forward(self, x):
        return self.classifier(self.features(x))


model = SmallCNN()
loss_fn = nn.CrossEntropyLoss()
opt = torch.optim.Adam(model.parameters(), lr=LR)
n_params = sum(p.numel() for p in model.parameters())

# 3) Training loop
history = {"train_loss": [], "test_acc": []}
for epoch in range(1, EPOCHS + 1):
    model.train()
    perm = torch.randperm(len(X_train))
    total = 0.0
    for i in range(0, len(perm), BATCH):
        idx = perm[i:i + BATCH]
        opt.zero_grad()
        loss = loss_fn(model(X_train[idx]), y_train[idx])
        loss.backward()
        opt.step()
        total += loss.item() * len(idx)

    model.eval()
    with torch.no_grad():
        acc = (model(X_test).argmax(1) == y_test).float().mean().item()
    history["train_loss"].append(total / len(X_train))
    history["test_acc"].append(acc)
    print(f"epoch {epoch:2d}  loss {history['train_loss'][-1]:.4f}  test_acc {acc:.4f}")

# 4) Final evaluation
model.eval()
with torch.no_grad():
    pred = model(X_test).argmax(1).numpy()
final_acc = float((pred == y_test.numpy()).mean())
print("\nFinal test accuracy:", round(final_acc, 4))
print(classification_report(y_test.numpy(), pred, digits=3))

results = {
    "dataset": "sklearn digits (8x8)",
    "train_size": len(X_train),
    "test_size": len(X_test),
    "parameters": n_params,
    "epochs": EPOCHS,
    "final_test_accuracy": round(final_acc, 4),
    "history": history,
    "confusion_matrix": confusion_matrix(y_test.numpy(), pred).tolist(),
}
with open("results.json", "w") as f:
    json.dump(results, f, indent=2)

# 5) Plots (saved as images to put in the report)
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

fig, ax = plt.subplots(1, 2, figsize=(10, 4))
ax[0].plot(history["train_loss"]); ax[0].set_title("Training loss"); ax[0].set_xlabel("epoch")
ax[1].plot(history["test_acc"]);   ax[1].set_title("Test accuracy"); ax[1].set_xlabel("epoch")
plt.tight_layout(); plt.savefig("training_curves.png", dpi=150); plt.close()

cm = np.array(results["confusion_matrix"])
fig, ax = plt.subplots(figsize=(5, 5))
ax.imshow(cm, cmap="Blues")
ax.set_title("Confusion matrix"); ax.set_xlabel("predicted"); ax.set_ylabel("true")
ax.set_xticks(range(10)); ax.set_yticks(range(10))
for i in range(10):
    for j in range(10):
        ax.text(j, i, cm[i, j], ha="center", va="center",
                color="white" if cm[i, j] > cm.max() / 2 else "black", fontsize=8)
plt.tight_layout(); plt.savefig("confusion_matrix.png", dpi=150); plt.close()
print("Saved results.json, training_curves.png, confusion_matrix.png")
