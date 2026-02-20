{{
    config(
        materialized='incremental',
        unique_key='HOST_ID',
        incremental_strategy='merge',
        on_schema_change='sync_all_columns'
    )
}}

WITH hosts_data AS (

    SELECT 
        HOST_ID,

        REPLACE(HOST_NAME, ' ', '_') AS HOST_NAME,

        HOST_SINCE,

        IS_SUPERHOST,

        RESPONSE_RATE,

        CASE 
            WHEN RESPONSE_RATE > 95 THEN 'VERY GOOD'
            WHEN RESPONSE_RATE > 80 THEN 'GOOD'
            WHEN RESPONSE_RATE > 60 THEN 'FAIR'
            ELSE 'POOR'
        END AS RESPONSE_RATE_QUALITY,

        CREATED_AT,

        CURRENT_TIMESTAMP() AS DW_UPDATED_AT

    FROM {{ ref('bronze_hosts') }}

)

SELECT * FROM hosts_data

{% if is_incremental() %}

WHERE hosts_data.CREATED_AT >
(
    SELECT COALESCE(MAX(CREATED_AT), '1900-01-01')
    FROM {{ this }}
)

{% endif %}
