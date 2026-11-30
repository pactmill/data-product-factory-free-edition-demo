# Data Product Factory — Free Edition demo

**30–45 minute** personal / **non-commercial** walkthrough: ODCS/ODPS in git → local/CI compile → curated table in Unity Catalog → Catalog Explorer + SQL KPI.

**Commercial-use ban:** [Databricks Free Edition](https://www.databricks.com/learn/free-edition) is for students, hobbyists, and personal learning only. It **may not be used for commercial purposes** ([limitations](https://docs.databricks.com/aws/en/getting-started/free-edition-limitations)). Customer pilots belong on the customer’s workspace or a Databricks trial / paid account—not Free Edition.

This repo is a **self-contained kit**. You do **not** need to clone the full [data-product-factory](https://github.com/pactmill/data-product-factory) monorepo. The factory remains SoT for compiler evolution (`compiler/` is a manual copy of `spikes/contract-compiler`).

**Scope lock:** Non-commercial Free Edition only. MCP / Omnigent / ZeroOps / Marketplace / S4 / commercial pilot = captions ([databricks/captions.md](databricks/captions.md)). No Factory App.

---

## Repo layout

```text
compiler/                 # ODCS/ODPS → emit + check-breaking
databricks/
  01_seed_order_facts.sql # CREATE SCHEMA/TABLE + seed (ODCS grain)
  02_kpi_open_orders.sql  # Named KPI for S1 consume
  captions.md             # Partner-surface captions
docs/LIMITATIONS.md       # Short fit/gaps table
```

---

## Step-by-step (30–45 min)

### 0. Preconditions

- [ ] Agree this is **non-commercial** personal use only  
- [ ] Laptop with Python 3.11+, git  
- [ ] This repo cloned  
- [ ] Optional: Databricks CLI if you will try `bundle deploy`

### 1. Account → workspace

1. Sign up at [Databricks Free Edition](https://www.databricks.com/learn/free-edition).  
2. Open the provisioned workspace (serverless-ready).  
3. Optional: **Verify identity (LinkedIn)** for higher fair-use limits.  
4. Confirm **Catalog** is visible and you can start a **SQL warehouse** or serverless notebook.

### 2. Contracts in git (SoT)

Open:

- `compiler/fixtures/customer_order_facts.odcs.yaml`
- `compiler/fixtures/customer_order_facts.odps.yaml`

Narrate: product identity + SLA live in git (not in a Factory App).

### 3. Compile locally (control plane)

```bash
cd compiler
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
PYTHONPATH=. python3 -m dpf_compiler compile \
  --odcs fixtures/customer_order_facts.odcs.yaml \
  --odps fixtures/customer_order_facts.odps.yaml \
  --out out/
```

Show `out/jsonschema.json`, `out/expectations.json`, `out/monitor_freshness.yaml`, `out/mcp_tool.json`.

### 4. Breaking-change gate (CI story)

```bash
PYTHONPATH=. python3 -m dpf_compiler check-breaking \
  --before fixtures/customer_order_facts.odcs.yaml \
  --after fixtures/customer_order_facts.breaking.odcs.yaml
echo $?   # expect 1
```

GitHub Actions (`.github/workflows/ci.yml`) runs the same compile + expected-fail breaking check on PRs.

### 5. Materialize curated table in UC

1. Open SQL editor / SQL notebook on the Free Edition warehouse.  
2. `USE CATALOG` your workspace catalog; run [`databricks/01_seed_order_facts.sql`](databricks/01_seed_order_facts.sql).  
3. Table grain matches ODCS: one row per `order_id` with `customer_id`, `status`, `total_cents`, `updated_at`.  
4. Optional: paste expectation names from `compiler/out/expectations.json` as comments (honesty: spike does **not** run Great Expectations on the warehouse).

**Optional DAB:** if CLI auth works, deploy a notebook/job that refreshes the table. If auth/quotas fail—**stop** and keep the SQL path. Do not invent multi-target `staging`/`prod` on one Free Edition workspace.

### 6. Verify consume (S1 abbreviated)

1. **Catalog Explorer** — find `dpf_demo.customer_order_facts`.  
2. **SQL** — run [`databricks/02_kpi_open_orders.sql`](databricks/02_kpi_open_orders.sql) (open orders = `placed|paid|shipped`; seed expects count **4**, total **34097** cents).  
3. Optional — Genie on the table if present.  
4. Show `compiler/out/mcp_tool.json` as the **emitted RO port**; live Gateway wire-up = partner / trial workspace.

### 7. Closing captions (60–90 s)

See [`databricks/captions.md`](databricks/captions.md): Gateway/MCP-RO, Omnigent, ZeroOps, Marketplace, S4 bootstrap, commercial pilot.

---

## Success criteria

1. UC Catalog Explorer shows the demo curated table.  
2. `compile` produced schema + expectations + freshness + **MCP stub**.  
3. `check-breaking` failed on the breaking fixture (exit ≠ 0).  
4. SQL KPI returned expected grain (no Factory App).  
5. Presenter labeled Gateway/MCP, Omnigent, ZeroOps, Marketplace, and commercial use as **out of Free Edition scope**.  
6. No claim that Free Edition is production or a paid-pilot environment.

**Stretch:** Genie answers the same KPI; one Job or DAB deploy refreshed the table.

---

## Limitations & deep docs

- Short table: [`docs/LIMITATIONS.md`](docs/LIMITATIONS.md)  
- Factory setup / research (full monorepo): [free-edition-demo-setup.md](https://github.com/pactmill/data-product-factory/blob/main/docs/branding/free-edition-demo-setup.md) (private R&D; ask for access if needed), [implementation-roadmap](https://github.com/pactmill/data-product-factory), plugins marketplace [data-product-factory-plugins](https://github.com/pactmill/data-product-factory-plugins)

## License

MIT — see [`LICENSE`](LICENSE). The NOTICE therein restates the Free Edition commercial-use ban.
