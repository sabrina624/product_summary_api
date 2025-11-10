DECLARE
  v_updated NUMBER := 0;
BEGIN
  MERGE INTO phoenix_product t
  USING (
    SELECT
      j.product_id,
      j.product_name,
      j.category_name
    FROM JSON_TABLE(
           :body,
           '$[*]'
           COLUMNS (
             product_id    VARCHAR2(50) PATH '$.product_id',
             product_name  VARCHAR2(255) PATH '$.product_name',
             category_name VARCHAR2(255) PATH '$.category_name'
           )
         ) j
  ) src
  ON (t.product_id = src.product_id)
  WHEN MATCHED THEN
    UPDATE SET
      t.product_name  = COALESCE(src.product_name, t.product_name),
      t.category_name = COALESCE(src.category_name, t.category_name);

  v_updated := SQL%ROWCOUNT;
  COMMIT;

  HTP.P('{"updated":' || v_updated || '}');

EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    HTP.P('{"error":"' || REPLACE(SQLERRM, '"', '''') || '"}');
    RAISE;
END;