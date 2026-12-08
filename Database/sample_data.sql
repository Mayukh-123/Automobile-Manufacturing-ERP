-- Automobile Manufacturing ERP: starter sample data
-- Database: manufacturing_erp
-- Run this script ONCE on a newly created schema.
-- Prices and records are fictional demonstration data in INR.
-- No login accounts are seeded; implement secure password hashing first.

USE manufacturing_erp;

START TRANSACTION;

-- 1. Roles
INSERT INTO roles (role_name) VALUES
('ADMIN'),
('MANAGER'),
('INVENTORY'),
('PROCUREMENT'),
('PRODUCTION'),
('QUALITY'),
('SALES')
ON DUPLICATE KEY UPDATE role_name = VALUES(role_name);

-- 2. One demo employee for opening stock movement audit records
INSERT INTO employees
(employee_code, first_name, last_name, email, phone, department, job_title, hire_date, employment_status)
VALUES
('EMP-DEMO-001', 'Demo', 'Administrator', 'demo.admin@example.test',
 '9000000001', 'Administration', 'ERP Administrator', '2026-01-01', 'ACTIVE')
ON DUPLICATE KEY UPDATE
first_name = VALUES(first_name),
last_name = VALUES(last_name),
department = VALUES(department),
job_title = VALUES(job_title),
employment_status = VALUES(employment_status);

-- 3. Two fictional vehicle models
INSERT INTO vehicle_models
(model_code, model_name, vehicle_type, base_price, model_status)
VALUES
('EV-001', 'E-Motion One', 'EV', 1450000.00, 'ACTIVE'),
('DS-001', 'Roadstar Diesel', 'DIESEL', 1125000.00, 'ACTIVE')
ON DUPLICATE KEY UPDATE
model_name = VALUES(model_name),
vehicle_type = VALUES(vehicle_type),
base_price = VALUES(base_price),
model_status = VALUES(model_status);

-- 4. Component categories
INSERT INTO component_categories (category_name) VALUES
('Hardware and Fasteners'),
('Wiring and Electrical'),
('Interior and Cabin'),
('Body and Exterior'),
('Wheels, Tyres and Braking'),
('Mechanical and Powertrain'),
('Fluids and Consumables')
ON DUPLICATE KEY UPDATE
category_name = VALUES(category_name);

-- 5. Components: 23 representative components across seven categories

INSERT INTO components
(category_id, component_code, component_name, unit_of_measure, standard_cost, reorder_level, component_status)
SELECT cc.category_id, x.component_code, x.component_name,
       x.unit_of_measure, x.standard_cost, x.reorder_level, 'ACTIVE'
FROM (
    SELECT 'Body and Exterior' AS category_name, 'CMP-CHS-001' AS component_code, 'Vehicle chassis frame' AS component_name, 'PCS' AS unit_of_measure, 85000.00 AS standard_cost, 5.000 AS reorder_level
    UNION ALL SELECT 'Body and Exterior', 'CMP-BDY-001', 'Body shell assembly', 'PCS', 110000.00, 5.000
    UNION ALL SELECT 'Body and Exterior', 'CMP-GLS-001', 'Front windshield', 'PCS', 8500.00, 5.000

    UNION ALL SELECT 'Wheels, Tyres and Braking', 'CMP-WHL-001', 'Alloy wheel rim', 'PCS', 6500.00, 20.000
    UNION ALL SELECT 'Wheels, Tyres and Braking', 'CMP-TYR-001', 'Radial tyre', 'PCS', 4800.00, 20.000
    UNION ALL SELECT 'Wheels, Tyres and Braking', 'CMP-BRK-001', 'Brake system assembly', 'SET', 18000.00, 5.000

    UNION ALL SELECT 'Wiring and Electrical', 'CMP-LGT-001', 'LED headlamp unit', 'PCS', 7200.00, 10.000
    UNION ALL SELECT 'Wiring and Electrical', 'CMP-WIR-001', 'Vehicle wiring harness', 'PCS', 12500.00, 5.000
    UNION ALL SELECT 'Wiring and Electrical', 'CMP-INF-001', 'Infotainment unit', 'PCS', 16000.00, 5.000

    UNION ALL SELECT 'Interior and Cabin', 'CMP-SEA-001', 'Seat assembly', 'PCS', 9500.00, 25.000
    UNION ALL SELECT 'Interior and Cabin', 'CMP-DASH-001', 'Dashboard Assembly', 'SET', 8500.00, 5.000

    UNION ALL SELECT 'Mechanical and Powertrain', 'CMP-EVM-001', 'Electric traction motor', 'PCS', 125000.00, 2.000
    UNION ALL SELECT 'Mechanical and Powertrain', 'CMP-BAT-001', 'Lithium-ion battery pack', 'PCS', 320000.00, 2.000
    UNION ALL SELECT 'Mechanical and Powertrain', 'CMP-INV-001', 'Motor inverter', 'PCS', 42000.00, 2.000
    UNION ALL SELECT 'Mechanical and Powertrain', 'CMP-OBC-001', 'On-board charger', 'PCS', 28000.00, 2.000
    UNION ALL SELECT 'Mechanical and Powertrain', 'CMP-DEN-001', 'Diesel engine assembly', 'PCS', 185000.00, 2.000
    UNION ALL SELECT 'Mechanical and Powertrain', 'CMP-FUT-001', 'Diesel fuel tank', 'PCS', 12000.00, 3.000
    UNION ALL SELECT 'Mechanical and Powertrain', 'CMP-EXH-001', 'Exhaust system assembly', 'PCS', 22000.00, 3.000
    UNION ALL SELECT 'Mechanical and Powertrain', 'CMP-TRN-001', 'Diesel transmission assembly', 'PCS', 65000.00, 2.000

    UNION ALL SELECT 'Hardware and Fasteners', 'CMP-FAS-001', 'Fastener Kit', 'KIT', 2500.00, 10.000
    UNION ALL SELECT 'Hardware and Fasteners', 'CMP-MNT-001', 'Mounting Bracket Set', 'SET', 1200.00, 10.000

    UNION ALL SELECT 'Fluids and Consumables', 'CMP-OIL-001', 'Engine Oil', 'L', 450.00, 20.000
    UNION ALL SELECT 'Fluids and Consumables', 'CMP-CLT-001', 'Coolant', 'L', 300.00, 20.000
) AS x
JOIN component_categories cc
    ON cc.category_name = x.category_name
