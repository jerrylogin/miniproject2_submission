with source as (

    select * from {{ source('raw', 'accounts') }}

),

renamed as (

    select
        -- ids
        cast(account_id as integer) as account_id,

        -- attributes
        trim(company_name) as company_name,
        coalesce(nullif(lower(trim(industry)), ''), 'unknown') as industry,  -- null/blank → unknown
        lower(trim(region)) as region,                                       -- na|latam|apac|emea

        -- dates
        cast(signup_date as date) as signup_date,
        cast(updated_at as timestamp) as updated_at

    from source

)

select * from renamed
