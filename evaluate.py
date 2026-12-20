"""Compare extracted fields with labels and report latency and page citation coverage."""
import argparse
import json
from pathlib import Path

FIELDS = ["document_type", "document_id", "organization", "date", "amount", "status"]


def norm(value):
    return " ".join(str(value or "").strip().lower().split())


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--labels", default="labels.json")
    p.add_argument("--inputs", nargs="+", default=["results/ocr_llm.json", "results/vision.json"])
    p.add_argument("--output", default="results/evaluation.json")
    args = p.parse_args()
    labels = json.loads(Path(args.labels).read_text(encoding="utf-8-sig"))
    reports = {}
    for input_file in args.inputs:
        rows = json.loads(Path(input_file).read_text(encoding="utf-8"))
        correct = total = cited = 0
        latency = []
        errors = []
        groups = {}
        for row in rows:
            truth = labels[row["id"]]
            condition = truth.get("condition", "all")
            group = groups.setdefault(condition, {"correct": 0, "total": 0})
            latency.append(float(row.get("seconds", 0)))
            for field in FIELDS:
                total += 1
                group["total"] += 1
                predicted = row.get("fields", {}).get(field, {})
                value = predicted.get("value") if isinstance(predicted, dict) else None
                if norm(value) == norm(truth[field]):
                    correct += 1
                    group["correct"] += 1
                else:
                    errors.append({"id": row["id"], "condition": condition, "field": field,
                                   "expected": truth[field], "predicted": value})
                if predicted and predicted.get("page") == 1 and predicted.get("evidence"):
                    cited += 1
        by_condition = {name: {"correct": values["correct"], "total": values["total"],
                               "field_accuracy": round(values["correct"] / values["total"], 4)}
                        for name, values in groups.items()}
        reports[Path(input_file).stem] = {
            "documents": len(rows), "fields_correct": correct, "fields_total": total,
            "field_accuracy": round(correct / total, 4) if total else 0,
            "citation_coverage": round(cited / total, 4) if total else 0,
            "mean_latency_seconds": round(sum(latency) / len(latency), 3) if latency else 0,
            "field_accuracy_by_condition": by_condition,
            "errors": errors,
        }
    output = Path(args.output); output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(json.dumps(reports, indent=2), encoding="utf-8")
    print(json.dumps(reports, indent=2))
    print(f"Saved comparison to {output}")


if __name__ == "__main__":
    main()
