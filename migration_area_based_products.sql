-- ================================================================
-- Migration Script: Area-Based Product Management System
-- ================================================================
-- Purpose: Enhance product structure for area-based BOQ calculation
-- Date: December 23, 2025
-- ================================================================

-- ================================================================
-- STEP 1: TRUNCATE EXISTING PRODUCT DATA (As requested)
-- ================================================================

TRUNCATE TABLE supplier_products CASCADE;
TRUNCATE TABLE generic_product_areas CASCADE;
TRUNCATE TABLE generic_products CASCADE;
TRUNCATE TABLE product_categories CASCADE;
TRUNCATE TABLE hotel_areas CASCADE;

-- ================================================================
-- STEP 2: ENHANCE EXISTING TABLES
-- ================================================================

-- Add calculation formula to generic_product_areas
ALTER TABLE generic_product_areas 
ADD COLUMN IF NOT EXISTS calculation_formula JSONB DEFAULT '{"type": "per_room", "multiplier": 1}'::jsonb;

-- Add area_type to hotel_areas for better categorization
ALTER TABLE hotel_areas 
ADD COLUMN IF NOT EXISTS area_type VARCHAR(50) DEFAULT 'general';

-- Add parent category support for hierarchical categories
ALTER TABLE product_categories 
ADD COLUMN IF NOT EXISTS parent_category_id UUID REFERENCES product_categories(category_id) ON DELETE SET NULL;

-- ================================================================
-- STEP 3: CREATE NEW TABLES
-- ================================================================

