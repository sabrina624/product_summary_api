DECLARE
  l_rows_deleted NUMBER;
BEGIN
 
  DELETE FROM PHOENIX_PRODUCT -- Table changed to PHOENIX_PRODUCT
  WHERE PRODUCT_ID IN (      -- Column changed to PRODUCT_ID
    SELECT
      j.product_id           -- JSON PATH for product_id
    FROM
      JSON_TABLE(
        :body,
        '$[*]'
        COLUMNS (
          product_id varchar2(50) PATH '$.product_id' -- Data type and PATH adjusted
        )
      ) j
  );

  -- Get the number of rows that were deleted
  l_rows_deleted := SQL%ROWCOUNT;

  -- Set a success status and return a confirmation message
  :status := 200;
  HTP.P('{"message":"' || l_rows_deleted || ' records deleted successfully."}');
  
  -- Commit the transaction
  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    -- If an error occurs, roll back the transaction
    ROLLBACK;
    :status := 500; -- Internal Server Error
    HTP.P('{"error":"' || REPLACE(SQLERRM, '"', '\"') || '"}');
    RAISE;
END;