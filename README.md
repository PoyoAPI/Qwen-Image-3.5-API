# Qwen Image 3.5 API: cURL, Python, and Node.js Examples

[![Qwen Image 3.5 on PoYo](https://img.shields.io/badge/Try%20on%20PoYo-qwen--image--3.5-84cc16)](https://poyo.ai/models/qwen-image-3-5?utm_source=github&utm_medium=readme&utm_campaign=qwen-image-3-5-api) [![API docs](https://img.shields.io/badge/API-docs-22d3ee)](https://docs.poyo.ai/api-manual/image-series/qwen-image-3-5?utm_source=github&utm_medium=readme&utm_campaign=qwen-image-3-5-api) [![Check](https://github.com/PoyoAPI/Qwen-Image-3.5-API/actions/workflows/check.yml/badge.svg)](https://github.com/PoyoAPI/Qwen-Image-3.5-API/actions/workflows/check.yml)

Runnable examples for Alibaba's **Qwen Image 3.5** (`qwen-image-3.5`) through PoYo's async image generation API: 1K/2K text-to-image, 100+ turn consistent editing (`consistent_edit: true`), native RGBA transparent PNG/WebP output (`background: "transparent"`), and multi-reference editing with up to 10 input images.

**Quick answer:** Send a server-side request to `POST https://api.poyo.ai/api/generate/submit` with `"model": "qwen-image-3.5"` and a Bearer API key, then poll `GET https://api.poyo.ai/api/generate/status/{task_id}` (or pass `callback_url`). Every example in this repository runs with Python 3.9+ (standard library only), Node.js 22+ (zero external dependencies), or cURL.

Pricing and schema verified on **December 30, 2026**.

## 5 Highlights of Qwen Image 3.5 on PoYo

1. **100+ Turn Consistent Editing (`consistent_edit: true`)** — Edit specific regions across iterative rounds while keeping untouched areas, lighting, and geometry pixel-consistent.
2. **Up to 10 Reference Images in One Request (`image_urls`)** — Pass 1 to 10 public image URLs to combine products, subjects, materials, and scenes in a single edit call.
3. **Native RGBA Transparent Output (`background: "transparent"`)** — Generate ready-to-composite transparent `png` or `webp` assets directly without a separate background-removal step.
4. **2K Output, Multilingual Typography & Thinking Mode** — Supports `1K` and `2K` output, crisp English/Chinese and multilingual text rendering, `enable_thinking`, and `agent` / `direct` prompt expansion (`n` up to 6 images per call).
5. **Pay-As-You-Go Pricing Starting at $0.012 / 1K Image** — Prepaid credits ($0.005/credit) never expire, with no subscription required for API use and up to 10% bonus credits on larger top-ups (~$0.0109/1K on a $1,250 top-up).

## Pricing

PoYo bills per completed task using prepaid credits (**1 credit = $0.005**). Credits never expire. Failed generations are not charged (except on Grok Imagine Image 2.0 and Grok Imagine Video 1.5 when rejected for violating xAI terms).

| Tier | Credits | Standard Rate | $500 Top-Up (+5% Bonus) | $1,250 Top-Up (+10% Bonus) |
| --- | ---: | ---: | ---: | ---: |
| **1K Output** | 2.4 credits / image | **$0.012** / image | ~$0.0114 / image | **~$0.0109** / image |
| **2K Output** | 4.8 credits / image | **$0.024** / image | ~$0.0229 / image | **~$0.0218** / image |
| **Reference Image Input (Edit)** | 1.6 credits / input | **$0.008** / input | ~$0.0076 / input | **~$0.0073** / input |

**Billing formula:**

```text
total_credits = output_credits * n + 1.6 * len(image_urls)
total_usd     = total_credits * 0.005
```

- **1K Text-to-Image (`n=1`):** `2.4 credits` = **$0.012** (~$0.0109 at $1,250 +10% top-up)
- **2K Text-to-Image (`n=1`):** `4.8 credits` = **$0.024** (~$0.0218 at $1,250 +10% top-up)
- **1K Native Transparent PNG (`n=1`):** `2.4 credits` = **$0.012** (~$0.0109 at $1,250 +10% top-up)
- **1K Consistent Edit (1 reference image, `n=1`):** `2.4 + 1.6 = 4.0 credits` = **$0.020** (~$0.0182 at $1,250 +10% top-up)
- **2K Multi-Reference Edit (2 reference images, `n=1`):** `4.8 + 3.2 = 8.0 credits` = **$0.040** (~$0.0364 at $1,250 +10% top-up)

## Quickstart

1. Create an API key in the [PoYo Dashboard](https://poyo.ai/dashboard/api-key?utm_source=github&utm_medium=readme&utm_campaign=qwen-image-3-5-api).
2. Copy `.env.example` to `.env` and replace `YOUR_POYO_API_KEY_HERE`.
3. Run one of the examples below. Each submits a task and polls until `finished` or `failed`.

```dotenv
POYO_API_KEY=YOUR_POYO_API_KEY_HERE
POYO_BASE_URL=https://api.poyo.ai
```

### cURL

```bash
curl -X POST "https://api.poyo.ai/api/generate/submit" \
  -H "Authorization: Bearer $POYO_API_KEY" \
  -H "Content-Type: application/json" \
  -d @payloads/qwen-image-3.5-text-to-image-1k.json
```

See [curl/generate.md](curl/generate.md) for transparent PNG, consistent edit, multi-reference edit, and status polling commands.

### Python (3.9+, Standard Library Only)

```bash
python3 python/generate.py
python3 python/generate.py payloads/qwen-image-3.5-transparent-png.json
python3 python/generate.py payloads/qwen-image-3.5-consistent-edit.json
python3 python/generate.py payloads/qwen-image-3.5-multi-reference-edit.json
```

### Node.js (22+, Zero External Dependencies)

```bash
node node/index.mjs
node node/index.mjs payloads/qwen-image-3.5-transparent-png.json
node node/index.mjs payloads/qwen-image-3.5-consistent-edit.json
node node/index.mjs payloads/qwen-image-3.5-multi-reference-edit.json
```

## Example Payloads

Every file in [`payloads/`](payloads) is a complete JSON request body using public input assets on `storage.poyo.ai`:

| Payload | Mode | Key Options | Estimated Credits |
| --- | --- | --- | --- |
| [`qwen-image-3.5-text-to-image-1k.json`](payloads/qwen-image-3.5-text-to-image-1k.json) | Text-to-Image | `3:4`, `1K`, `png`, `enable_thinking: true`, `agent` expansion | 2.4 ($0.012) |
| [`qwen-image-3.5-text-to-image-2k.json`](payloads/qwen-image-3.5-text-to-image-2k.json) | Text-to-Image (2K) | `16:9`, `2K`, `png`, `enable_thinking: true` | 4.8 ($0.024) |
| [`qwen-image-3.5-transparent-png.json`](payloads/qwen-image-3.5-transparent-png.json) | Native Transparent PNG | `1:1`, `1K`, `png`, `background: "transparent"` | 2.4 ($0.012) |
| [`qwen-image-3.5-consistent-edit.json`](payloads/qwen-image-3.5-consistent-edit.json) | Consistent Single-Ref Edit | `1` ref image, `size: "auto"`, `1K`, `consistent_edit: true` | 4.0 ($0.020) |
| [`qwen-image-3.5-multi-reference-edit.json`](payloads/qwen-image-3.5-multi-reference-edit.json) | Multi-Reference Edit | `2` ref images (supports up to 10), `size: "auto"`, `2K`, `consistent_edit: true` | 8.0 ($0.040) |

## Key Input Parameters

| Field | Type | Default | Notes |
| --- | --- | --- | --- |
| `prompt` | string (required) | — | 1–5,000 characters; supports English, Chinese, and multilingual text |
| `image_urls` | string[] | omitted | 1–10 public HTTP/HTTPS image URLs; supplying it enables Edit mode |
| `size` | enum | `1:1` (T2I) / `auto` (Edit) | `1:1`, `4:3`, `3:4`, `16:9`, `9:16`, `3:2`, `2:3`, `21:9`, `auto` |
| `resolution` | enum | `1K` | `1K` or `2K` |
| `n` | integer | `1` | `1`–`6` output images per call |
| `output_format` | enum | `png` | `png`, `jpeg`, `webp` |
| `background` | enum | `auto` | `auto` or `transparent` (requires `png` or `webp`; incompatible with `consistent_edit: true`) |
| `consistent_edit` | boolean | `false` | Edit mode only (requires `image_urls`); cannot be combined with `background: "transparent"` |
| `enable_prompt_expansion` | boolean | `true` | Automatic prompt enrichment |
| `prompt_expansion_mode` | enum | `agent` | `agent` or `direct` |
| `enable_thinking` | boolean | `true` | Enables reasoning before generation |
| `seed` | integer | random | `0`–`2147483647` |
| `enable_safety_checker` | boolean | `true` | Content safety filtering |

## FAQ

**Do I need a different model ID for image editing?**
No. Use `"model": "qwen-image-3.5"` for both text-to-image and editing. Adding 1–10 URLs in `input.image_urls` switches the request into Edit mode.

**Can I combine `consistent_edit: true` with `background: "transparent"`?**
No. Those two flags are mutually exclusive. Use `consistent_edit: true` for multi-turn scene edits and `background: "transparent"` with `output_format: "png"` or `"webp"` for isolated RGBA assets.

**Why do the examples check both HTTP status and `body.code`?**
Some parameter validation errors return HTTP 200 with a non-200 business `code` (such as `code: 400`) in the JSON payload. Production clients should always inspect both.

**How long are generated files retained?**
Generated files are retained for 3 days (billing and history records for 3 months). Copy results to your own object storage once `data.status` becomes `finished`.

## Repository Map

- [`payloads/`](payloads) — runnable JSON request bodies for T2I 1K, T2I 2K, Transparent PNG, Consistent Edit, and Multi-Reference Edit
- [`curl/generate.md`](curl/generate.md) — copy-paste cURL commands for submit and status polling
- [`python/generate.py`](python/generate.py) — Python 3.9+ standard-library client
- [`node/index.mjs`](node/index.mjs) — Node.js 22+ client with zero external dependencies
- [`docs/production-notes.md`](docs/production-notes.md) — input rules, billing checklist, and webhook/error guidance
- [`scripts/check.ps1`](scripts/check.ps1) & [`scripts/check.sh`](scripts/check.sh) — offline validation checks

## Links

- [Qwen Image 3.5 Model Page](https://poyo.ai/models/qwen-image-3-5?utm_source=github&utm_medium=readme&utm_campaign=qwen-image-3-5-api)
- [Qwen Image 3.5 API Documentation](https://docs.poyo.ai/api-manual/image-series/qwen-image-3-5?utm_source=github&utm_medium=readme&utm_campaign=qwen-image-3-5-api)
- [PoYo Pricing](https://poyo.ai/pricing?utm_source=github&utm_medium=readme&utm_campaign=qwen-image-3-5-api)
- [PoYo DevTools (CLI, MCP, Agent Skill)](https://github.com/PoyoAPI/poyo-devtools)
- [Awesome PoYo API](https://github.com/PoyoAPI/awesome-poyo-api)

## License

MIT
