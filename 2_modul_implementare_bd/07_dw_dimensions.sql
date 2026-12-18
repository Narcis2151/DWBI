CREATE DIMENSION treasure_dw.location_dim
    LEVEL location_level IS (treasure_dw.dim_location.location_key)
    LEVEL city_level     IS (treasure_dw.dim_location.city_oltp_id)
    LEVEL country_level  IS (treasure_dw.dim_location.country_name)
    HIERARCHY geo_rollup (
        location_level CHILD OF
        city_level CHILD OF
        country_level
    )
    ATTRIBUTE location_level DETERMINES (
        treasure_dw.dim_location.location_name,
        treasure_dw.dim_location.address,
        treasure_dw.dim_location.latitude,
        treasure_dw.dim_location.longitude
    )
    ATTRIBUTE city_level DETERMINES (
        treasure_dw.dim_location.city_name
    )
    ATTRIBUTE country_level DETERMINES (
        treasure_dw.dim_location.country_iso_code
    );

SELECT owner, dimension_name, invalid, compile_state
  FROM all_dimensions
 WHERE owner = 'TREASURE_DW';


BEGIN
    DBMS_DIMENSION.VALIDATE_DIMENSION('TREASURE_DW.LOCATION_DIM', FALSE, TRUE, 'LOCATION_DIM_CHECK');
END;
/

SELECT * FROM dimension_exceptions WHERE statement_id = 'LOCATION_DIM_CHECK';
