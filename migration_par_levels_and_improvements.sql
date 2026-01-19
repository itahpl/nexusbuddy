-- ================================================================
-- Migration: PAR Levels Support + User-Friendly Manual Entry
-- ================================================================
-- Purpose: Add PAR level management and improve manual data entry
-- Date: December 23, 2025
-- ================================================================

-- ================================================================
-- STEP 1: ENHANCE PAR LEVELS TABLE
-- ================================================================

-- par_levels table already has all necessary columns from migration
-- Just ensure defaults are set
ALTER TABLE par_levels 
ALTER COLUMN par_level_id SET DEFAULT uuid_generate_v4(),
ALTER COLUMN created_at SET DEFAULT CURRENT_TIMESTAMP,
ALTER COLUMN updated_at SET DEFAULT CURRENT_TIMESTAMP;

-- ================================================================
-- STEP 2: ADD HUMAN-READABLE DEFAULTS FOR ALL TABLES
-- ================================================================

-- Make generic_product_id optional with DEFAULT for manual entry
ALTER TABLE generic_products 
ALTER COLUMN generic_product_id SET DEFAULT uuid_generate_v4();

-- Make timestamps auto-generate
ALTER TABLE generic_products 
ALTER COLUMN created_at SET DEFAULT CURRENT_TIMESTAMP,
ALTER COLUMN updated_at SET DEFAULT CURRENT_TIMESTAMP;

-- Same for product_categories
ALTER TABLE product_categories 
ALTER COLUMN category_id SET DEFAULT uuid_generate_v4(),
ALTER COLUMN created_at SET DEFAULT CURRENT_TIMESTAMP;

-- Same for hotel_areas
ALTER TABLE hotel_areas 
ALTER COLUMN area_id SET DEFAULT uuid_generate_v4(),
ALTER COLUMN created_at SET DEFAULT CURRENT_TIMESTAMP;

-- Same for generic_product_areas
ALTER TABLE generic_product_areas 
ALTER COLUMN id SET DEFAULT uuid_generate_v4(),
ALTER COLUMN created_at SET DEFAULT CURRENT_TIMESTAMP;

-- Same for product_variants
ALTER TABLE product_variants 
ALTER COLUMN variant_id SET DEFAULT uuid_generate_v4(),
ALTER COLUMN created_at SET DEFAULT CURRENT_TIMESTAMP,
ALTER COLUMN updated_at SET DEFAULT CURRENT_TIMESTAMP;

-- Same for par_levels
ALTER TABLE par_levels 
ALTER COLUMN created_at SET DEFAULT CURRENT_TIMESTAMP;

-- ================================================================
-- STEP 3: CREATE COMPREHENSIVE HOTEL PRODUCT MASTER LIST
-- ================================================================

-- Truncate and repopulate with complete categories
TRUNCATE TABLE product_categories CASCADE;

INSERT INTO product_categories (category_name, description) VALUES
-- Guest Room Categories
('Furniture - Guest Room', 'Beds, tables, chairs, wardrobes for guest rooms'),
('Linen - Guest Room', 'Bed sheets, pillow covers, duvets, blankets'),
('Bathroom Accessories', 'Towels, bath mats, shower curtains'),
('Guest Amenities', 'Shampoo, soap, dental kits, slippers'),
('Electrical - Guest Room', 'Kettles, TVs, safe lockers, hair dryers'),
('Housekeeping Supplies', 'Trash bins, tissue boxes, cleaning supplies'),

-- Restaurant / Dining Categories
('Furniture - Restaurant', 'Dining tables, chairs, buffet counters'),
('Tableware', 'Plates, bowls, glassware, cutlery'),
('Linen - Restaurant', 'Table cloths, napkins, chair covers'),

-- Kitchen Categories  
('Kitchen Equipment', 'Cooking ranges, fryers, refrigerators'),
('Kitchen Utensils', 'Pots, pans, knives, cutting boards'),
('Kitchen Cleaning', 'Mops, scrubbers, dishwashing supplies'),

-- Lobby / Front Office Categories
('Furniture - Lobby', 'Sofas, coffee tables, magazine racks'),
('Front Desk Equipment', 'Bell desk, luggage trolleys, signage'),

