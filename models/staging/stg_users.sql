with source as (

    select * from {{ source('raw', 'users') }}

),

renamed as (

    select
        -- ids
        cast(user_id as integer) as user_id,
        cast(account_id as integer) as account_id,

        -- attributes
        lower(trim(email)) as email,
        lower(trim(role)) as user_role,   -- admin|member|viewer

        -- dates (_date = date; _at = timestamp)
        cast(created_at as date) as created_date,
        cast(last_login as date) as last_login_date,   -- null OK (never logged in)
        cast(updated_at as timestamp) as updated_at

    from source

),

flagged as (

    select
        *,
        -- Phase 3 #6, #7 — compare casted columns only (not raw)
        case
            when last_login_date is not null
                 and last_login_date < created_date then true
            else false
        end as is_last_login_before_created,
        case
            when updated_at < cast(created_date as timestamp) then true
            else false
        end as is_updated_before_created
    from renamed

)

select * from flagged
