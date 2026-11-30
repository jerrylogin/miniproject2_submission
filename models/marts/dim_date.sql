-- Grain: one row per calendar day.
-- Spine via dbt_utils (portable); range covers all staging timestamps (2022-06-15 .. 2025-07-01).
-- date_spine end_date is exclusive → use day after last needed date.

with spine as (

    {{ dbt_utils.date_spine(
        datepart="day",
        start_date="cast('2022-06-15' as date)",
        end_date="cast('2025-07-02' as date)"
    ) }}

),

dated as (

    select
        cast(date_day as date) as date_day,

        extract(year from date_day) as year_number,
        extract(month from date_day) as month_number,
        extract(day from date_day) as day_of_month,
        extract(quarter from date_day) as quarter_number,

        -- DuckDB: 0 = Sunday .. 6 = Saturday (ISO-ish varies by engine — document for Phase 11)
        extract(dow from date_day) as day_of_week,
        case
            when extract(dow from date_day) in (0, 6) then true
            else false
        end as is_weekend

    from spine

)

select * from dated