-- Product Variants Table (for size, color, material variations)
CREATE TABLE IF NOT EXISTS product_variants (
    variant_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    generic_product_id UUID NOT NULL REFERENCES generic_products(generic_product_id) ON DELETE CASCADE,
    variant_name VARCHAR(255) NOT NULL,
    variant_code VARCHAR(100) UNIQUE,
    specifications JSONB DEFAULT '{}'::jsonb, -- {size: "120L", color: "white", material: "plastic"}
    sku_code VARCHAR(100),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Supplier Product Variants Pricing (links suppliers to specific variants)
CREATE TABLE IF NOT EXISTS supplier_product_variants (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    supplier_id UUID NOT NULL REFERENCES suppliers(supplier_id) ON DELETE CASCADE,
    variant_id UUID NOT NULL REFERENCES product_variants(variant_id) ON DELETE CASCADE,
    unit_price DECIMAL(12,2) NOT NULL,
    moq INTEGER DEFAULT 1, -- Minimum Order Quantity
    lead_time_days INTEGER,
    currency VARCHAR(10) DEFAULT 'INR',
    is_available BOOLEAN DEFAULT true,
    last_updated TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(supplier_id, variant_id)
);

-- ================================================================
-- STEP 4: POPULATE HOTEL AREAS (Standard Hotel Zones)
-- ================================================================

INSERT INTO hotel_areas (area_name, area_type, description) VALUES
-- Guest Areas
('Guest Room', 'guest_facing', 'Standard hotel guest room'),
('Bathroom', 'guest_facing', 'Guest room bathroom'),
('Balcony', 'guest_facing', 'Guest room balcony'),
('Corridor / Floor Lobby', 'guest_facing', 'Floor corridors and lobbies'),

-- Food & Beverage
('Restaurant', 'food_beverage', 'Main dining restaurant'),
('Coffee Shop', 'food_beverage', 'Coffee shop or café'),
('Bar / Lounge', 'food_beverage', 'Bar and lounge area'),
('Banquet Hall', 'food_beverage', 'Banquet and event space'),
('Conference Room', 'food_beverage', 'Meeting and conference rooms'),
('Kitchen', 'food_beverage', 'Main kitchen and prep areas'),
('Bakery', 'food_beverage', 'Bakery and pastry section'),
('Dish Wash Area', 'food_beverage', 'Dishwashing and cleaning area'),

-- Back of House
('Housekeeping Store', 'back_of_house', 'Housekeeping storage and supplies'),
('Laundry', 'back_of_house', 'Laundry and linen management'),
('Engineering / Maintenance', 'back_of_house', 'Engineering and maintenance workshop'),
('Staff Changing Room', 'back_of_house', 'Staff locker and changing rooms'),
('Staff Dining', 'back_of_house', 'Staff cafeteria'),

-- Public & Amenities
('Reception / Front Desk', 'amenities', 'Front desk and reception area'),
('Lobby', 'amenities', 'Main lobby and waiting area'),
('Business Center', 'amenities', 'Business center with workstations'),
('Gym', 'amenities', 'Fitness center and gym'),
('Spa', 'amenities', 'Spa and wellness center'),
('Swimming Pool', 'amenities', 'Swimming pool area'),
('Public Toilets', 'amenities', 'Public restroom facilities');

-- ================================================================
-- STEP 5: POPULATE PRODUCT CATEGORIES (Hierarchical)
-- ================================================================

-- Main Categories
INSERT INTO product_categories (category_id, category_name, parent_category_id, description) VALUES
(uuid_generate_v4(), 'Furniture', NULL, 'All types of furniture'),
(uuid_generate_v4(), 'Linen & Textiles', NULL, 'Bed linen, towels, curtains'),
(uuid_generate_v4(), 'Kitchen Equipment', NULL, 'Kitchen appliances and equipment'),
(uuid_generate_v4(), 'Cleaning Supplies', NULL, 'Cleaning tools and supplies'),
(uuid_generate_v4(), 'Bathroom Amenities', NULL, 'Bathroom fixtures and amenities'),
(uuid_generate_v4(), 'Electronic Equipment', NULL, 'TVs, phones, and electronics'),
(uuid_generate_v4(), 'Tableware & Glassware', NULL, 'Plates, glasses, cutlery'),
(uuid_generate_v4(), 'Guest Room Supplies', NULL, 'In-room guest supplies'),
(uuid_generate_v4(), 'Lighting', NULL, 'Light fixtures and bulbs'),
(uuid_generate_v4(), 'Waste Management', NULL, 'Trash bins and waste containers');

-- ================================================================
-- STEP 6: CREATE INDEXES FOR PERFORMANCE
-- ================================================================

CREATE INDEX IF NOT EXISTS idx_product_variants_generic_id ON product_variants(generic_product_id);
CREATE INDEX IF NOT EXISTS idx_supplier_variants_supplier ON supplier_product_variants(supplier_id);
CREATE INDEX IF NOT EXISTS idx_supplier_variants_variant ON supplier_product_variants(variant_id);
CREATE INDEX IF NOT EXISTS idx_generic_product_areas_product ON generic_product_areas(generic_product_id);
CREATE INDEX IF NOT EXISTS idx_generic_product_areas_area ON generic_product_areas(area_id);
CREATE INDEX IF NOT EXISTS idx_generic_products_category ON generic_products(category_id);
CREATE INDEX IF NOT EXISTS idx_generic_products_active ON generic_products(is_active);

-- ================================================================
-- STEP 7: ADD HELPFUL VIEWS
-- ================================================================

-- View: Product with Area Mappings
CREATE OR REPLACE VIEW vw_products_with_areas AS
SELECT 
    gp.generic_product_id,
    gp.product_name,
    gp.product_code,
    pc.category_name,
    ha.area_name,
    ha.area_type,
    gpa.is_essential,
    gpa.typical_quantity,
    gpa.calculation_formula
FROM generic_products gp
LEFT JOIN product_categories pc ON gp.category_id = pc.category_id
LEFT JOIN generic_product_areas gpa ON gp.generic_product_id = gpa.generic_product_id
LEFT JOIN hotel_areas ha ON gpa.area_id = ha.area_id
WHERE gp.is_active = true;

-- View: Product Variants with Pricing
CREATE OR REPLACE VIEW vw_product_variants_pricing AS
SELECT 
    gp.product_name,
    gp.product_code,
    pv.variant_name,
    pv.variant_code,
    pv.specifications,
    s.company_name as supplier_name,
    spv.unit_price,
    spv.moq,
    spv.currency,
    spv.is_available
FROM product_variants pv
JOIN generic_products gp ON pv.generic_product_id = gp.generic_product_id
LEFT JOIN supplier_product_variants spv ON pv.variant_id = spv.variant_id
LEFT JOIN suppliers s ON spv.supplier_id = s.supplier_id
WHERE pv.is_active = true;

-- ================================================================
-- STEP 8: UPDATE TRIGGERS FOR AUTO-TIMESTAMPS
-- ================================================================

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Add triggers for tables with updated_at
DROP TRIGGER IF EXISTS update_generic_products_updated_at ON generic_products;
CREATE TRIGGER update_generic_products_updated_at 
    BEFORE UPDATE ON generic_products 
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_product_variants_updated_at ON product_variants;
CREATE TRIGGER update_product_variants_updated_at 
    BEFORE UPDATE ON product_variants 
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_product_categories_updated_at ON product_categories;
CREATE TRIGGER update_product_categories_updated_at 
    BEFORE UPDATE ON product_categories 
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ================================================================
-- STEP 9: SAMPLE DATA FOR TESTING (OPTIONAL - Comment out if not needed)
-- ================================================================

-- Sample: Add "Waste Management" category products
DO $$
DECLARE
    waste_category_id UUID;
    trash_bin_id UUID;
    guest_room_area_id UUID;
    kitchen_area_id UUID;
    bathroom_area_id UUID;
BEGIN
    -- Get category ID
    SELECT category_id INTO waste_category_id 
    FROM product_categories WHERE category_name = 'Waste Management';
    
    -- Get area IDs
    SELECT area_id INTO guest_room_area_id FROM hotel_areas WHERE area_name = 'Guest Room';
    SELECT area_id INTO kitchen_area_id FROM hotel_areas WHERE area_name = 'Kitchen';
    SELECT area_id INTO bathroom_area_id FROM hotel_areas WHERE area_name = 'Bathroom';
    
    -- Insert Trash Bin product
    INSERT INTO generic_products (generic_product_id, category_id, product_name, product_code, description, unit_of_measurement, is_active)
    VALUES (uuid_generate_v4(), waste_category_id, 'Trash Bin', 'TRASH-BIN-001', 'Waste collection bin', 'pcs', true)
    RETURNING generic_product_id INTO trash_bin_id;
    
    -- Map to multiple areas with different quantities
    INSERT INTO generic_product_areas (generic_product_id, area_id, is_essential, typical_quantity, calculation_formula) VALUES
    (trash_bin_id, guest_room_area_id, true, 1, '{"type": "per_room", "multiplier": 1}'::jsonb),
    (trash_bin_id, kitchen_area_id, true, 5, '{"type": "per_kitchen", "multiplier": 5}'::jsonb),
    (trash_bin_id, bathroom_area_id, true, 1, '{"type": "per_bathroom", "multiplier": 1}'::jsonb);
    
    -- Create variants (Small, Medium, Large)
    INSERT INTO product_variants (generic_product_id, variant_name, variant_code, specifications) VALUES
    (trash_bin_id, 'Small (30L)', 'TRASH-BIN-30L', '{"capacity": "30L", "material": "plastic", "color": "white"}'::jsonb),
    (trash_bin_id, 'Medium (60L)', 'TRASH-BIN-60L', '{"capacity": "60L", "material": "plastic", "color": "white"}'::jsonb),
    (trash_bin_id, 'Large (120L)', 'TRASH-BIN-120L', '{"capacity": "120L", "material": "stainless steel", "color": "silver"}'::jsonb);
END $$;

-- ================================================================
-- COMPLETED! 
-- ================================================================

-- Summary of changes:
-- ✅ Truncated all product data tables
-- ✅ Added calculation_formula to generic_product_areas
-- ✅ Added area_type to hotel_areas
-- ✅ Created product_variants table
-- ✅ Created supplier_product_variants table
-- ✅ Populated 25 standard hotel areas
-- ✅ Populated 10 main product categories
-- ✅ Created performance indexes
-- ✅ Created helpful views
-- ✅ Added auto-update triggers
-- ✅ Added sample data (Trash Bin example)

-- Next Steps:
-- 1. Import your product CSV to generic_products table
-- 2. CSV columns needed: product_name, product_code, description, unit_of_measurement, is_active
-- 3. Leave generic_product_id, created_at, updated_at blank - they auto-generate
-- 4. For category_id, use one of the category IDs from product_categories table
-- 5. After import, map products to areas using generic_product_areas table

SELECT 'Migration completed successfully!' as status;