ON DUPLICATE KEY UPDATE
category_id = VALUES(category_id),
component_name = VALUES(component_name),
unit_of_measure = VALUES(unit_of_measure),
standard_cost = VALUES(standard_cost),
reorder_level = VALUES(reorder_level),
component_status = VALUES(component_status);
-- 6. Fictional suppliers
INSERT INTO suppliers
(supplier_code, supplier_name, contact_person, phone, email, address, supplier_status)
VALUES
('SUP-001', 'Apex Auto Components', 'Rohan Mehta', '9000000101', 'contact@apex.example.test', 'Pune, Maharashtra, India', 'ACTIVE'),
('SUP-002', 'VoltEdge Energy Systems', 'Neha Rao', '9000000102', 'sales@voltedge.example.test', 'Bengaluru, Karnataka, India', 'ACTIVE'),
('SUP-003', 'Prime Diesel Engineering', 'Arjun Shah', '9000000103', 'orders@primediesel.example.test', 'Chennai, Tamil Nadu, India', 'ACTIVE'),
('SUP-004', 'Universal Vehicle Interiors', 'Sara Khan', '9000000104', 'hello@universalinteriors.example.test', 'Nashik, Maharashtra, India', 'ACTIVE')
ON DUPLICATE KEY UPDATE
supplier_name = VALUES(supplier_name),
contact_person = VALUES(contact_person),
phone = VALUES(phone),
email = VALUES(email),
address = VALUES(address),
supplier_status = VALUES(supplier_status);

-- 7. Main component warehouse
INSERT INTO warehouses
(warehouse_code, warehouse_name, location, warehouse_status)
VALUES
('WH-MAIN', 'Main Components Warehouse', 'Plant 1, Pune, Maharashtra, India', 'ACTIVE')
ON DUPLICATE KEY UPDATE
warehouse_name = VALUES(warehouse_name),
location = VALUES(location),
warehouse_status = VALUES(warehouse_status);

-- 8. Active BOM versions for each vehicle model
INSERT INTO bom (model_id, bom_version, effective_from, effective_to, bom_status)
SELECT model_id, 'V1.0', '2026-01-01', NULL, 'ACTIVE'
FROM vehicle_models
WHERE model_code IN ('EV-001', 'DS-001')
ON DUPLICATE KEY UPDATE
effective_from = VALUES(effective_from),
effective_to = VALUES(effective_to),
bom_status = VALUES(bom_status);

