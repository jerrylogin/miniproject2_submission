-- Grain: one row per account (all accounts from staging, including zero-active).
-- Rules: docs/agent/decisions.md (2026-11-29 current plan / MRR).
-- current_mrr: 0 if no active subs (known zero); null if actives exist but all mrr are placeholders
-- (sum ignores nulls → null); else sum of real active mrr.

with accounts as (

    select * from {{ ref('stg_accounts') }}

),

active_subscriptions as (

    select *
    from {{ ref('stg_subscriptions') }}
    where subscription_status = 'active'

),

active_agg as (

    select
        account_id,
        count(*) as n_active_subscriptions,
        count(*) filter (where is_mrr_placeholder) as n_active_mrr_placeholders,
        sum(mrr) as sum_active_mrr,
        sum(seats) as total_active_seats
    from active_subscriptions
    group by account_id

),

primary_subscription as (

    select
        account_id,
        subscription_id as primary_subscription_id,
        subscription_plan as current_plan
    from active_subscriptions
    qualify row_number() over (
        partition by account_id
        order by started_at desc, subscription_id desc
    ) = 1

),

joined as (

    select
        a.account_id,
        a.company_name,
        a.industry,
        a.region,
        a.signup_date,

        coalesce(agg.n_active_subscriptions, 0) as n_active_subscriptions,
        coalesce(agg.n_active_mrr_placeholders, 0) as n_active_mrr_placeholders,

        -- n_active_subscriptions distinguishes known-zero vs unknown (all placeholders)
        case
            when coalesce(agg.n_active_subscriptions, 0) = 0 then 0
            else agg.sum_active_mrr
        end as current_mrr,

        coalesce(agg.total_active_seats, 0) as total_active_seats,
        coalesce(p.current_plan, 'none') as current_plan,
        p.primary_subscription_id

    from accounts as a
    left join active_agg as agg
        on a.account_id = agg.account_id
    left join primary_subscription as p
        on a.account_id = p.account_id

)

select * from joined
