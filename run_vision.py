"""Vision-language extraction baseline: send each page image directly to a vision model."""
import argparse
import json
from pathlib import Path

from extract_common import extraction_prompt, request_json


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--documents", default="documents")
    parser.add_argument("--output", default="results/vision.json")
    parser.add_argument("--model", default="qwen2.5vl:3b")
    parser.add_argument("--endpoint", default="http://localhost:11434/api/generate")
    args = parser.parse_args()
    results = []
    for image_path in sorted(Path(args.documents).glob("*.png")):
        import base64
        encoded = base64.b64encode(image_path.read_bytes()).decode("ascii")
        data, seconds = request_json(args.model,
            extraction_prompt("Read the supplied page image directly, including its table and layout."),
            image_base64=encoded, endpoint=args.endpoint)
        results.append({"id": image_path.stem, "method": "vision", "seconds": round(seconds, 3),
                        "fields": data.get("fields", {})})
        print(f"{image_path.stem}: {round(seconds, 2)} sec")
    out = Path(args.output); out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(results, indent=2), encoding="utf-8")
    print(f"Saved {len(results)} documents to {out}")


if __name__ == "__main__":
    main()
