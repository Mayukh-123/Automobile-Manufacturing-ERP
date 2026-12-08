USE manufacturing_erp;

START TRANSACTION;

UPDATE components c
JOIN component_categories old_cat
    ON c.category_id = old_cat.category_id
JOIN component_categories target_cat
    ON target_cat.category_name = 'EV Powertrain'
SET c.category_id = target_cat.category_id
WHERE old_cat.category_name = 'Diesel Powertrain';

DELETE FROM component_categories
WHERE category_name = 'Diesel Powertrain';

UPDATE component_categories
SET category_name = 'Body and Exterior'
WHERE category_name = 'Body and Chassis';

UPDATE component_categories
SET category_name = 'Wheels, Tyres and Braking'
WHERE category_name = 'Wheels and Brakes';

UPDATE component_categories
SET category_name = 'Wiring and Electrical'
WHERE category_name = 'Electrical and Electronics';

UPDATE component_categories
SET category_name = 'Interior and Cabin'
WHERE category_name = 'Interior';

UPDATE component_categories
SET category_name = 'Mechanical and Powertrain'
WHERE category_name = 'EV Powertrain';

INSERT INTO component_categories (category_name)
SELECT 'Hardware and Fasteners'
WHERE NOT EXISTS (
    SELECT 1 FROM component_categories
    WHERE category_name = 'Hardware and Fasteners'
);

INSERT INTO component_categories (category_name)
SELECT 'Fluids and Consumables'
WHERE NOT EXISTS (
    SELECT 1 FROM component_categories
    WHERE category_name = 'Fluids and Consumables'
);

COMMIT;

SELECT category_id, category_name
FROM component_categories
ORDER BY category_name;

SELECT c.component_code, c.component_name, cc.category_name
FROM components c
JOIN component_categories cc
ON c.category_id = cc.category_id
ORDER BY cc.category_name, c.component_name;

SELECT model_code, model_name, vehicle_type
FROM vehicle_models
ORDER BY model_code;
