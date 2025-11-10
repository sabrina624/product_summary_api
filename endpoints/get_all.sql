SELECT
    pp.PRODUCT_ID,
    pp.PRODUCT_NAME,
    pp.CATEGORY_NAME,
    pu.UOM_SHORT_NAME
FROM
    PHOENIX_PRODUCT pp
LEFT JOIN
    PHOENIX_UOM pu ON pp.UOM_ID = pu.UOM_ID
WHERE
    (:product_id IS NULL OR pp.PRODUCT_ID = :product_id)
    AND (:product_name IS NULL OR pp.PRODUCT_NAME LIKE '%' || :product_name || '%') -- Optional: Add for partial name search
    AND (:category_name IS NULL OR pp.CATEGORY_NAME LIKE '%' || :category_name || '%') -- Optional: Add for partial category search
    AND (:uom_short_name IS NULL OR pu.UOM_SHORT_NAME LIKE '%' || :uom_short_name || '%') -- Optional: Add for partial UOM search