DECLARE
  v_count NUMBER := 0;
BEGIN
  -- MERGE statement to ONLY insert new records for phoenix_product
  MERGE INTO phoenix_product target
  USING (
    SELECT
      j.product_id,
      j.product_name,
      j.category_name,
      j.uom_id           -- UOM_ID now included in SELECT
    FROM
      JSON_TABLE(
        :body,
        '$[*]'
        COLUMNS (
          product_id     VARCHAR2(50)  PATH '$.product_id',
          product_name   VARCHAR2(255) PATH '$.product_name',
          category_name  VARCHAR2(255) PATH '$.category_name',
          uom_id         VARCHAR2(50)  PATH '$.uom_id' -- UOM_ID now included in JSON_TABLE
        )
      ) j
  ) source
  ON (target.product_id = source.product_id)

  -- ONLY Insert new records when no match is found
  WHEN NOT MATCHED THEN
    INSERT (
      product_id,
      product_name,
      category_name,
      uom_id             -- UOM_ID now included in INSERT statement
      -- Other columns will be populated by their own table defaults or remain NULL if no default and nullable
    ) VALUES (
      source.product_id,
      source.product_name,
      source.category_name,
      source.uom_id      -- UOM_ID value from source
    );

  v_count := SQL%ROWCOUNT;
  COMMIT;

  htp.p('{"message":"' || v_count || ' records inserted successfully."}');

EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    htp.p('{"error":"' || REPLACE(SQLERRM, '"', '\"') || '"}');
    RAISE;
END;