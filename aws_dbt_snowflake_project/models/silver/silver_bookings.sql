{{
    config(
        materialized='incremental',
        unique_key='BOOKING_ID',
        incremental_strategy='merge',
        on_schema_change='sync_all_columns'
    )
}}

WITH bookings_data AS (
SELECT 
    BOOKING_ID,
    LISTING_ID,
    BOOKING_DATE,
    {{ multiply('NIGHTS_BOOKED', 'BOOKING_AMOUNT',2) }} AS TOTAL_AMOUNT,
    SERVICE_FEE, 
    CLEANING_FEE, 
    BOOKING_STATUS,
    CREATED_AT
FROM 
    {{ ref('bronze_bookings') }}

)
select * from bookings_data

{% if is_incremental() %}

WHERE bookings_data.CREATED_AT >
(
    SELECT COALESCE(MAX(CREATED_AT), '1900-01-01')
    FROM {{ this }}
)

{% endif %}