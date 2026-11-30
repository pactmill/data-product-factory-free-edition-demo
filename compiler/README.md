# Contract Compiler (demo copy)

Minimal CLI proving ODCS/ODPS → JSON Schema + expectations + freshness monitor + MCP tool stub, plus breaking-change detection.

**NOTICE:** This directory is a **manual copy** of `spikes/contract-compiler` from [pactmill/data-product-factory](https://github.com/pactmill/data-product-factory). The factory monorepo remains the source of truth for compiler evolution; sync is manual until a later release.

## Setup

```bash
cd compiler
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
```

## Compile

```bash
PYTHONPATH=. python3 -m dpf_compiler compile \
  --odcs fixtures/customer_order_facts.odcs.yaml \
  --odps fixtures/customer_order_facts.odps.yaml \
  --out out/
```

## Breaking change check (should fail)

```bash
PYTHONPATH=. python3 -m dpf_compiler check-breaking \
  --before fixtures/customer_order_facts.odcs.yaml \
  --after fixtures/customer_order_facts.breaking.odcs.yaml
echo $?   # expect 1
```