-- 9. BOM items: shared parts used in both models and separate powertrain parts
INSERT INTO bom_items (bom_id, component_id, quantity_per_vehicle, wastage_percentage)
SELECT b.bom_id, c.component_id, x.quantity_per_vehicle, x.wastage_percentage
FROM (
    SELECT 'EV-001' AS model_code, 'CMP-CHS-001' AS component_code, 1.000 AS quantity_per_vehicle, 1.00 AS wastage_percentage
    UNION ALL SELECT 'EV-001', 'CMP-BDY-001', 1.000, 1.00
    UNION ALL SELECT 'EV-001', 'CMP-WHL-001', 4.000, 0.00
    UNION ALL SELECT 'EV-001', 'CMP-TYR-001', 4.000, 0.00
    UNION ALL SELECT 'EV-001', 'CMP-BRK-001', 1.000, 0.50
    UNION ALL SELECT 'EV-001', 'CMP-LGT-001', 2.000, 0.00
    UNION ALL SELECT 'EV-001', 'CMP-WIR-001', 1.000, 1.00
    UNION ALL SELECT 'EV-001', 'CMP-INF-001', 1.000, 0.00
    UNION ALL SELECT 'EV-001', 'CMP-SEA-001', 5.000, 0.00
    UNION ALL SELECT 'EV-001', 'CMP-GLS-001', 1.000, 0.00
    UNION ALL SELECT 'EV-001', 'CMP-EVM-001', 1.000, 0.00
    UNION ALL SELECT 'EV-001', 'CMP-BAT-001', 1.000, 0.00
    UNION ALL SELECT 'EV-001', 'CMP-INV-001', 1.000, 0.00
    UNION ALL SELECT 'EV-001', 'CMP-OBC-001', 1.000, 0.00
    UNION ALL SELECT 'DS-001', 'CMP-CHS-001', 1.000, 1.00
    UNION ALL SELECT 'DS-001', 'CMP-BDY-001', 1.000, 1.00
    UNION ALL SELECT 'DS-001', 'CMP-WHL-001', 4.000, 0.00
    UNION ALL SELECT 'DS-001', 'CMP-TYR-001', 4.000, 0.00
    UNION ALL SELECT 'DS-001', 'CMP-BRK-001', 1.000, 0.50
    UNION ALL SELECT 'DS-001', 'CMP-LGT-001', 2.000, 0.00
    UNION ALL SELECT 'DS-001', 'CMP-WIR-001', 1.000, 1.00
    UNION ALL SELECT 'DS-001', 'CMP-INF-001', 1.000, 0.00
    UNION ALL SELECT 'DS-001', 'CMP-SEA-001', 5.000, 0.00
    UNION ALL SELECT 'DS-001', 'CMP-GLS-001', 1.000, 0.00
    UNION ALL SELECT 'DS-001', 'CMP-DEN-001', 1.000, 0.00
    UNION ALL SELECT 'DS-001', 'CMP-FUT-001', 1.000, 0.00
    UNION ALL SELECT 'DS-001', 'CMP-EXH-001', 1.000, 0.00
    UNION ALL SELECT 'DS-001', 'CMP-TRN-001', 1.000, 0.00
) AS x
JOIN vehicle_models vm ON vm.model_code = x.model_code
JOIN bom b ON b.model_id = vm.model_id AND b.bom_version = 'V1.0'
JOIN components c ON c.component_code = x.component_code
ON DUPLICATE KEY UPDATE
quantity_per_vehicle = VALUES(quantity_per_vehicle),
wastage_percentage = VALUES(wastage_percentage);

-- 10. Opening component stock
-- Demonstration quantity is 20 units of each component in the main warehouse.
INSERT INTO component_stock (component_id, warehouse_id, on_hand_quantity, reserved_quantity)
SELECT component_id,
       (SELECT warehouse_id FROM warehouses WHERE warehouse_code = 'WH-MAIN'),
       20.000,
       0.000
FROM components
WHERE component_code LIKE 'CMP-%'
ON DUPLICATE KEY UPDATE
on_hand_quantity = VALUES(on_hand_quantity),
reserved_quantity = 0.000;

-- 11. Matching opening stock movement audit records.
-- Fixed timestamp + NOT EXISTS prevents duplicate opening movements on reruns.
INSERT INTO stock_movements
(component_id, warehouse_id, production_order_id, goods_receipt_item_id,
 movement_type, movement_quantity, movement_date, performed_by)
SELECT cs.component_id,
       cs.warehouse_id,
       NULL,
       NULL,
       'ADJUSTMENT',
       cs.on_hand_quantity,
       '2026-12-08 00:00:00',
       e.employee_id
FROM component_stock cs
JOIN components c ON c.component_id = cs.component_id
JOIN warehouses w ON w.warehouse_id = cs.warehouse_id
JOIN employees e ON e.employee_code = 'EMP-DEMO-001'
WHERE c.component_code LIKE 'CMP-%'
  AND w.warehouse_code = 'WH-MAIN'
  AND cs.on_hand_quantity > 0
  AND NOT EXISTS (
      SELECT 1
      FROM stock_movements sm
      WHERE sm.component_id = cs.component_id
        AND sm.warehouse_id = cs.warehouse_id
        AND sm.movement_type = 'ADJUSTMENT'
        AND sm.movement_date = '2026-12-08 00:00:00'
  );

COMMIT;

-- Quick verification
SELECT model_code, model_name, vehicle_type, base_price
FROM vehicle_models
WHERE model_code IN ('EV-001', 'DS-001')
ORDER BY model_code;

SELECT COUNT(*) AS component_count FROM components;
SELECT COUNT(*) AS active_bom_count FROM bom WHERE bom_status = 'ACTIVE';
SELECT COUNT(*) AS bom_item_count FROM bom_items;
SELECT COUNT(*) AS supplier_count FROM suppliers;
SELECT COUNT(*) AS warehouse_count FROM warehouses;
SELECT COUNT(*) AS component_stock_rows FROM component_stock;
SELECT COUNT(*) AS opening_stock_movements
FROM stock_movements
WHERE movement_type = 'ADJUSTMENT'
  AND movement_date = '2026-12-08 00:00:00';

