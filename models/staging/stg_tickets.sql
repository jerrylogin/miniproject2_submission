with source as (

    select * from {{ source('raw', 'tickets') }}

),

renamed as (

    select
        -- ids
        cast(ticket_id as integer) as ticket_id,
        cast(account_id as integer) as account_id,

        -- attributes (lower + prefixed: one casing rule; avoid join-name collisions)
        lower(trim(priority)) as ticket_priority,   -- → low|medium|high|urgent
        lower(trim(category)) as ticket_category,   -- → billing|outage|how-to|bug|feature
        lower(trim(status)) as ticket_status,       -- → open|closed|resolved (≠ subscription status)

        -- timestamps
        cast(opened_at as timestamp) as opened_at,
        cast(closed_at as timestamp) as closed_at,   -- stays null for open tickets
        cast(updated_at as timestamp) as updated_at

    from source

)

select * from renamed
