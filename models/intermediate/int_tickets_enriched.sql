-- Grain: one row per ticket.
-- Left join accounts so support facts are never dropped by a missing account.
-- Do NOT join subscriptions here (active-sub fan-out).

with tickets as (

    select * from {{ ref('stg_tickets') }}

),

accounts as (

    select * from {{ ref('stg_accounts') }}

),

enriched as (

    select
        t.ticket_id,
        t.account_id,

        t.ticket_priority,
        t.ticket_category,
        t.ticket_status,

        t.opened_at,
        t.closed_at,
        t.updated_at,

        cast(t.opened_at as date) as opened_date,
        cast(t.closed_at as date) as closed_date,   -- null if open; role-playing FK to dim_date

        -- finished = closed OR resolved (both have closed_at); not the same as ticket_status = 'closed'
        t.closed_at is not null as is_finished,

        -- open tickets: null (not zero — unknown duration, not "resolved in 0 hours")
        case
            when t.closed_at is null then null
            else cast(epoch(t.closed_at - t.opened_at) / 3600.0 as decimal(12, 2))
        end as resolution_hours,

        a.company_name,
        a.industry,
        a.region,
        a.signup_date,

        -- Phase 3 #12 (cross-table flag)
        case
            when a.signup_date is null then null
            when cast(t.opened_at as date) < a.signup_date then true
            else false
        end as is_opened_before_account_signup

    from tickets as t
    left join accounts as a
        on t.account_id = a.account_id

)

select * from enriched
