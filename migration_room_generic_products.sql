-- Migration: Create room_genric_products table for conversational BOQ generation
-- This table stores generic room products with brand-specific applicability

CREATE TABLE IF NOT EXISTS room_genric_products (
    id SERIAL PRIMARY KEY,
    generic_product_name VARCHAR(255) NOT NULL,
    category VARCHAR(100),
    sub_category VARCHAR(100),
    determining_logic TEXT,
    qty_per_room TEXT,  -- Stores calculation formulas like "1 per 50 room", "5% of the room"
    par_level TEXT,     -- Stores par level formulas like "Available for 10 Adults x 3 par level"
    sub_categorty_1 VARCHAR(100),  -- Note: Keeping original spelling from source
    
    -- Hotel Tier Categories (Yes/No fields)
    select_tier VARCHAR(10),           -- 'Yes' or 'No'
    premium_tier VARCHAR(10),          -- 'Yes' or 'No'
    luxury_tier VARCHAR(10),           -- 'Yes' or 'No'
    service_apartment_tier VARCHAR(10), -- 'Yes' or 'No'
    
    -- IHG Brand Standards (stores product model numbers)
    ihg_holiday_inn_express VARCHAR(100),
    ihg_holiday_inn VARCHAR(100),
    ihg_vocco VARCHAR(100),
    ihg_crown_plaza VARCHAR(100),
    
    -- ACCOR Brand Standards (stores product model numbers)
    accor_mercure_grand_mercure VARCHAR(100),
    accor_novotel VARCHAR(100),
    
    -- MARRIOTT Brand Standards (stores product model numbers)
    marriott_ffi VARCHAR(100),
    marriott_fbs VARCHAR(100),
    marriott_cy VARCHAR(100),
    marriott_lm VARCHAR(100),
    marriott_marriott VARCHAR(100),
    marriott_westin VARCHAR(100),
    marriott_jw VARCHAR(100),
    
    -- HYATT Brand Standards (stores product model numbers)
    hyatt_hyatt_place VARCHAR(100),
    hyatt_hyatt_centric VARCHAR(100),
    hyatt_hyatt_regency VARCHAR(100),
    
    -- HILTON Brand Standards (stores product model numbers)
    hilton_spark VARCHAR(100),
    hilton_hampton VARCHAR(100),
    hilton_hgi VARCHAR(100),
    hilton_dth VARCHAR(100),
    hilton_hilton VARCHAR(100),
    
    -- Metadata
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create indexes for common query patterns
CREATE INDEX idx_room_genric_products_category ON room_genric_products(category);
CREATE INDEX idx_room_genric_products_sub_category ON room_genric_products(sub_category);
CREATE INDEX idx_room_genric_products_name ON room_genric_products(generic_product_name);

-- Create indexes for tier filtering
CREATE INDEX idx_room_genric_products_select_tier ON room_genric_products(select_tier) WHERE select_tier = 'Yes';
CREATE INDEX idx_room_genric_products_premium_tier ON room_genric_products(premium_tier) WHERE premium_tier = 'Yes';
CREATE INDEX idx_room_genric_products_luxury_tier ON room_genric_products(luxury_tier) WHERE luxury_tier = 'Yes';
CREATE INDEX idx_room_genric_products_service_apartment ON room_genric_products(service_apartment_tier) WHERE service_apartment_tier = 'Yes';

-- Add trigger for updated_at timestamp
CREATE OR REPLACE FUNCTION update_room_genric_products_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_room_genric_products_timestamp
    BEFORE UPDATE ON room_genric_products
    FOR EACH ROW
    EXECUTE FUNCTION update_room_genric_products_updated_at();

-- Add comments for documentation
COMMENT ON TABLE room_genric_products IS 'Generic room products with brand-specific applicability for conversational BOQ generation';
COMMENT ON COLUMN room_genric_products.generic_product_name IS 'Name of the generic product';
COMMENT ON COLUMN room_genric_products.determining_logic IS 'Logic to determine product applicability';
COMMENT ON COLUMN room_genric_products.qty_per_room IS 'Calculation formula for quantity (e.g., "1 per 50 room", "5% of the room")';
COMMENT ON COLUMN room_genric_products.par_level IS 'Par level calculation formula (e.g., "Available for 10 Adults x 3 par level")';
COMMENT ON COLUMN room_genric_products.select_tier IS 'Applicable for Select tier hotels (Yes/No)';
COMMENT ON COLUMN room_genric_products.premium_tier IS 'Applicable for Premium tier hotels (Yes/No)';
COMMENT ON COLUMN room_genric_products.luxury_tier IS 'Applicable for Luxury tier hotels (Yes/No)';
COMMENT ON COLUMN room_genric_products.service_apartment_tier IS 'Applicable for Service Apartment tier hotels (Yes/No)';
COMMENT ON COLUMN room_genric_products.ihg_holiday_inn_express IS 'Product model number for IHG Holiday Inn Express brand';
COMMENT ON COLUMN room_genric_products.marriott_marriott IS 'Product model number for Marriott brand';
