-- Grain: one row per support ticket (star-schema fact).
-- Account descriptive attrs live on dim_account (join on account_id).
-- ticket_id is a degenerate dimension; is_opened_before_account_signup is a fact-level flag.
-- opened_date / closed_date both FK dim_date (role-playing: open vs close calendar).

select
    ticket_id,
    account_id,

    ticket_priority,
    ticket_category,
    ticket_status,

    opened_at,
    closed_at,
    updated_at,
    opened_date,          -- dim_date as "opened on"
    closed_date,          -- dim_date as "closed on" (null if still open)

    is_finished,
    resolution_hours,
    is_opened_before_account_signup

from {{ ref('int_tickets_enriched') }}
