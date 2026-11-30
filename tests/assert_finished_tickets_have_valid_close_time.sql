-- Business rule: finished tickets must have closed_at >= opened_at.
-- (is_finished already means closed_at is not null — only the chronology check is substantive.)
-- Why it matters: resolution_hours assumes a non-negative duration (Phase 3 found 0 violations today).
-- What breaks if it fails: negative resolution_hours flip SLA logic for support managers.
-- Returns rows that VIOLATE the rule. Zero rows = pass.
-- Note: primary custom test for the brief is assert_no_placeholder_mrr_in_marts (Finance CR).

select
    ticket_id,
    account_id,
    ticket_status,
    opened_at,
    closed_at,
    resolution_hours
from {{ ref('fct_tickets') }}
where is_finished
  and closed_at < opened_at
