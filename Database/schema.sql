CREATE DATABASE IF NOT EXISTS manufacturing_erp;
USE manufacturing_erp;
-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: localhost    Database: manufacturing_erp
-- ------------------------------------------------------
-- Server version	8.0.46

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `bom`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `bom` (
  `bom_id` int NOT NULL AUTO_INCREMENT,
  `model_id` int NOT NULL,
  `bom_version` varchar(20) NOT NULL,
  `effective_from` date NOT NULL,
  `effective_to` date DEFAULT NULL,
  `bom_status` varchar(20) NOT NULL DEFAULT 'DRAFT',
  PRIMARY KEY (`bom_id`),
  UNIQUE KEY `uq_model_bom_version` (`model_id`,`bom_version`),
  CONSTRAINT `fk_bom_model` FOREIGN KEY (`model_id`) REFERENCES `vehicle_models` (`model_id`),
  CONSTRAINT `chk_bom_dates` CHECK (((`effective_to` is null) or (`effective_to` >= `effective_from`))),
  CONSTRAINT `chk_bom_status` CHECK ((`bom_status` in (_cp850'DRAFT',_cp850'ACTIVE',_cp850'RETIRED')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `bom_items`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `bom_items` (
  `bom_item_id` int NOT NULL AUTO_INCREMENT,
  `bom_id` int NOT NULL,
  `component_id` int NOT NULL,
  `quantity_per_vehicle` decimal(12,3) NOT NULL,
  `wastage_percentage` decimal(5,2) NOT NULL DEFAULT '0.00',
  PRIMARY KEY (`bom_item_id`),
  UNIQUE KEY `uq_bom_component` (`bom_id`,`component_id`),
  KEY `fk_bom_items_component` (`component_id`),
  CONSTRAINT `fk_bom_items_bom` FOREIGN KEY (`bom_id`) REFERENCES `bom` (`bom_id`),
  CONSTRAINT `fk_bom_items_component` FOREIGN KEY (`component_id`) REFERENCES `components` (`component_id`),
  CONSTRAINT `chk_bom_quantity` CHECK ((`quantity_per_vehicle` > 0)),
  CONSTRAINT `chk_bom_wastage` CHECK (((`wastage_percentage` >= 0) and (`wastage_percentage` <= 100)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `component_categories`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `component_categories` (
  `category_id` int NOT NULL AUTO_INCREMENT,
  `category_name` varchar(80) NOT NULL,
  PRIMARY KEY (`category_id`),
  UNIQUE KEY `category_name` (`category_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `component_stock`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `component_stock` (
  `stock_id` int NOT NULL AUTO_INCREMENT,
  `component_id` int NOT NULL,
  `warehouse_id` int NOT NULL,
  `on_hand_quantity` decimal(12,3) NOT NULL DEFAULT '0.000',
  `reserved_quantity` decimal(12,3) NOT NULL DEFAULT '0.000',
  `last_updated` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`stock_id`),
  UNIQUE KEY `component_id` (`component_id`,`warehouse_id`),
  KEY `warehouse_id` (`warehouse_id`),
  CONSTRAINT `component_stock_ibfk_1` FOREIGN KEY (`component_id`) REFERENCES `components` (`component_id`),
  CONSTRAINT `component_stock_ibfk_2` FOREIGN KEY (`warehouse_id`) REFERENCES `warehouses` (`warehouse_id`),
  CONSTRAINT `component_stock_chk_1` CHECK ((`on_hand_quantity` >= 0)),
  CONSTRAINT `component_stock_chk_2` CHECK ((`reserved_quantity` >= 0)),
  CONSTRAINT `component_stock_chk_3` CHECK ((`reserved_quantity` <= `on_hand_quantity`))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `components`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `components` (
  `component_id` int NOT NULL AUTO_INCREMENT,
  `category_id` int NOT NULL,
  `component_code` varchar(30) NOT NULL,
  `component_name` varchar(100) NOT NULL,
  `unit_of_measure` varchar(20) NOT NULL,
  `standard_cost` decimal(12,2) NOT NULL DEFAULT '0.00',
  `reorder_level` decimal(12,3) NOT NULL DEFAULT '0.000',
  `component_status` varchar(20) NOT NULL DEFAULT 'ACTIVE',
  PRIMARY KEY (`component_id`),
  UNIQUE KEY `component_code` (`component_code`),
  KEY `fk_components_category` (`category_id`),
  CONSTRAINT `fk_components_category` FOREIGN KEY (`category_id`) REFERENCES `component_categories` (`category_id`),
  CONSTRAINT `chk_component_cost` CHECK ((`standard_cost` >= 0)),
  CONSTRAINT `chk_component_status` CHECK ((`component_status` in (_cp850'ACTIVE',_cp850'INACTIVE',_cp850'DISCONTINUED'))),
  CONSTRAINT `chk_reorder_level` CHECK ((`reorder_level` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `customer_order_items`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `customer_order_items` (
  `order_item_id` int NOT NULL AUTO_INCREMENT,
  `order_id` int NOT NULL,
  `model_id` int NOT NULL,
  `quantity` int NOT NULL,
  `unit_price` decimal(12,2) NOT NULL,
  PRIMARY KEY (`order_item_id`),
  UNIQUE KEY `order_id` (`order_id`,`model_id`),
  KEY `model_id` (`model_id`),
  CONSTRAINT `customer_order_items_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `customer_orders` (`order_id`),
  CONSTRAINT `customer_order_items_ibfk_2` FOREIGN KEY (`model_id`) REFERENCES `vehicle_models` (`model_id`),
  CONSTRAINT `customer_order_items_chk_1` CHECK ((`quantity` > 0)),
  CONSTRAINT `customer_order_items_chk_2` CHECK ((`unit_price` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `customer_orders`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `customer_orders` (
  `order_id` int NOT NULL AUTO_INCREMENT,
  `order_number` varchar(30) NOT NULL,
  `customer_id` int NOT NULL,
  `order_date` date NOT NULL,
  `required_delivery_date` date DEFAULT NULL,
  `order_status` varchar(20) NOT NULL DEFAULT 'PENDING',
  `created_by` int NOT NULL,
  PRIMARY KEY (`order_id`),
  UNIQUE KEY `order_number` (`order_number`),
  KEY `customer_id` (`customer_id`),
  KEY `created_by` (`created_by`),
  CONSTRAINT `customer_orders_ibfk_1` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`customer_id`),
  CONSTRAINT `customer_orders_ibfk_2` FOREIGN KEY (`created_by`) REFERENCES `employees` (`employee_id`),
  CONSTRAINT `customer_orders_chk_1` CHECK ((`order_status` in (_cp850'PENDING',_cp850'CONFIRMED',_cp850'IN_PRODUCTION',_cp850'READY',_cp850'PARTIALLY_DELIVERED',_cp850'COMPLETED',_cp850'CANCELLED'))),
  CONSTRAINT `customer_orders_chk_2` CHECK (((`required_delivery_date` is null) or (`required_delivery_date` >= `order_date`)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `customers`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `customers` (
  `customer_id` int NOT NULL AUTO_INCREMENT,
  `customer_code` varchar(20) NOT NULL,
  `customer_name` varchar(120) NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `customer_status` varchar(20) NOT NULL DEFAULT 'ACTIVE',
  PRIMARY KEY (`customer_id`),
  UNIQUE KEY `customer_code` (`customer_code`),
  CONSTRAINT `customers_chk_1` CHECK ((`customer_status` in (_cp850'ACTIVE',_cp850'INACTIVE')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `deliveries`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `deliveries` (
  `delivery_id` int NOT NULL AUTO_INCREMENT,
  `delivery_number` varchar(30) NOT NULL,
  `allocation_id` int NOT NULL,
  `delivery_date` date DEFAULT NULL,
  `delivered_by` int DEFAULT NULL,
  `delivery_status` varchar(20) NOT NULL DEFAULT 'PENDING',
  PRIMARY KEY (`delivery_id`),
  UNIQUE KEY `delivery_number` (`delivery_number`),
  UNIQUE KEY `allocation_id` (`allocation_id`),
  KEY `delivered_by` (`delivered_by`),
  CONSTRAINT `deliveries_ibfk_1` FOREIGN KEY (`allocation_id`) REFERENCES `vehicle_allocations` (`allocation_id`),
  CONSTRAINT `deliveries_ibfk_2` FOREIGN KEY (`delivered_by`) REFERENCES `employees` (`employee_id`),
  CONSTRAINT `chk_delivery_assignment` CHECK (((`delivery_status` not in (_cp850'DISPATCHED',_cp850'DELIVERED')) or (`delivered_by` is not null))),
  CONSTRAINT `chk_delivery_completion` CHECK (((`delivery_status` <> _cp850'DELIVERED') or (`delivery_date` is not null))),
  CONSTRAINT `deliveries_chk_1` CHECK ((`delivery_status` in (_utf8mb4'PENDING',_utf8mb4'DISPATCHED',_utf8mb4'DELIVERED',_utf8mb4'CANCELLED')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `employees`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `employees` (
  `employee_id` int NOT NULL AUTO_INCREMENT,
  `employee_code` varchar(20) NOT NULL,
  `first_name` varchar(50) NOT NULL,
  `last_name` varchar(50) NOT NULL,
  `email` varchar(100) DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `department` varchar(60) DEFAULT NULL,
  `job_title` varchar(60) DEFAULT NULL,
  `hire_date` date DEFAULT NULL,
  `employment_status` varchar(20) NOT NULL DEFAULT 'ACTIVE',
  PRIMARY KEY (`employee_id`),
  UNIQUE KEY `employee_code` (`employee_code`),
  UNIQUE KEY `email` (`email`),
  CONSTRAINT `chk_employee_status` CHECK ((`employment_status` in (_cp850'ACTIVE',_cp850'INACTIVE',_cp850'ON_LEAVE')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `goods_receipt_items`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `goods_receipt_items` (
  `receipt_item_id` int NOT NULL AUTO_INCREMENT,
  `goods_receipt_id` int NOT NULL,
  `po_item_id` int NOT NULL,
  `received_quantity` decimal(12,3) NOT NULL,
  `accepted_quantity` decimal(12,3) NOT NULL DEFAULT '0.000',
  `rejected_quantity` decimal(12,3) NOT NULL DEFAULT '0.000',
  PRIMARY KEY (`receipt_item_id`),
  UNIQUE KEY `uq_receipt_po_item` (`goods_receipt_id`,`po_item_id`),
  KEY `idx_receipt_po_item` (`po_item_id`),
  CONSTRAINT `fk_receipt_po_item` FOREIGN KEY (`po_item_id`) REFERENCES `purchase_order_items` (`po_item_id`),
  CONSTRAINT `goods_receipt_items_ibfk_1` FOREIGN KEY (`goods_receipt_id`) REFERENCES `goods_receipts` (`goods_receipt_id`),
  CONSTRAINT `goods_receipt_items_chk_1` CHECK ((`received_quantity` > 0)),
  CONSTRAINT `goods_receipt_items_chk_2` CHECK ((`accepted_quantity` >= 0)),
  CONSTRAINT `goods_receipt_items_chk_3` CHECK ((`rejected_quantity` >= 0)),
  CONSTRAINT `goods_receipt_items_chk_4` CHECK (((`accepted_quantity` + `rejected_quantity`) <= `received_quantity`))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `goods_receipts`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `goods_receipts` (
  `goods_receipt_id` int NOT NULL AUTO_INCREMENT,
  `receipt_number` varchar(30) NOT NULL,
  `purchase_order_id` int NOT NULL,
  `warehouse_id` int NOT NULL,
  `received_by` int NOT NULL,
  `receipt_date` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `receipt_status` varchar(20) NOT NULL DEFAULT 'RECEIVED',
  PRIMARY KEY (`goods_receipt_id`),
  UNIQUE KEY `receipt_number` (`receipt_number`),
  KEY `purchase_order_id` (`purchase_order_id`),
  KEY `received_by` (`received_by`),
  KEY `idx_goods_receipt_warehouse` (`warehouse_id`),
  CONSTRAINT `fk_goods_receipt_warehouse` FOREIGN KEY (`warehouse_id`) REFERENCES `warehouses` (`warehouse_id`),
  CONSTRAINT `goods_receipts_ibfk_1` FOREIGN KEY (`purchase_order_id`) REFERENCES `purchase_orders` (`purchase_order_id`),
  CONSTRAINT `goods_receipts_ibfk_2` FOREIGN KEY (`received_by`) REFERENCES `employees` (`employee_id`),
  CONSTRAINT `goods_receipts_chk_1` CHECK ((`receipt_status` in (_utf8mb4'RECEIVED',_utf8mb4'INSPECTED',_utf8mb4'REJECTED')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `invoices`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `invoices` (
  `invoice_id` int NOT NULL AUTO_INCREMENT,
  `invoice_number` varchar(30) NOT NULL,
  `order_id` int NOT NULL,
  `invoice_date` date NOT NULL,
  `subtotal` decimal(14,2) NOT NULL,
  `tax_amount` decimal(14,2) NOT NULL DEFAULT '0.00',
  `total_amount` decimal(14,2) NOT NULL,
  `invoice_status` varchar(20) NOT NULL DEFAULT 'UNPAID',
  PRIMARY KEY (`invoice_id`),
  UNIQUE KEY `invoice_number` (`invoice_number`),
  UNIQUE KEY `order_id` (`order_id`),
  CONSTRAINT `invoices_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `customer_orders` (`order_id`),
  CONSTRAINT `chk_invoice_total` CHECK ((`total_amount` = (`subtotal` + `tax_amount`))),
  CONSTRAINT `invoices_chk_1` CHECK ((`subtotal` >= 0)),
  CONSTRAINT `invoices_chk_2` CHECK ((`tax_amount` >= 0)),
  CONSTRAINT `invoices_chk_3` CHECK ((`total_amount` >= 0)),
  CONSTRAINT `invoices_chk_4` CHECK ((`invoice_status` in (_utf8mb4'UNPAID',_utf8mb4'PAID',_utf8mb4'CANCELLED')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `production_orders`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `production_orders` (
  `production_order_id` int NOT NULL AUTO_INCREMENT,
  `production_order_number` varchar(30) NOT NULL,
  `bom_id` int NOT NULL,
  `order_item_id` int DEFAULT NULL,
  `production_quantity` int NOT NULL,
  `planned_start_date` date DEFAULT NULL,
  `planned_end_date` date DEFAULT NULL,
  `actual_start_date` date DEFAULT NULL,
  `actual_end_date` date DEFAULT NULL,
  `production_status` varchar(20) NOT NULL DEFAULT 'DRAFT',
  `created_by` int NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`production_order_id`),
  UNIQUE KEY `production_order_number` (`production_order_number`),
  KEY `bom_id` (`bom_id`),
  KEY `created_by` (`created_by`),
  KEY `idx_production_order_item` (`order_item_id`),
  CONSTRAINT `fk_production_order_item` FOREIGN KEY (`order_item_id`) REFERENCES `customer_order_items` (`order_item_id`),
  CONSTRAINT `production_orders_ibfk_1` FOREIGN KEY (`bom_id`) REFERENCES `bom` (`bom_id`),
  CONSTRAINT `production_orders_ibfk_2` FOREIGN KEY (`created_by`) REFERENCES `employees` (`employee_id`),
  CONSTRAINT `production_orders_chk_1` CHECK ((`production_quantity` > 0)),
  CONSTRAINT `production_orders_chk_2` CHECK ((`production_status` in (_utf8mb4'DRAFT',_utf8mb4'PLANNED',_utf8mb4'RELEASED',_utf8mb4'IN_PROGRESS',_utf8mb4'ON_HOLD',_utf8mb4'COMPLETED',_utf8mb4'CANCELLED'))),
  CONSTRAINT `production_orders_chk_3` CHECK (((`planned_end_date` is null) or (`planned_start_date` is null) or (`planned_end_date` >= `planned_start_date`)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `production_stage_records`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `production_stage_records` (
  `stage_record_id` int NOT NULL AUTO_INCREMENT,
  `production_order_id` int NOT NULL,
  `stage_name` varchar(60) NOT NULL,
  `stage_sequence` int NOT NULL,
  `planned_quantity` int NOT NULL,
  `completed_quantity` int NOT NULL DEFAULT '0',
  `stage_status` varchar(20) NOT NULL DEFAULT 'NOT_STARTED',
  `started_at` datetime DEFAULT NULL,
  `completed_at` datetime DEFAULT NULL,
  `recorded_by` int NOT NULL,
  PRIMARY KEY (`stage_record_id`),
  UNIQUE KEY `production_order_id` (`production_order_id`,`stage_sequence`),
  KEY `recorded_by` (`recorded_by`),
  CONSTRAINT `production_stage_records_ibfk_1` FOREIGN KEY (`production_order_id`) REFERENCES `production_orders` (`production_order_id`),
  CONSTRAINT `production_stage_records_ibfk_2` FOREIGN KEY (`recorded_by`) REFERENCES `employees` (`employee_id`),
  CONSTRAINT `production_stage_records_chk_1` CHECK ((`stage_sequence` > 0)),
  CONSTRAINT `production_stage_records_chk_2` CHECK ((`planned_quantity` > 0)),
  CONSTRAINT `production_stage_records_chk_3` CHECK ((`completed_quantity` >= 0)),
  CONSTRAINT `production_stage_records_chk_4` CHECK ((`completed_quantity` <= `planned_quantity`)),
  CONSTRAINT `production_stage_records_chk_5` CHECK ((`stage_status` in (_cp850'NOT_STARTED',_cp850'IN_PROGRESS',_cp850'COMPLETED',_cp850'ON_HOLD')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `purchase_order_items`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `purchase_order_items` (
  `po_item_id` int NOT NULL AUTO_INCREMENT,
  `purchase_order_id` int NOT NULL,
  `component_id` int NOT NULL,
  `requisition_item_id` int DEFAULT NULL,
  `ordered_quantity` decimal(12,3) NOT NULL,
  `unit_price` decimal(12,2) NOT NULL,
  PRIMARY KEY (`po_item_id`),
  UNIQUE KEY `purchase_order_id` (`purchase_order_id`,`component_id`),
  KEY `component_id` (`component_id`),
  KEY `idx_po_requisition_item` (`requisition_item_id`),
  CONSTRAINT `fk_po_requisition_item` FOREIGN KEY (`requisition_item_id`) REFERENCES `purchase_requisition_items` (`requisition_item_id`),
  CONSTRAINT `purchase_order_items_ibfk_1` FOREIGN KEY (`purchase_order_id`) REFERENCES `purchase_orders` (`purchase_order_id`),
  CONSTRAINT `purchase_order_items_ibfk_2` FOREIGN KEY (`component_id`) REFERENCES `components` (`component_id`),
  CONSTRAINT `purchase_order_items_chk_1` CHECK ((`ordered_quantity` > 0)),
  CONSTRAINT `purchase_order_items_chk_2` CHECK ((`unit_price` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `purchase_orders`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `purchase_orders` (
  `purchase_order_id` int NOT NULL AUTO_INCREMENT,
  `po_number` varchar(30) NOT NULL,
  `requisition_id` int DEFAULT NULL,
  `supplier_id` int NOT NULL,
  `created_by` int NOT NULL,
  `order_date` date NOT NULL,
  `expected_delivery_date` date DEFAULT NULL,
  `order_status` varchar(20) NOT NULL DEFAULT 'DRAFT',
  PRIMARY KEY (`purchase_order_id`),
  UNIQUE KEY `po_number` (`po_number`),
  KEY `requisition_id` (`requisition_id`),
  KEY `supplier_id` (`supplier_id`),
  KEY `created_by` (`created_by`),
  CONSTRAINT `purchase_orders_ibfk_1` FOREIGN KEY (`requisition_id`) REFERENCES `purchase_requisitions` (`requisition_id`),
  CONSTRAINT `purchase_orders_ibfk_2` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`supplier_id`),
  CONSTRAINT `purchase_orders_ibfk_3` FOREIGN KEY (`created_by`) REFERENCES `employees` (`employee_id`),
  CONSTRAINT `purchase_orders_chk_1` CHECK ((`order_status` in (_cp850'DRAFT',_cp850'APPROVED',_cp850'SENT',_cp850'PARTIALLY_RECEIVED',_cp850'RECEIVED',_cp850'CANCELLED'))),
  CONSTRAINT `purchase_orders_chk_2` CHECK (((`expected_delivery_date` is null) or (`expected_delivery_date` >= `order_date`)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `purchase_requisition_items`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `purchase_requisition_items` (
  `requisition_item_id` int NOT NULL AUTO_INCREMENT,
  `requisition_id` int NOT NULL,
  `component_id` int NOT NULL,
  `requested_quantity` decimal(12,3) NOT NULL,
  `required_date` date DEFAULT NULL,
  PRIMARY KEY (`requisition_item_id`),
  UNIQUE KEY `requisition_id` (`requisition_id`,`component_id`),
  KEY `component_id` (`component_id`),
  CONSTRAINT `purchase_requisition_items_ibfk_1` FOREIGN KEY (`requisition_id`) REFERENCES `purchase_requisitions` (`requisition_id`),
  CONSTRAINT `purchase_requisition_items_ibfk_2` FOREIGN KEY (`component_id`) REFERENCES `components` (`component_id`),
  CONSTRAINT `purchase_requisition_items_chk_1` CHECK ((`requested_quantity` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `purchase_requisitions`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `purchase_requisitions` (
  `requisition_id` int NOT NULL AUTO_INCREMENT,
  `requisition_number` varchar(30) NOT NULL,
  `requested_by` int NOT NULL,
  `approved_by` int DEFAULT NULL,
  `requisition_date` date NOT NULL,
  `requisition_status` varchar(20) NOT NULL DEFAULT 'PENDING',
  `approved_at` datetime DEFAULT NULL,
  PRIMARY KEY (`requisition_id`),
  UNIQUE KEY `requisition_number` (`requisition_number`),
  KEY `requested_by` (`requested_by`),
  KEY `approved_by` (`approved_by`),
  CONSTRAINT `purchase_requisitions_ibfk_1` FOREIGN KEY (`requested_by`) REFERENCES `employees` (`employee_id`),
  CONSTRAINT `purchase_requisitions_ibfk_2` FOREIGN KEY (`approved_by`) REFERENCES `employees` (`employee_id`),
  CONSTRAINT `purchase_requisitions_chk_1` CHECK ((`requisition_status` in (_cp850'PENDING',_cp850'APPROVED',_cp850'REJECTED',_cp850'ORDERED',_cp850'CANCELLED')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `quality_defects`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `quality_defects` (
  `defect_id` int NOT NULL AUTO_INCREMENT,
  `inspection_id` int NOT NULL,
  `defect_code` varchar(30) NOT NULL,
  `severity` varchar(20) NOT NULL,
  `defect_status` varchar(20) NOT NULL DEFAULT 'OPEN',
  PRIMARY KEY (`defect_id`),
  KEY `inspection_id` (`inspection_id`),
  CONSTRAINT `quality_defects_ibfk_1` FOREIGN KEY (`inspection_id`) REFERENCES `quality_inspections` (`inspection_id`),
  CONSTRAINT `quality_defects_chk_1` CHECK ((`severity` in (_cp850'LOW',_cp850'MEDIUM',_cp850'HIGH',_cp850'CRITICAL'))),
  CONSTRAINT `quality_defects_chk_2` CHECK ((`defect_status` in (_cp850'OPEN',_cp850'UNDER_REWORK',_cp850'RESOLVED',_cp850'ACCEPTED')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `quality_inspections`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `quality_inspections` (
  `inspection_id` int NOT NULL AUTO_INCREMENT,
  `vehicle_id` int NOT NULL,
  `inspector_id` int NOT NULL,
  `inspection_date` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `inspection_result` varchar(20) NOT NULL,
  PRIMARY KEY (`inspection_id`),
  KEY `vehicle_id` (`vehicle_id`),
  KEY `inspector_id` (`inspector_id`),
  CONSTRAINT `quality_inspections_ibfk_1` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`vehicle_id`),
  CONSTRAINT `quality_inspections_ibfk_2` FOREIGN KEY (`inspector_id`) REFERENCES `employees` (`employee_id`),
  CONSTRAINT `quality_inspections_chk_1` CHECK ((`inspection_result` in (_cp850'PASSED',_cp850'FAILED',_cp850'REQUIRES_REWORK')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `rework_records`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `rework_records` (
  `rework_id` int NOT NULL AUTO_INCREMENT,
  `defect_id` int NOT NULL,
  `assigned_to` int NOT NULL,
  `completed_by` int DEFAULT NULL,
  `rework_start_date` date DEFAULT NULL,
  `rework_completion_date` date DEFAULT NULL,
  `rework_status` varchar(20) NOT NULL DEFAULT 'PENDING',
  PRIMARY KEY (`rework_id`),
  KEY `defect_id` (`defect_id`),
  KEY `assigned_to` (`assigned_to`),
  KEY `completed_by` (`completed_by`),
  CONSTRAINT `rework_records_ibfk_1` FOREIGN KEY (`defect_id`) REFERENCES `quality_defects` (`defect_id`),
  CONSTRAINT `rework_records_ibfk_2` FOREIGN KEY (`assigned_to`) REFERENCES `employees` (`employee_id`),
  CONSTRAINT `rework_records_ibfk_3` FOREIGN KEY (`completed_by`) REFERENCES `employees` (`employee_id`),
  CONSTRAINT `rework_records_chk_1` CHECK ((`rework_status` in (_cp850'PENDING',_cp850'IN_PROGRESS',_cp850'COMPLETED'))),
  CONSTRAINT `rework_records_chk_2` CHECK (((`rework_completion_date` is null) or (`rework_start_date` is null) or (`rework_completion_date` >= `rework_start_date`)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `roles`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `roles` (
  `role_id` int NOT NULL AUTO_INCREMENT,
  `role_name` varchar(50) NOT NULL,
  PRIMARY KEY (`role_id`),
  UNIQUE KEY `role_name` (`role_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `stock_movements`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stock_movements` (
  `movement_id` int NOT NULL AUTO_INCREMENT,
  `component_id` int NOT NULL,
  `warehouse_id` int NOT NULL,
  `production_order_id` int DEFAULT NULL,
  `goods_receipt_item_id` int DEFAULT NULL,
  `movement_type` varchar(20) NOT NULL,
  `movement_quantity` decimal(12,3) NOT NULL,
  `movement_date` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `performed_by` int NOT NULL,
  PRIMARY KEY (`movement_id`),
  KEY `component_id` (`component_id`),
  KEY `warehouse_id` (`warehouse_id`),
  KEY `production_order_id` (`production_order_id`),
  KEY `goods_receipt_item_id` (`goods_receipt_item_id`),
  KEY `performed_by` (`performed_by`),
  CONSTRAINT `stock_movements_ibfk_1` FOREIGN KEY (`component_id`) REFERENCES `components` (`component_id`),
  CONSTRAINT `stock_movements_ibfk_2` FOREIGN KEY (`warehouse_id`) REFERENCES `warehouses` (`warehouse_id`),
  CONSTRAINT `stock_movements_ibfk_3` FOREIGN KEY (`production_order_id`) REFERENCES `production_orders` (`production_order_id`),
  CONSTRAINT `stock_movements_ibfk_4` FOREIGN KEY (`goods_receipt_item_id`) REFERENCES `goods_receipt_items` (`receipt_item_id`),
  CONSTRAINT `stock_movements_ibfk_5` FOREIGN KEY (`performed_by`) REFERENCES `employees` (`employee_id`),
  CONSTRAINT `stock_movements_chk_1` CHECK ((`movement_type` in (_cp850'RECEIPT',_cp850'ISSUE',_cp850'RESERVATION',_cp850'RELEASE',_cp850'CONSUMPTION',_cp850'ADJUSTMENT'))),
  CONSTRAINT `stock_movements_chk_2` CHECK ((`movement_quantity` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `suppliers`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `suppliers` (
  `supplier_id` int NOT NULL AUTO_INCREMENT,
  `supplier_code` varchar(20) NOT NULL,
  `supplier_name` varchar(120) NOT NULL,
  `contact_person` varchar(100) DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `supplier_status` varchar(20) NOT NULL DEFAULT 'ACTIVE',
  PRIMARY KEY (`supplier_id`),
  UNIQUE KEY `supplier_code` (`supplier_code`),
  CONSTRAINT `chk_supplier_status` CHECK ((`supplier_status` in (_cp850'ACTIVE',_cp850'INACTIVE',_cp850'BLACKLISTED')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `users`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `user_id` int NOT NULL AUTO_INCREMENT,
  `employee_id` int NOT NULL,
  `role_id` int NOT NULL,
  `username` varchar(50) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `account_status` varchar(20) NOT NULL DEFAULT 'ACTIVE',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  `last_login_at` datetime DEFAULT NULL,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `employee_id` (`employee_id`),
  UNIQUE KEY `username` (`username`),
  KEY `fk_users_role` (`role_id`),
  CONSTRAINT `fk_users_employee` FOREIGN KEY (`employee_id`) REFERENCES `employees` (`employee_id`),
  CONSTRAINT `fk_users_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`role_id`),
  CONSTRAINT `chk_account_status` CHECK ((`account_status` in (_cp850'ACTIVE',_cp850'INACTIVE',_cp850'LOCKED')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `vehicle_allocations`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicle_allocations` (
  `allocation_id` int NOT NULL AUTO_INCREMENT,
  `order_item_id` int NOT NULL,
  `vehicle_id` int NOT NULL,
  `allocation_date` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `allocation_status` varchar(20) NOT NULL DEFAULT 'RESERVED',
  `active_vehicle_id` int GENERATED ALWAYS AS ((case when (`allocation_status` in (_utf8mb4'RESERVED',_utf8mb4'DELIVERED')) then `vehicle_id` else NULL end)) STORED,
  PRIMARY KEY (`allocation_id`),
  UNIQUE KEY `uq_active_vehicle_allocation` (`active_vehicle_id`),
  KEY `order_item_id` (`order_item_id`),
  KEY `idx_vehicle_allocation_vehicle` (`vehicle_id`),
  CONSTRAINT `vehicle_allocations_ibfk_1` FOREIGN KEY (`order_item_id`) REFERENCES `customer_order_items` (`order_item_id`),
  CONSTRAINT `vehicle_allocations_ibfk_2` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`vehicle_id`),
  CONSTRAINT `vehicle_allocations_chk_1` CHECK ((`allocation_status` in (_utf8mb4'RESERVED',_utf8mb4'RELEASED',_utf8mb4'DELIVERED',_utf8mb4'CANCELLED')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `vehicle_models`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicle_models` (
  `model_id` int NOT NULL AUTO_INCREMENT,
  `model_code` varchar(20) NOT NULL,
  `model_name` varchar(100) NOT NULL,
  `vehicle_type` varchar(20) NOT NULL,
  `base_price` decimal(12,2) NOT NULL,
  `model_status` varchar(20) NOT NULL DEFAULT 'ACTIVE',
  PRIMARY KEY (`model_id`),
  UNIQUE KEY `model_code` (`model_code`),
  CONSTRAINT `chk_model_price` CHECK ((`base_price` >= 0)),
  CONSTRAINT `chk_model_status` CHECK ((`model_status` in (_cp850'ACTIVE',_cp850'INACTIVE',_cp850'DISCONTINUED'))),
  CONSTRAINT `chk_vehicle_type` CHECK ((`vehicle_type` in (_cp850'EV',_cp850'DIESEL')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `vehicles`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicles` (
  `vehicle_id` int NOT NULL AUTO_INCREMENT,
  `vin` varchar(30) NOT NULL,
  `production_order_id` int NOT NULL,
  `manufacture_date` date NOT NULL,
  `quality_status` varchar(20) NOT NULL DEFAULT 'PENDING',
  `inventory_status` varchar(20) NOT NULL DEFAULT 'HOLD',
  PRIMARY KEY (`vehicle_id`),
  UNIQUE KEY `vin` (`vin`),
  KEY `production_order_id` (`production_order_id`),
  CONSTRAINT `vehicles_ibfk_1` FOREIGN KEY (`production_order_id`) REFERENCES `production_orders` (`production_order_id`),
  CONSTRAINT `vehicles_chk_1` CHECK ((`quality_status` in (_cp850'PENDING',_cp850'PASSED',_cp850'FAILED'))),
  CONSTRAINT `vehicles_chk_2` CHECK ((`inventory_status` in (_cp850'HOLD',_cp850'AVAILABLE',_cp850'RESERVED',_cp850'SOLD')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `warehouses`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `warehouses` (
  `warehouse_id` int NOT NULL AUTO_INCREMENT,
  `warehouse_code` varchar(20) NOT NULL,
  `warehouse_name` varchar(100) NOT NULL,
  `location` varchar(150) NOT NULL,
  `warehouse_status` varchar(20) NOT NULL DEFAULT 'ACTIVE',
  PRIMARY KEY (`warehouse_id`),
  UNIQUE KEY `warehouse_code` (`warehouse_code`),
  CONSTRAINT `warehouses_chk_1` CHECK ((`warehouse_status` in (_cp850'ACTIVE',_cp850'INACTIVE')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-08 19:43:20
