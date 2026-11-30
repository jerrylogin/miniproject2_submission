-- Grain: one row per account (current attributes + current subscription rollup).
-- Thin mart: business logic lives in int_account_subscriptions; explicit columns = stable BI contract.
-- Ticket counts are NOT stored here — aggregate from fct_tickets with filters.

select
    account_id,
    company_name,
    industry,
    region,
    signup_date,
    current_plan,
    current_mrr,
    n_active_subscriptions,
    n_active_mrr_placeholders,
    total_active_seats
from {{ ref('int_account_subscriptions') }}