-- Spa / Gym / Pool Categories
('Spa Equipment', 'Massage beds, spa linens, robes'),
('Gym Equipment', 'Treadmills, dumbbells, yoga mats'),
('Pool Equipment', 'Loungers, pool towels, umbrellas'),

-- Housekeeping / Laundry Categories
('Housekeeping Equipment', 'Trolleys, vacuum cleaners, linen carts'),
('Laundry Consumables', 'Detergent, fabric softener, bleach'),

-- Staff Area Categories
('Staff Furniture', 'Lockers, benches, tables for staff areas'),
('Staff Uniform', 'Uniforms, shoes, aprons');

-- ================================================================
-- STEP 4: POPULATE MASTER PRODUCT LIST WITH PAR LEVELS
-- ================================================================

DO $$
DECLARE
    -- Category IDs
    cat_furniture_gr UUID;
    cat_linen_gr UUID;
    cat_bathroom UUID;
    cat_amenities UUID;
    cat_electrical UUID;
    cat_housekeeping UUID;
    cat_furniture_rest UUID;
    cat_tableware UUID;
    cat_linen_rest UUID;
    cat_kitchen_equip UUID;
    cat_kitchen_utensil UUID;
    cat_kitchen_clean UUID;
    
    -- Area IDs
    area_guest_room UUID;
    area_bathroom UUID;
    area_restaurant UUID;
    area_kitchen UUID;
    area_lobby UUID;
    area_spa UUID;
    area_gym UUID;
    area_pool UUID;
    area_housekeeping UUID;
    area_laundry UUID;
    
    -- Product ID variable
    product_id UUID;
