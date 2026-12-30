# Qwen Image 3.5 API: cURL Quickstart

```bash
export POYO_API_KEY="YOUR_POYO_API_KEY_HERE"
export POYO_BASE_URL="https://api.poyo.ai"
```

## 1. Text-to-Image (1K, 2.4 credits / $0.012)

```bash
curl -X POST "$POYO_BASE_URL/api/generate/submit" \
  -H "Authorization: Bearer $POYO_API_KEY" \
  -H "Content-Type: application/json" \
  -d @payloads/qwen-image-3.5-text-to-image-1k.json
```

## 2. Text-to-Image (2K, 4.8 credits / $0.024)

```bash
curl -X POST "$POYO_BASE_URL/api/generate/submit" \
  -H "Authorization: Bearer $POYO_API_KEY" \
  -H "Content-Type: application/json" \
  -d @payloads/qwen-image-3.5-text-to-image-2k.json
```

## 3. Native Transparent PNG (`background: "transparent"`)

```bash
curl -X POST "$POYO_BASE_URL/api/generate/submit" \
  -H "Authorization: Bearer $POYO_API_KEY" \
  -H "Content-Type: application/json" \
  -d @payloads/qwen-image-3.5-transparent-png.json
```

`background: "transparent"` requires `output_format` set to `png` or `webp`, and cannot be combined with `consistent_edit: true`.

## 4. Consistent Edit (`consistent_edit: true`, 1 reference image)

```bash
curl -X POST "$POYO_BASE_URL/api/generate/submit" \
  -H "Authorization: Bearer $POYO_API_KEY" \
  -H "Content-Type: application/json" \
  -d @payloads/qwen-image-3.5-consistent-edit.json
```

Supplying `image_urls` switches the request into Edit mode (`size` defaults to `auto`). `consistent_edit: true` preserves unedited regions across 100+ iterative turns. Billing for this 1K + 1 reference call: `2.4 + 1.6 = 4.0 credits ($0.020)`.

## 5. Multi-Reference Consistent Edit (2–10 reference images)

```bash
curl -X POST "$POYO_BASE_URL/api/generate/submit" \
  -H "Authorization: Bearer $POYO_API_KEY" \
  -H "Content-Type: application/json" \
  -d @payloads/qwen-image-3.5-multi-reference-edit.json
```

Pass 1 to 10 public image URLs in `image_urls` and reference them by order (`image 1`, `image 2`, etc.) in `prompt`. Billing formula: `output_credits * n + 1.6 * len(image_urls)`.

## 6. Poll Task Status

Save `data.task_id` from the submit response (verify both HTTP status and JSON `code == 200`), then poll until `data.status` is `finished` or `failed`:

```bash
curl "$POYO_BASE_URL/api/generate/status/<task_id>" \
  -H "Authorization: Bearer $POYO_API_KEY"
```

For production workloads, pass a top-level HTTPS `callback_url` and verify HMAC-SHA256 webhook signatures (`X-Webhook-Timestamp` and `X-Webhook-Signature`). Download output files promptly—generated files are retained for 3 days.

See [README.md](../README.md) and [docs/production-notes.md](../docs/production-notes.md) for full details.
