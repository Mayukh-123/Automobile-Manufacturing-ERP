USE manufacturing_erp;

START TRANSACTION;

-- Assign existing components to their categories.

UPDATE components
SET category_id = (SELECT category_id FROM component_categories WHERE category_name = 'Wiring and Electrical')
WHERE component_name IN ('Wiring Harness', 'Headlamp');

UPDATE components
SET category_id = (SELECT category_id FROM component_categories WHERE category_name = 'Interior and Cabin')
WHERE component_name = 'Seat Assembly';

UPDATE components
SET category_id = (SELECT category_id FROM component_categories WHERE category_name = 'Body and Exterior')
WHERE component_name IN ('Chassis', 'Body Shell');

UPDATE components
SET category_id = (SELECT category_id FROM component_categories WHERE category_name = 'Wheels, Tyres and Braking')
WHERE component_name IN ('Tyre', 'Brake Set');

UPDATE components
SET category_id = (SELECT category_id FROM component_categories WHERE category_name = 'Mechanical and Powertrain')
WHERE component_name IN ('Electric Motor', 'Diesel Engine');

-- Add Fastener Kit.

INSERT INTO components
(component_code, component_name, category_id, unit_of_measure, standard_cost, reorder_level, component_status)
SELECT 'CMP-FAS-001', 'Fastener Kit',
       category_id, 'KIT', 2500.00, 10, 'ACTIVE'
FROM component_categories
WHERE category_name = 'Hardware and Fasteners'
AND NOT EXISTS (
    SELECT 1 FROM components WHERE component_code = 'CMP-FAS-001'
);

-- Add Mounting Bracket Set.

INSERT INTO components
(component_code, component_name, category_id, unit_of_measure, standard_cost, reorder_level, component_status)
SELECT 'CMP-MNT-001', 'Mounting Bracket Set',
       category_id, 'SET', 1200.00, 10, 'ACTIVE'
FROM component_categories
WHERE category_name = 'Hardware and Fasteners'
AND NOT EXISTS (
    SELECT 1 FROM components WHERE component_code = 'CMP-MNT-001'
);

-- Add Dashboard Assembly.

INSERT INTO components
(component_code, component_name, category_id, unit_of_measure, standard_cost, reorder_level, component_status)
SELECT 'CMP-DASH-001', 'Dashboard Assembly',
       category_id, 'SET', 8500.00, 5, 'ACTIVE'
FROM component_categories
WHERE category_name = 'Interior and Cabin'
AND NOT EXISTS (
    SELECT 1 FROM components WHERE component_code = 'CMP-DASH-001'
);

-- Add Engine Oil.

INSERT INTO components
(component_code, component_name, category_id, unit_of_measure, standard_cost, reorder_level, component_status)
SELECT 'CMP-OIL-001', 'Engine Oil',
       category_id, 'L', 450.00, 20, 'ACTIVE'
FROM component_categories
WHERE category_name = 'Fluids and Consumables'
AND NOT EXISTS (
    SELECT 1 FROM components WHERE component_code = 'CMP-OIL-001'
);

-- Add Coolant.

INSERT INTO components
(component_code, component_name, category_id, unit_of_measure, standard_cost, reorder_level, component_status)
SELECT 'CMP-CLT-001', 'Coolant',
       category_id, 'L', 300.00, 20, 'ACTIVE'
FROM component_categories
WHERE category_name = 'Fluids and Consumables'
AND NOT EXISTS (
    SELECT 1 FROM components WHERE component_code = 'CMP-CLT-001'
);

COMMIT;

-- Verify all 14 selected components.

SELECT
    c.component_code,
    c.component_name,
    cc.category_name,
    c.unit_of_measure,
    c.standard_cost
FROM components c
JOIN component_categories cc
ON c.category_id = cc.category_id
WHERE c.component_name IN (
    'Fastener Kit', 'Mounting Bracket Set',
    'Wiring Harness', 'Headlamp',
    'Seat Assembly', 'Dashboard Assembly',
    'Chassis', 'Body Shell',
    'Tyre', 'Brake Set',
    'Electric Motor', 'Diesel Engine',
    'Engine Oil', 'Coolant'
)
ORDER BY cc.category_name, c.component_name;
