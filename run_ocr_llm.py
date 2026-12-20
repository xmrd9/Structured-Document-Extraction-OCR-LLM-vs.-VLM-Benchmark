"""OCR-plus-LLM baseline. Tesseract reads text; an LLM maps it to the target schema."""
import argparse
import json
from pathlib import Path

import pytesseract
from PIL import Image

from extract_common import extraction_prompt, request_json


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--documents", default="documents")
    parser.add_argument("--output", default="results/ocr_llm.json")
    parser.add_argument("--model", default="qwen2.5:3b")
    parser.add_argument("--endpoint", default="http://localhost:11434/api/generate")
    parser.add_argument("--tesseract", default="", help="Optional full path to tesseract.exe")
    args = parser.parse_args()
    if args.tesseract:
        pytesseract.pytesseract.tesseract_cmd = args.tesseract
    results = []
    for image_path in sorted(Path(args.documents).glob("*.png")):
        text = pytesseract.image_to_string(Image.open(image_path), config="--psm 6")
        data, seconds = request_json(args.model, extraction_prompt(text), endpoint=args.endpoint)
        results.append({"id": image_path.stem, "method": "ocr_llm", "seconds": round(seconds, 3),
                        "ocr_text": text, "fields": data.get("fields", {})})
        print(f"{image_path.stem}: {round(seconds, 2)} sec")
    out = Path(args.output); out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(results, indent=2), encoding="utf-8")
    print(f"Saved {len(results)} documents to {out}")


if __name__ == "__main__":
    main()
