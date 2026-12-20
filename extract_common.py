import json
import time
import urllib.request

FIELDS = ["document_type", "document_id", "organization", "date", "amount", "status"]


def extraction_prompt(content):
    return f"""Extract these fields from the supplied single-page document. Return only a JSON object with this exact shape:
{{"fields": {{"document_type": {{"value": null, "page": null, "evidence": null, "confidence": 0.0, "missing": true}}}}}}
Include all six fields: {', '.join(FIELDS)}. Use the document's page number (1) for every supported value. Evidence must be a short exact visible quote supporting the value. If absent or unreadable, set value/page/evidence to null and missing to true. Never guess. Confidence is from 0 to 1.

Document input:
{content}"""


def request_json(model, prompt, image_base64=None, endpoint="http://localhost:11434/api/generate"):
    payload = {"model": model, "prompt": prompt, "stream": False, "format": "json"}
    if image_base64:
        payload["images"] = [image_base64]
    start = time.perf_counter()
    request = urllib.request.Request(endpoint, data=json.dumps(payload).encode("utf-8"),
                                     headers={"Content-Type": "application/json"}, method="POST")
    with urllib.request.urlopen(request, timeout=600) as response:
        data = json.loads(response.read().decode("utf-8"))
    elapsed = time.perf_counter() - start
    return json.loads(data["response"]), elapsed