BEGIN
    -- Get Category IDs
    SELECT category_id INTO cat_furniture_gr FROM product_categories WHERE category_name = 'Furniture - Guest Room';
    SELECT category_id INTO cat_linen_gr FROM product_categories WHERE category_name = 'Linen - Guest Room';
    SELECT category_id INTO cat_bathroom FROM product_categories WHERE category_name = 'Bathroom Accessories';
    SELECT category_id INTO cat_amenities FROM product_categories WHERE category_name = 'Guest Amenities';
    SELECT category_id INTO cat_electrical FROM product_categories WHERE category_name = 'Electrical - Guest Room';
    SELECT category_id INTO cat_housekeeping FROM product_categories WHERE category_name = 'Housekeeping Supplies';
    SELECT category_id INTO cat_tableware FROM product_categories WHERE category_name = 'Tableware';
    SELECT category_id INTO cat_kitchen_equip FROM product_categories WHERE category_name = 'Kitchen Equipment';
    
    -- Get Area IDs
    SELECT area_id INTO area_guest_room FROM hotel_areas WHERE area_name = 'Guest Room';
    SELECT area_id INTO area_bathroom FROM hotel_areas WHERE area_name = 'Bathroom';
    SELECT area_id INTO area_restaurant FROM hotel_areas WHERE area_name = 'Restaurant';
    SELECT area_id INTO area_kitchen FROM hotel_areas WHERE area_name = 'Kitchen';
    
    -- ===== GUEST ROOM FURNITURE =====
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_furniture_gr, 'Bed (King)', 'BED-KING', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_guest_room, true, 1, '{"type": "per_room", "multiplier": 1}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_guest_room, 1, 'standard', '1 per room');
    
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_furniture_gr, 'Mattress', 'MATTRESS', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_guest_room, true, 1, '{"type": "per_room", "multiplier": 1}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_guest_room, 1, 'standard', '1 per room');
    
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_furniture_gr, 'Bed Side Table', 'BEDSIDE-TABLE', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_guest_room, true, 1, '{"type": "per_room", "multiplier": 1}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_guest_room, 1, 'standard', '1 per room');
    
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_furniture_gr, 'Writing Desk', 'DESK-WRITE', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_guest_room, true, 1, '{"type": "per_room", "multiplier": 1}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_guest_room, 1, 'standard', '1 per room');
    
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_furniture_gr, 'Chair', 'CHAIR-DESK', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_guest_room, true, 1, '{"type": "per_room", "multiplier": 1}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_guest_room, 1, 'standard', '1 per room');
    
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_furniture_gr, 'Wardrobe', 'WARDROBE', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_guest_room, true, 1, '{"type": "per_room", "multiplier": 1}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_guest_room, 1, 'standard', '1 per room');
    
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_furniture_gr, 'Luggage Rack', 'LUGGAGE-RACK', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_guest_room, true, 1, '{"type": "per_room", "multiplier": 1}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_guest_room, 1, 'standard', '1 per room');
    
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_furniture_gr, 'Sofa / Arm Chair', 'SOFA-ARM', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_guest_room, true, 1, '{"type": "per_room", "multiplier": 1}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_guest_room, 1, 'standard', '1 per room');
    
    -- ===== GUEST ROOM LINEN =====
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_linen_gr, 'Bed Sheet', 'BED-SHEET', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_guest_room, true, 3, '{"type": "per_room", "multiplier": 3, "par": true}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_guest_room, 3, 'par', '3 PAR per room');
    
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_linen_gr, 'Pillow Cover', 'PILLOW-COVER', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_guest_room, true, 3, '{"type": "per_room", "multiplier": 3, "par": true}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_guest_room, 3, 'par', '3 PAR per room');
    
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_linen_gr, 'Duvet Cover', 'DUVET-COVER', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_guest_room, true, 3, '{"type": "per_room", "multiplier": 3, "par": true}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_guest_room, 3, 'par', '3 PAR per room');
    
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_linen_gr, 'Mattress Protector', 'MATTRESS-PROTECT', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_guest_room, true, 2, '{"type": "per_room", "multiplier": 2, "par": true}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_guest_room, 2, 'par', '2 PAR per room');
    
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_linen_gr, 'Blanket', 'BLANKET', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_guest_room, true, 2, '{"type": "per_room", "multiplier": 2, "par": true}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_guest_room, 2, 'par', '2 PAR per room');
    
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_linen_gr, 'Pillow', 'PILLOW', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_guest_room, true, 2, '{"type": "per_room", "multiplier": 2, "par": true}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_guest_room, 2, 'par', '2 PAR per room');
    
    -- ===== BATHROOM ACCESSORIES =====
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_bathroom, 'Bath Towel', 'TOWEL-BATH', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_bathroom, true, 3, '{"type": "per_bathroom", "multiplier": 3, "par": true}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_bathroom, 3, 'par', '3 PAR per bathroom');
    
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_bathroom, 'Hand Towel', 'TOWEL-HAND', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_bathroom, true, 3, '{"type": "per_bathroom", "multiplier": 3, "par": true}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_bathroom, 3, 'par', '3 PAR per bathroom');
    
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_bathroom, 'Face Towel', 'TOWEL-FACE', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_bathroom, true, 3, '{"type": "per_bathroom", "multiplier": 3, "par": true}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_bathroom, 3, 'par', '3 PAR per bathroom');
    
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_bathroom, 'Bath Mat', 'BATH-MAT', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_bathroom, true, 2, '{"type": "per_bathroom", "multiplier": 2, "par": true}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_bathroom, 2, 'par', '2 PAR per bathroom');
    
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_bathroom, 'Shower Curtain', 'SHOWER-CURTAIN', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_bathroom, true, 1, '{"type": "per_bathroom", "multiplier": 1}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_bathroom, 1, 'standard', '1 per bathroom');
    
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_bathroom, 'Hair Dryer', 'HAIR-DRYER', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_bathroom, true, 1, '{"type": "per_bathroom", "multiplier": 1}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_bathroom, 1, 'standard', '1 per bathroom');
    
    -- ===== GUEST AMENITIES =====
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_amenities, 'Shampoo', 'SHAMPOO-50ML', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_guest_room, true, 5, '{"type": "per_room", "multiplier": 5, "par": true}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_guest_room, 5, 'par', '5 PAR per room');
    
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_amenities, 'Conditioner', 'CONDITIONER-50ML', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_guest_room, true, 5, '{"type": "per_room", "multiplier": 5, "par": true}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_guest_room, 5, 'par', '5 PAR per room');
    
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_amenities, 'Body Wash', 'BODY-WASH-50ML', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_guest_room, true, 5, '{"type": "per_room", "multiplier": 5, "par": true}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_guest_room, 5, 'par', '5 PAR per room');
    
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_amenities, 'Soap', 'SOAP-BAR', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_guest_room, true, 5, '{"type": "per_room", "multiplier": 5, "par": true}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_guest_room, 5, 'par', '5 PAR per room');
    
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_amenities, 'Dental Kit', 'DENTAL-KIT', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_guest_room, true, 5, '{"type": "per_room", "multiplier": 5, "par": true}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_guest_room, 5, 'par', '5 PAR per room');
    
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_amenities, 'Slippers', 'SLIPPER-DISP', 'pair', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_guest_room, true, 2, '{"type": "per_room", "multiplier": 2, "par": true}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_guest_room, 2, 'par', '2 PAR per room');
    
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_amenities, 'Laundry Bag', 'LAUNDRY-BAG', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_guest_room, true, 2, '{"type": "per_room", "multiplier": 2, "par": true}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_guest_room, 2, 'par', '2 PAR per room');
    
    -- ===== ELECTRICAL EQUIPMENT =====
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_electrical, 'Kettle', 'KETTLE-ELEC', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_guest_room, true, 1, '{"type": "per_room", "multiplier": 1}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_guest_room, 1, 'standard', '1 per room');
    
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_electrical, 'Television', 'TV-LED-43', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_guest_room, true, 1, '{"type": "per_room", "multiplier": 1}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_guest_room, 1, 'standard', '1 per room');
    
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_electrical, 'Remote Control', 'TV-REMOTE', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_guest_room, true, 2, '{"type": "per_room", "multiplier": 2, "par": true}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_guest_room, 2, 'par', '2 PAR per room');
    
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_electrical, 'Safe Locker', 'SAFE-DIGITAL', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_guest_room, true, 1, '{"type": "per_room", "multiplier": 1}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_guest_room, 1, 'standard', '1 per room');
    
    -- ===== HOUSEKEEPING SUPPLIES =====
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_housekeeping, 'Trash Bin', 'TRASH-BIN', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_guest_room, true, 1, '{"type": "per_room", "multiplier": 1}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_guest_room, 1, 'standard', '1 per room');
    
    INSERT INTO generic_products (category_id, product_name, product_code, unit_of_measurement, is_active)
    VALUES (cat_housekeeping, 'Tissue Box', 'TISSUE-BOX', 'pcs', true) RETURNING generic_product_id INTO product_id;
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula)
    VALUES (product_id, area_guest_room, true, 3, '{"type": "per_room", "multiplier": 3, "par": true}'::jsonb);
    INSERT INTO par_levels (generic_product_id, area_id, par_quantity, par_type, calculation_note)
    VALUES (product_id, area_guest_room, 3, 'par', '3 PAR per room');
    
    -- Add more products as needed...
    
