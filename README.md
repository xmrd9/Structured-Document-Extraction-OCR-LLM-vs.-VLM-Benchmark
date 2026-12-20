# Multimodal document understanding starter

This project implements the assignment with 20 synthetic document pages, a local OCR-plus-LLM pipeline, a local vision-language pipeline, a shared extraction schema, and field-accuracy/latency/citation evaluation. The documents contain harmless fictional business records and tabular line items. Model inference runs through Ollama on your computer, without an API key or hosted-model API charges. Downloading models uses internet and disk space; inference uses your computer's resources.

## 1. Dataset

The included `documents` folder has 20 PNG page images across invoices, receipts, work orders, and delivery notes. There are two table arrangements and five deliberately pixelated lower-quality pages. `manifest.csv` records each document's condition; `labels.json` contains the known target fields for every page. Each file is a one-page document, so a page-level citation uses page number 1; extraction outputs also include a short supporting quote from that page.

Regenerate the pages on Windows:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\generate_dataset.ps1
```

The generator uses only Windows PowerShell and System.Drawing. The data is synthetic, so it is safe to share. For a stronger study, add real permission-cleared documents, remove personal information, and label the same six target fields.

## 2. Install software

Install Python 3.10 or 3.11, then install Tesseract OCR. The official Tesseract installation guide links to Windows installers: https://tesseract-ocr.github.io/tessdoc/Installation.html

Check that Tesseract is on PATH:

```powershell
tesseract --version
```

Install Ollama for Windows and download the local text and vision models:

```powershell
ollama pull qwen2.5:3b
ollama pull qwen2.5vl:3b
```

The Qwen2.5-VL model has a 3B option in the [Ollama model library](https://ollama.com/library/qwen2.5vl). Ollama documents the local [vision model and image input support](https://github.com/ollama/ollama/blob/main/docs/capabilities/vision.mdx). Keep the Ollama app running while using the scripts.

Create a virtual environment in this folder and install the Python packages:

```powershell
py -3.11 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -r requirements.txt
```

If PowerShell blocks activation, run `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass`, then activate again. If Tesseract is not on PATH, supply its full executable path to `run_ocr_llm.py --tesseract`, commonly `C:\Program Files\Tesseract-OCR\tesseract.exe`.

## 3. Confirm local models

Confirm the models are installed:

```powershell
ollama list
```

The scripts call Ollama's local generate endpoint at `http://localhost:11434/api/generate`. You can select another downloaded model with `--model MODEL_NAME`.

## 4. Run the OCR-plus-LLM baseline

Tesseract extracts text locally, then the local text model maps OCR text to the target schema:

```powershell
python run_ocr_llm.py --documents documents --output results/ocr_llm.json
```

The JSON contains document ID, elapsed request time, OCR text, and all six extracted fields. Each field has `value`, `page`, `evidence`, `confidence`, and `missing`. The prompt asks the model to use page 1 and a short exact quote as its citation, and to leave unreadable or missing values null instead of guessing.

## 5. Run the vision-language pipeline

This approach sends each page image to the local vision-capable model so it can use visual layout and table structure:

```powershell
python run_vision.py --documents documents --output results/vision.json
```

It returns the same fields and citation structure as the OCR-plus-LLM baseline.

## 6. Compare results

Run evaluation after both extraction scripts finish:

```powershell
python evaluate.py --labels labels.json --inputs results/ocr_llm.json results/vision.json --output results/evaluation.json
```

The report includes exact normalized field accuracy, average processing latency, page-citation coverage, and field accuracy by document condition for each pipeline. Review the `errors` list for every wrong field. Also manually check evidence snippets: citation coverage only verifies that a field has page 1 and a quote, not that the quote truly supports the extracted value.

## 7. Optional advanced challenge: page-level citations

The shared schema implements page citations. For every extracted field, keep its value next to the source `page` and `evidence` quote. Example:

```json
{
  "value": "INV-1041",
  "page": 1,
  "evidence": "Document no. INV-1041",
  "confidence": 0.97,
  "missing": false
}
```

For multipage documents, process all pages with stable page numbers and require the model to cite the page where each value appears. If a value is supported across pages, retain one citation per supporting page in an expanded `citations` array. Add a human review queue for low-confidence fields (for example, confidence below 0.75) and compare citation accuracy as well as citation coverage.

## Deliverables and report

Submit both pipelines, `documents/`, `manifest.csv`, `labels.json`, example output JSON files, and `results/evaluation.json`. In the comparison report, discuss field-level errors, table/layout effects, low-quality page results, processing latency, and how often page citations were present and correct. The included dataset is synthetic and single-page; real multipage scans can extend the page-citation experiment.
