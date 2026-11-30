with source as (

    select * from {{ source('raw', 'subscriptions') }}

),

renamed as (

    select
        -- ids
        cast(subscription_id as integer) as subscription_id,
        cast(account_id as integer) as account_id,

        -- attributes
        lower(trim(plan)) as subscription_plan,       -- starter|team|business|enterprise
        cast(seats as integer) as seats,

        -- Finance: 99999 is a placeholder, not revenue. Null it here so int/mart sums never include it.
        -- Snapshot still reads source and keeps raw 99999 by design.
        cast(mrr as decimal(12, 2)) = {{ var('mrr_placeholder') }} as is_mrr_placeholder,
        case
            when cast(mrr as decimal(12, 2)) = {{ var('mrr_placeholder') }} then null
            else cast(mrr as decimal(12, 2))
        end as mrr,

        lower(trim(status)) as subscription_status,   -- active|churned (≠ ticket_status)

        -- timestamps
        cast(started_at as timestamp) as started_at,
        cast(updated_at as timestamp) as updated_at

    from source

)

select * from renamed
