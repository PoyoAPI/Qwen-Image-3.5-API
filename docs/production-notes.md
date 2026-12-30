# Qwen Image 3.5 API Production Notes

## Confirmed Contract

- **Submit endpoint:** `POST https://api.poyo.ai/api/generate/submit`
- **Status endpoint:** `GET https://api.poyo.ai/api/generate/status/{task_id}`
- **Model ID:** `qwen-image-3.5`
- **Authentication:** `Authorization: Bearer <POYO_API_KEY>`
- **Task statuses:** `not_started`, `running`, `finished`, `failed`

## Input Rules & Mutual Exclusions

| Field | Requirement | Constraint |
| --- | --- | --- |
| `prompt` | required | 1–5,000 characters (English, Chinese, multilingual). |
| `image_urls` | optional | 1–10 public HTTP/HTTPS image URLs; array even for a single image. |
| `size` | optional | `1:1`, `4:3`, `3:4`, `16:9`, `9:16`, `3:2`, `2:3`, `21:9`, `auto`. Defaults to `1:1` in T2I and `auto` in Edit mode. |
| `resolution` | optional | `1K` (default) or `2K`. |
| `n` | optional | Integer `1`–`6` (default `1`). |
| `output_format` | optional | `png` (default), `jpeg`, or `webp`. |
| `background` | optional | `auto` (default) or `transparent`. `transparent` requires `output_format` to be `png` or `webp`. |
| `consistent_edit` | optional | Boolean (default `false`). Edit mode only (requires `image_urls`). **Cannot be combined with `background: "transparent"`.** |
| `enable_prompt_expansion` | optional | Boolean (default `true`). |
| `prompt_expansion_mode` | optional | `agent` (default) or `direct`. |
| `enable_thinking` | optional | Boolean (default `true`). |
| `seed` | optional | Integer `0`–`2147483647`. |
| `enable_safety_checker` | optional | Boolean (default `true`). |

## Billing Formula

1 credit = `$0.005`:

```text
total_credits = (2.4 if resolution == "1K" else 4.8) * n + 1.6 * len(image_urls)
```

- Standard rates: 1K `$0.012`, 2K `$0.024`, input reference `$0.008`.
- Top-up bonus tiers: `$500` (+5% credits, ÷1.05) and `$1,250` (+10% credits, ÷1.10 → ~$0.0109/1K, ~$0.0218/2K, ~$0.0073/ref).
- Failed tasks are not charged (exception under PoYo refund policy: Grok Imagine Image 2.0 and Grok Imagine Video 1.5 requests rejected for violating xAI terms).

## Operational Checklist

- Store `POYO_API_KEY` only in a server-side secret manager; never expose keys in client-side code or public repos.
- Validate mutually exclusive flags (`consistent_edit` + `background: "transparent"`, and `background: "transparent"` + `output_format: "jpeg"`) before submitting.
- Default rate limit is 20 new generation requests per 10 seconds per account (raisable on request), with 100+ concurrent running tasks typical. Handle HTTP `429` with bounded backoff and avoid blind submission retries before checking whether the original task was created.
- Persist `data.task_id` immediately after submission.
- Use `callback_url` in production and verify HMAC-SHA256 signatures via `X-Webhook-Timestamp` and `X-Webhook-Signature`; make webhook handlers idempotent.
- Copy output files from `data.files[].file_url` into your own durable storage promptly—generated files are retained for 3 days (billing and history records for 3 months).

## Failure Handling

Always treat non-2xx HTTP status codes **and** non-success JSON `code` values as errors. Some parameter validation failures return HTTP `200` with `code: 400` in the JSON response body. HTTP `402` indicates insufficient credit balance.

Reference: [Qwen Image 3.5 API Documentation](https://docs.poyo.ai/api-manual/image-series/qwen-image-3-5?utm_source=github&utm_medium=readme&utm_campaign=qwen-image-3-5-api)
