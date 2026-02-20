{{ config(materialized='incremental',
          unique_key='LISTING_ID',
          incremental_strategy='merge',
          on_schema_change='sync_all_columns'
          ) 
}}
WITH listings_data AS (
SELECT 
    LISTING_ID,
    HOST_ID,
    PROPERTY_TYPE,
    ROOM_TYPE,
    CITY,
    COUNTRY,
    ACCOMMODATES,
    BEDROOMS,
    BATHROOMS,
    PRICE_PER_NIGHT,
    {{ tag('PRICE_PER_NIGHT') }} AS PRICE_PER_NIGHT_TAG,
    CREATED_AT
FROM 
    {{ ref('bronze_listings') }}

)
select * from listings_data

{% if is_incremental() %}

WHERE listings_data.CREATED_AT >
(
    SELECT COALESCE(MAX(CREATED_AT), '1900-01-01')
    FROM {{ this }}
)

{% endif %}

    