# BN-OCR-Eval

# MultiScriptEvaluator: README

## Overview

The **MultiScriptEvaluator** is a Python-based tool designed for evaluating text detection and recognition systems that handle multi-script data, including Bangla, English, emojis, and other characters. It provides detailed metrics for detection, recognition, and end-to-end system performance.

### Key Features:
- **Multi-Script Support**: Handles Bangla, English, emoji, and other script types.
- **Bengali Text Normalization**: Includes specific rules for standardizing Bengali text to reduce ambiguity in evaluation.
- **Text Metrics**: Calculates script-wise precision, recall, F1-score, and normalized edit distance (N.E.D).
- **Detection Evaluation**: Measures detection performance using Intersection over Union (IoU) and confidence thresholds.
- **End-to-End Metrics**: Combines detection and recognition results for comprehensive evaluation.

---

## File Structure

1. **`MultiScriptEvaluator` class**:
   - Core class providing all evaluation functionalities.
   - Includes methods for text normalization, character-level matching, and calculating metrics.

2. **`gt.json`**:
   - Ground truth data in JSON format.
   - Each entry includes:
     ```json
     {
       "polygon": [x1, y1, x2, y2, ...], 
       "text": "ground truth text", 
       "ignored": false
     }
     ```

3. **`pred.json`**:
   - Prediction data in JSON format.
   - Each entry includes:
     ```json
     {
       "polygon": [x1, y1, x2, y2, ...], 
       "text": "predicted text", 
       "score": 0.95
     }
     ```

4. **`main()`**:
   - Script entry point.
   - Loads `gt.json` and `pred.json` for evaluation.
   - Computes detection, recognition, and end-to-end metrics.

---

## Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/your-repo/multiscript-evaluator.git
   cd multiscript-evaluator
   ```

2. Install dependencies:
   ```bash
   pip install numpy regex shapely rapidfuzz
   ```

---

## Usage

### Running the Evaluation

1. Prepare your ground truth (`gt.json`) and prediction (`pred.json`) files in the specified format.
2. Run the `main()` script:
   ```bash
   python evaluator.py
   ```
3. Results will be printed in the console, including:
   - Detection metrics
   - Recognition metrics (script-wise and overall)
   - End-to-end evaluation metrics

---

## Outputs

### Example Outputs:

#### Detection Metrics:
```json
{
  "precision": 0.85,
  "recall": 0.90,
  "hmean": 0.875,
  "threshold": 0.5
}
```

#### Recognition Metrics:
```json
{
  "bangla_precision": 0.87,
  "bangla_recall": 0.89,
  "bangla_f1": 0.88,
  "english_precision": 0.92,
  "english_recall": 0.91,
  "english_f1": 0.915,
  "average_precision": 0.90,
  "average_recall": 0.90,
  "average_f1": 0.90,
  "1-N.E.D": 0.92
}
```

#### End-to-End Metrics:
```json
{
  "bangla": {
    "precision": 0.7395,
    "recall": 0.801,
    "hmean": 0.77088
  },
  "english": {
    "precision": 0.782,
    "recall": 0.819,
    "hmean": 0.80067
  },
  "emoji": {
    "precision": 0.765,
    "recall": 0.820,
    "hmean": 0.791
  },
  "average": {
    "precision": 0.765,
    "recall": 0.820,
    "hmean": 0.791
  }
}
```

---

## Core Functionalities

### Text Normalization
- Handles Bengali-specific rules such as:
  - Normalizing Nukta characters (e.g., য → য়).
  - Removing invalid connectors and redundant diacritics.
- English text normalization includes converting text to lowercase and removing extra spaces.

### Metrics Calculation
1. **Character-Level Matching**:
   - Script-specific counts for predicted and ground-truth characters.
   - Precision, recall, and F1-score for Bangla, English, and emoji.

2. **Detection Evaluation**:
   - IoU-based matching with adjustable thresholds.
   - Outputs precision, recall, and hmean for detection performance.

3. **End-to-End Metrics**:
   - Combines detection and recognition metrics script-wise and overall.

---

## Customization

### Parameters in `MultiScriptEvaluator`:
- `iou_threshold`: IoU threshold for matching polygons. Default: `0.5`.
- `ignore_precision_thr`: Threshold to ignore low-precision matches. Default: `0.5`.
- `score_thresholds`: List of confidence thresholds for evaluation. Default: `[0.3, 0.4, ..., 0.8]`.
- `debug`: Enable/disable debug messages. Default: `False`.

---

## Limitations

- Limited to predefined scripts (Bangla, English, and emoji).
- Requires normalized polygons for detection evaluation.

---

## License

This project is licensed under the MIT License. See `LICENSE` for details.