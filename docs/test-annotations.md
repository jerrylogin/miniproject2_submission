# Test Annotations (Phase 8)

Full `meta.why` / `meta.breaks_if_failed` also live on the YAML tests for dbt docs.

## Screencast five (one per required type — cite Phase 3 numbers)

| Type | Test | Why (this dataset) | What breaks if it fails |
|------|------|--------------------|-------------------------|
| **unique** | `fct_tickets.ticket_id` | Grain is one row per ticket (600 distinct ids). | Duplicate id double-counts that account’s volume / support-load metrics. |
| **not_null** | `dim_account.industry` | Raw had **4** null industries; staging maps to `unknown`. | Those accounts vanish from industry breakdowns. |
| **accepted_values** | `fct_tickets.ticket_priority` | Raw had **5** spellings (High 123, high 119, URGENT 122, …); staging lower() + keep `urgent`. | `high` splits in two; SLA undercounts high priority ~half of that mass. |
| **relationships** | `fct_tickets.account_id` → `dim_account` | Phase 3 found **0** orphan tickets; test guards future loads. | One orphan drops from inner-joined revenue-vs-support reports. |
| **singular** | `assert_no_placeholder_mrr_in_marts` | Finance: `99999` is placeholder. Before: **13** active placeholders, **12** accounts inflated, max **199,998**, sum **1,362,542**. | Fake money dominates `dim_account.current_mrr` / company totals. |

Also strong: `dim_account.region` accepted_values — `'na'` is North America; pandas `read_csv` can treat `NA` as missing on export.

## Other tests (shorter)

| Test | Note |
|------|------|
| Source `subscriptions.subscription_id` unique/not_null | Protects Phase 7 snapshot `unique_key` (snapshot reads **source**, not staging). |
| Staging subscription PK tests | Protect `int_account_subscriptions` MRR/plan rollups — **not** the snapshot. |
| `assert_finished_tickets_have_valid_close_time` | Secondary guard; Phase 3 had 0 `closed_at < opened_at` rows. |
| Role-playing `opened_date` / `closed_date` → `dim_date` | `closed_date` uses `where: closed_date is not null`. |

## Pipeline note (Finance CR)

`stg_subscriptions` nulls `mrr` when it equals `var('mrr_placeholder')` (99999) and sets `is_mrr_placeholder`. Intermediate/mart sums ignore nulls. **`subscriptions_snapshot` still stores raw 99999** from source on purpose.
