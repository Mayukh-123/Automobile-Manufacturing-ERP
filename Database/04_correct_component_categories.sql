USE manufacturing_erp;

UPDATE components
SET category_id = (
    SELECT category_id
    FROM component_categories
    WHERE category_name = 'Body and Exterior'
)
WHERE component_code = 'CMP-GLS-001';

SELECT
    c.component_code,
    c.component_name,
    cc.category_name
FROM components c
JOIN component_categories cc
    ON c.category_id = cc.category_id
ORDER BY cc.category_name, c.component_name;

SELECT COUNT(*) AS total_components
FROM components;
