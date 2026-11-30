-- Business rule (Finance): mrr = 99999 is a placeholder, not real revenue, and must never
-- reach marts as revenue.
-- Why it matters for this dataset: before scrubbing, 17 subscriptions had mrr=99999 (13 active);
-- 12 accounts had current_mrr >= 99999; max(current_mrr) was 199,998; sum(current_mrr) was 1,362,542.
-- Pipeline: stg_subscriptions nulls placeholder mrr and sets is_mrr_placeholder; int/dim sums ignore nulls.
-- Snapshot still stores raw 99999 from source by design (history of what upstream sent).
-- What breaks if it fails: account MRR and company totals are dominated by fake money; finance
-- dashboards and plan-vs-revenue analysis are wrong.
-- Returns rows that VIOLATE the rule. Zero rows = pass.

select
    account_id,
    current_mrr as suspect_mrr,
    'dim_account.current_mrr' as location
from {{ ref('dim_account') }}
where current_mrr >= {{ var('mrr_placeholder') }}

union all

select
    account_id,
    mrr as suspect_mrr,
    'stg_subscriptions.mrr' as location
from {{ ref('stg_subscriptions') }}
where mrr = {{ var('mrr_placeholder') }}

union all

select
    account_id,
    mrr as suspect_mrr,
    'stg_subscriptions.placeholder_with_mrr' as location
from {{ ref('stg_subscriptions') }}
where is_mrr_placeholder
  and mrr is not null