END $$;

-- ================================================================
-- STEP 5: CREATE HELPFUL VIEWS FOR MANUAL ENTRY
-- ================================================================

-- View: Products with human-readable category and area names
CREATE OR REPLACE VIEW vw_products_master_list AS
SELECT 
    gp.generic_product_id,
    gp.product_name,
    gp.product_code,
    pc.category_name,
    ha.area_name,
    ha.area_type,
    pl.par_quantity,
    pl.par_type,
    pl.calculation_note,
    gp.unit_of_measurement,
    gp.is_active
FROM generic_products gp
LEFT JOIN product_categories pc ON gp.category_id = pc.category_id
LEFT JOIN generic_product_areas gpa ON gp.generic_product_id = gpa.generic_product_id
LEFT JOIN hotel_areas ha ON gpa.area_id = ha.area_id
LEFT JOIN par_levels pl ON gp.generic_product_id = pl.generic_product_id AND ha.area_id = pl.area_id
WHERE gp.is_active = true
ORDER BY ha.area_name, pc.category_name, gp.product_name;

-- ================================================================
-- COMPLETED!
-- ================================================================

SELECT 
    (SELECT COUNT(*) FROM product_categories) as total_categories,
    (SELECT COUNT(*) FROM hotel_areas) as total_areas,
    (SELECT COUNT(*) FROM generic_products) as total_products,
    (SELECT COUNT(*) FROM par_levels) as total_par_levels,
    'Migration completed - Master product list with PAR levels ready!' as status;
