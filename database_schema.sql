-- ================================================================
--  Fully AI-Powered Hotel OS&E Management Platform - Database Schema
-- ================================================================
-- Purpose: Complete database schema for Hotelier & Supplier Platform
-- Database: PostgreSQL
-- Created: December 2025
-- ================================================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pg_trgm"; -- For fuzzy text search

-- ================================================================
-- 0. MULTI-TENANCY & ORGANIZATIONS
-- ================================================================

CREATE TABLE tenants (
    tenant_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_name VARCHAR(255) NOT NULL,
    tenant_code VARCHAR(100) UNIQUE,
    status VARCHAR(50) DEFAULT 'active' CHECK (status IN ('active', 'suspended', 'closed')),
    plan VARCHAR(50), -- free, standard, enterprise
    metadata JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE tenant_settings (
    tenant_id UUID PRIMARY KEY REFERENCES tenants(tenant_id) ON DELETE CASCADE,
    settings JSONB DEFAULT '{}'::jsonb,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ================================================================
-- 1. USER MANAGEMENT & AUTHENTICATION
-- ================================================================

-- Main Users Table
CREATE TABLE users (
    user_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id UUID REFERENCES tenants(tenant_id) ON DELETE SET NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(255) NOT NULL,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    phone_number VARCHAR(20),
    user_type VARCHAR(50) NOT NULL CHECK (user_type IN ('vendor', 'hotelier', 'admin', 'chain_manager', 'support')),
    is_active BOOLEAN DEFAULT true,
    email_verified BOOLEAN DEFAULT false,
    phone_verified BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    last_login_at TIMESTAMP WITH TIME ZONE,
    profile_image_url TEXT,
    avatar_url TEXT,
    metadata JSONB DEFAULT '{}'::jsonb
);

-- Enterprise RBAC roles
CREATE TABLE roles (
    role_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id UUID REFERENCES tenants(tenant_id) ON DELETE CASCADE,
    role_key VARCHAR(100) NOT NULL,
    role_name VARCHAR(255) NOT NULL,
    description TEXT,
    is_system BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(tenant_id, role_key)
);

CREATE TABLE permissions (
    permission_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    permission_key VARCHAR(150) UNIQUE NOT NULL,
    description TEXT
);

CREATE TABLE role_permissions (
    role_id UUID NOT NULL REFERENCES roles(role_id) ON DELETE CASCADE,
    permission_id UUID NOT NULL REFERENCES permissions(permission_id) ON DELETE CASCADE,
    PRIMARY KEY(role_id, permission_id)
);

CREATE TABLE user_role_assignments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    role_id UUID NOT NULL REFERENCES roles(role_id) ON DELETE CASCADE,
    assigned_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, role_id)
);

-- User Sessions for tracking logins
CREATE TABLE user_sessions (
    session_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    token_hash VARCHAR(255) NOT NULL,
    ip_address INET,
    user_agent TEXT,
    expires_at TIMESTAMP WITH TIME ZONE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- User roles for fine-grained permissions (Deepseek-compatible)
CREATE TABLE user_roles (
    role_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    role VARCHAR(50) NOT NULL CHECK (role IN (
        'HOTEL_ADMIN', 'HOTEL_STAFF', 'VENDOR_ADMIN',
        'VENDOR_SALES', 'PLATFORM_ADMIN', 'SUPPORT_AGENT'
    )),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ================================================================
-- 2. VENDOR/SUPPLIER MANAGEMENT
-- ================================================================

-- Vendor/Supplier Company Information
CREATE TABLE vendors (
    vendor_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id UUID REFERENCES tenants(tenant_id) ON DELETE SET NULL,
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    company_name VARCHAR(255) NOT NULL,
    company_registration_number VARCHAR(100) UNIQUE,
    gst_number VARCHAR(50),
    pan_number VARCHAR(50),
    business_type VARCHAR(100),
    year_established INTEGER,
    company_description TEXT,
    website_url TEXT,
    company_logo_url TEXT,
    vendor_type VARCHAR(50),
    approval_status VARCHAR(20) DEFAULT 'pending' CHECK (approval_status IN ('pending', 'approved', 'rejected', 'suspended')),
    country VARCHAR(100),
    state VARCHAR(100),
    city VARCHAR(100),
    postal_code VARCHAR(20),
    rating DECIMAL(3, 2) DEFAULT 0.00 CHECK (rating >= 0 AND rating <= 5),
    total_reviews INTEGER DEFAULT 0,
    is_verified BOOLEAN DEFAULT false,
    verification_date TIMESTAMP WITH TIME ZONE,
    is_active BOOLEAN DEFAULT true,
    created_by UUID REFERENCES users(user_id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    metadata JSONB DEFAULT '{}'::jsonb
);

-- Vendor Contact Persons
CREATE TABLE vendor_contacts (
    contact_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    vendor_id UUID NOT NULL REFERENCES vendors(vendor_id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    designation VARCHAR(100),
    email VARCHAR(255),
    phone_number VARCHAR(20),
    is_primary BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Vendor Addresses (Multiple addresses per vendor)
CREATE TABLE vendor_addresses (
    address_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    vendor_id UUID NOT NULL REFERENCES vendors(vendor_id) ON DELETE CASCADE,
    address_type VARCHAR(50) CHECK (address_type IN ('registered', 'warehouse', 'office', 'billing')),
    address_line1 VARCHAR(255) NOT NULL,
    address_line2 VARCHAR(255),
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL,
    country VARCHAR(100) NOT NULL DEFAULT 'India',
    postal_code VARCHAR(20) NOT NULL,
    landmark VARCHAR(255),
    is_primary BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Vendor Documents (Certificates, Licenses, etc.)
CREATE TABLE vendor_documents (
    document_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    vendor_id UUID NOT NULL REFERENCES vendors(vendor_id) ON DELETE CASCADE,
    document_type VARCHAR(100) NOT NULL,
    document_name VARCHAR(255) NOT NULL,
    document_url TEXT NOT NULL,
    document_number VARCHAR(100),
    issue_date DATE,
    expiry_date DATE,
    is_verified BOOLEAN DEFAULT false,
    verified_by UUID REFERENCES users(user_id) ON DELETE SET NULL,
    verified_at TIMESTAMP WITH TIME ZONE,
    uploaded_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Vendor Categories (Deepseek-style high-level OS&E categories)
CREATE TABLE vendor_categories (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    vendor_id UUID NOT NULL REFERENCES vendors(vendor_id) ON DELETE CASCADE,
    category VARCHAR(100) NOT NULL CHECK (category IN (
        'FURNITURE', 'LINEN', 'CUTLERY', 'ELECTRONICS', 'AMENITIES',
        'CLEANING_SUPPLIES', 'FOOD_BEVERAGE', 'SAFETY_EQUIPMENT',
        'MAINTENANCE', 'TECHNOLOGY', 'OTHERS'
    )),
    specializations TEXT[],
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(vendor_id, category)
);

-- ================================================================
-- 3. HOTEL/CHAIN/BRAND MANAGEMENT
-- ================================================================

-- Hotel Chains/Brands (Taj, Marriott, Hilton, IHG, etc.)
CREATE TABLE hotel_chains (
    chain_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id UUID REFERENCES tenants(tenant_id) ON DELETE SET NULL,
    chain_name VARCHAR(255) NOT NULL UNIQUE,
    chain_code VARCHAR(50) UNIQUE,
    description TEXT,
    logo_url TEXT,
    website_url TEXT,
    headquarters_location VARCHAR(255),
    headquarters_country VARCHAR(100),
    headquarters_city VARCHAR(100),
    total_properties INTEGER DEFAULT 0,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Hotel Brands under Chains (e.g., Marriott has multiple brands)
CREATE TABLE hotel_brands (
    brand_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id UUID REFERENCES tenants(tenant_id) ON DELETE SET NULL,
    chain_id UUID REFERENCES hotel_chains(chain_id) ON DELETE CASCADE,
    brand_name VARCHAR(255) NOT NULL,
    brand_code VARCHAR(50) UNIQUE,
    brand_category VARCHAR(50) CHECK (brand_category IN ('luxury', 'premium', 'mid-range', 'budget', 'boutique')),
    description TEXT,
    logo_url TEXT,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Individual Hotels
CREATE TABLE hotels (
    hotel_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id UUID REFERENCES tenants(tenant_id) ON DELETE SET NULL,
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    chain_id UUID REFERENCES hotel_chains(chain_id) ON DELETE SET NULL,
    brand_id UUID REFERENCES hotel_brands(brand_id) ON DELETE SET NULL,
    hotel_name VARCHAR(255) NOT NULL,
    hotel_code VARCHAR(50) UNIQUE,
    property_type VARCHAR(50) CHECK (property_type IN ('hotel', 'resort', 'boutique', 'serviced_apartment', 'lodge')),
    star_rating INTEGER CHECK (star_rating >= 1 AND star_rating <= 5),
    total_rooms INTEGER,
    address_line1 VARCHAR(255) NOT NULL,
    address_line2 VARCHAR(255),
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL,
    country VARCHAR(100) NOT NULL DEFAULT 'India',
    postal_code VARCHAR(20) NOT NULL,
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    phone_number VARCHAR(20),
    email VARCHAR(255),
    website_url TEXT,
    opening_date DATE,
    status VARCHAR(50) CHECK (status IN ('planning', 'under_construction', 'pre_opening', 'operational', 'renovation', 'closed')),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    metadata JSONB DEFAULT '{}'::jsonb
);

-- Hotel Areas (Rooms, Kitchen, Bar, SPA, BOH, FOH, etc.)
CREATE TABLE hotel_areas (
    area_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    area_name VARCHAR(100) NOT NULL UNIQUE,
    area_code VARCHAR(50) UNIQUE,
    parent_area_id UUID REFERENCES hotel_areas(area_id) ON DELETE SET NULL,
    area_category VARCHAR(50) CHECK (area_category IN ('FOH', 'BOH', 'guest_area', 'service_area', 'recreational')),
    description TEXT,
    icon_url TEXT,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Room Types (King, Queen, Twin, Suite, etc.)
CREATE TABLE room_types (
    room_type_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    room_type_name VARCHAR(100) NOT NULL, -- 'King Room', 'Queen Room', 'Twin Room', 'Junior Suite'
    room_type_code VARCHAR(50) UNIQUE NOT NULL,
    bed_type VARCHAR(50), -- 'king', 'queen', 'twin', 'double'
    number_of_beds INTEGER DEFAULT 1,
    bed_size VARCHAR(50), -- '180x200cm', '150x200cm'
    max_occupancy INTEGER,
    room_area_sqft DECIMAL(10, 2),
    category VARCHAR(50), -- 'standard', 'deluxe', 'premium', 'suite'
    description TEXT,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Pre-populate common hotel areas
INSERT INTO hotel_areas (area_name, area_code, area_category, description) VALUES
('Guest Rooms', 'GUEST_ROOM', 'FOH', 'Standard guest accommodation rooms'),
('Suites', 'SUITE', 'FOH', 'Premium suites and luxury accommodations'),
('Lobby', 'LOBBY', 'FOH', 'Main entrance and reception area'),
('Restaurant', 'RESTAURANT', 'FOH', 'Main dining area'),
('Bar', 'BAR', 'FOH', 'Bar and lounge area'),
('SPA', 'SPA', 'recreational', 'Spa and wellness center'),
('Gym', 'GYM', 'recreational', 'Fitness center'),
('Pool', 'POOL', 'recreational', 'Swimming pool area'),
('Banquet Hall', 'BANQUET', 'FOH', 'Event and conference halls'),
('Kitchen', 'KITCHEN', 'BOH', 'Main kitchen and food preparation'),
('Housekeeping', 'HOUSEKEEPING', 'BOH', 'Housekeeping and laundry'),
('Back Office', 'BACK_OFFICE', 'BOH', 'Administrative offices'),
('Storage', 'STORAGE', 'BOH', 'Storage and warehouse'),
('Garden', 'GARDEN', 'recreational', 'Outdoor garden area'),
('Cafe', 'CAFE', 'FOH', 'Coffee shop or cafe');

-- Pre-populate common room types
INSERT INTO room_types (room_type_name, room_type_code, bed_type, number_of_beds, bed_size, max_occupancy, room_area_sqft, category) VALUES
('Standard King Room', 'STD_KING', 'king', 1, '180x200cm', 2, 350, 'standard'),
('Standard Queen Room', 'STD_QUEEN', 'queen', 1, '150x200cm', 2, 320, 'standard'),
('Standard Twin Room', 'STD_TWIN', 'twin', 2, '90x200cm', 2, 340, 'standard'),
('Deluxe King Room', 'DLX_KING', 'king', 1, '180x200cm', 2, 420, 'deluxe'),
('Deluxe Queen Room', 'DLX_QUEEN', 'queen', 1, '150x200cm', 2, 400, 'deluxe'),
('Deluxe Twin Room', 'DLX_TWIN', 'twin', 2, '90x200cm', 2, 410, 'deluxe'),
('Junior Suite', 'JR_SUITE', 'king', 1, '180x200cm', 3, 550, 'suite'),
('Executive Suite', 'EXEC_SUITE', 'king', 1, '180x200cm', 3, 750, 'suite'),
('Presidential Suite', 'PRES_SUITE', 'king', 2, '180x200cm', 4, 1200, 'suite'),
('Family Room', 'FAMILY', 'queen', 2, '150x200cm', 4, 550, 'standard'),
('Accessible Room', 'ACCESSIBLE', 'queen', 1, '150x200cm', 2, 400, 'standard'),
('Studio Apartment', 'STUDIO', 'queen', 1, '150x200cm', 2, 450, 'premium');

-- Hotel Area Assignment (Which areas exist in which hotel)
CREATE TABLE hotel_area_mapping (
    mapping_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    hotel_id UUID NOT NULL REFERENCES hotels(hotel_id) ON DELETE CASCADE,
    area_id UUID NOT NULL REFERENCES hotel_areas(area_id) ON DELETE CASCADE,
    number_of_units INTEGER DEFAULT 1, -- e.g., 100 rooms, 3 kitchens, 2 restaurants
    unit_type VARCHAR(50), -- 'room', 'outlet', 'facility', 'area'
    total_area_sqft DECIMAL(10, 2),
    floor_number VARCHAR(20),
    notes TEXT,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(hotel_id, area_id, floor_number)
);

-- Hotel Room Inventory (Detailed room count by type)
CREATE TABLE hotel_room_inventory (
    inventory_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    hotel_id UUID NOT NULL REFERENCES hotels(hotel_id) ON DELETE CASCADE,
    room_type_id UUID NOT NULL REFERENCES room_types(room_type_id) ON DELETE CASCADE,
    number_of_rooms INTEGER NOT NULL,
    floor_numbers VARCHAR(255), -- 'Floor 2-5', 'Floor 10-12'
    room_numbers_range VARCHAR(255), -- '201-250', '1001-1050'
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(hotel_id, room_type_id)
);

-- ================================================================
-- 4. BRAND STANDARDS (Chain-specific product standards)
-- ================================================================

-- Brand Standards for different hotel chains/brands
CREATE TABLE brand_standards (
    standard_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    chain_id UUID REFERENCES hotel_chains(chain_id) ON DELETE CASCADE,
    brand_id UUID REFERENCES hotel_brands(brand_id) ON DELETE CASCADE,
    area_id UUID NOT NULL REFERENCES hotel_areas(area_id) ON DELETE CASCADE,
    standard_name VARCHAR(255) NOT NULL,
    description TEXT,
    version VARCHAR(50),
    effective_from DATE NOT NULL,
    effective_to DATE,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ================================================================
-- 5. PRODUCT MANAGEMENT
-- ================================================================

-- Product Categories (Hierarchical structure)
CREATE TABLE product_categories (
    category_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    parent_category_id UUID REFERENCES product_categories(category_id) ON DELETE CASCADE,
    category_name VARCHAR(255) NOT NULL,
    category_code VARCHAR(50) UNIQUE,
    description TEXT,
    level INTEGER DEFAULT 1, -- Hierarchy level
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Generic Product Names (Standard names used by hotels)
CREATE TABLE generic_products (
    generic_product_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    category_id UUID REFERENCES product_categories(category_id) ON DELETE SET NULL,
    product_name VARCHAR(255) NOT NULL,
    product_code VARCHAR(100) UNIQUE,
    description TEXT,
    specifications JSONB DEFAULT '{}'::jsonb,
    unit_of_measurement VARCHAR(50),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Generic Product to Hotel Area Mapping
CREATE TABLE generic_product_areas (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    generic_product_id UUID NOT NULL REFERENCES generic_products(generic_product_id) ON DELETE CASCADE,
    area_id UUID NOT NULL REFERENCES hotel_areas(area_id) ON DELETE CASCADE,
    is_essential BOOLEAN DEFAULT false, -- Must-have or optional
    typical_quantity INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(generic_product_id, area_id)
);

-- Product Quantity Templates (Calculation formulas for facility sheets)
CREATE TABLE product_quantity_templates (
    template_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    generic_product_id UUID NOT NULL REFERENCES generic_products(generic_product_id) ON DELETE CASCADE,
    area_id UUID REFERENCES hotel_areas(area_id) ON DELETE CASCADE,
    room_type_id UUID REFERENCES room_types(room_type_id) ON DELETE CASCADE,
    brand_id UUID REFERENCES hotel_brands(brand_id) ON DELETE CASCADE,
    chain_id UUID REFERENCES hotel_chains(chain_id) ON DELETE CASCADE,
    quantity_per_unit DECIMAL(10, 2) NOT NULL, -- e.g., 2 pillows per room, 1.5 towels per bed
    calculation_formula VARCHAR(255), -- e.g., 'units * 2', 'units * area_sqft / 100'
    min_quantity INTEGER,
    max_quantity INTEGER,
    unit_type VARCHAR(50), -- 'per_room', 'per_outlet', 'per_sqft', 'per_seat', 'per_bed'
    is_brand_standard BOOLEAN DEFAULT false,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- PAR Levels (Periodic Automatic Replacement levels for linen & inventory)
CREATE TABLE par_levels (
    par_level_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    hotel_id UUID REFERENCES hotels(hotel_id) ON DELETE CASCADE,
    brand_id UUID REFERENCES hotel_brands(brand_id) ON DELETE CASCADE,
    generic_product_id UUID NOT NULL REFERENCES generic_products(generic_product_id) ON DELETE CASCADE,
    area_id UUID REFERENCES hotel_areas(area_id) ON DELETE CASCADE,
    room_type_id UUID REFERENCES room_types(room_type_id) ON DELETE CASCADE,
    
    -- PAR Level Configuration
    par_level DECIMAL(10, 2) NOT NULL, -- Standard PAR multiplier (e.g., 3.0 for linen)
    par_type VARCHAR(50) CHECK (par_type IN ('linen', 'inventory', 'consumable', 'equipment')),
    
    -- Detailed Breakdown
    on_bed_quantity DECIMAL(10, 2), -- Quantity on bed/in use
    in_use_quantity DECIMAL(10, 2), -- Currently being used
    in_laundry_quantity DECIMAL(10, 2), -- In laundry cycle
    backup_quantity DECIMAL(10, 2), -- Backup/reserve stock
    total_par_quantity DECIMAL(10, 2), -- Total required (sum of above)
    
    -- Thresholds
    minimum_quantity INTEGER, -- Reorder point
    maximum_quantity INTEGER, -- Maximum stock level
    reorder_quantity INTEGER, -- How much to reorder
    
    -- Laundry Cycle (for linen items)
    laundry_cycle_days INTEGER, -- How often laundered (daily, weekly)
    replacement_cycle_months INTEGER, -- When to replace (6 months, 12 months)
    
    unit_of_measurement VARCHAR(50),
    is_active BOOLEAN DEFAULT true,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Actual Product Brands/Models from Vendors
CREATE TABLE products (
    product_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    vendor_id UUID NOT NULL REFERENCES vendors(vendor_id) ON DELETE CASCADE,
    generic_product_id UUID REFERENCES generic_products(generic_product_id) ON DELETE SET NULL,
    category_id UUID REFERENCES product_categories(category_id) ON DELETE SET NULL,
    brand_name VARCHAR(255),
    model_number VARCHAR(100),
    product_name VARCHAR(255) NOT NULL,
    product_code VARCHAR(100) UNIQUE,
    description TEXT,
    specifications JSONB DEFAULT '{}'::jsonb,
    unit_of_measurement VARCHAR(50),
    unit_price DECIMAL(15, 2),
    currency VARCHAR(10) DEFAULT 'INR',
    min_order_quantity INTEGER DEFAULT 1,
    lead_time_days INTEGER,
    warranty_period_months INTEGER,
    is_available BOOLEAN DEFAULT true,
    is_featured BOOLEAN DEFAULT false,
    rating DECIMAL(3, 2) DEFAULT 0.00 CHECK (rating >= 0 AND rating <= 5),
    total_reviews INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    metadata JSONB DEFAULT '{}'::jsonb
);

-- Product Images
CREATE TABLE product_images (
    image_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    product_id UUID NOT NULL REFERENCES products(product_id) ON DELETE CASCADE,
    image_url TEXT NOT NULL,
    image_type VARCHAR(50) CHECK (image_type IN ('main', 'gallery', 'specification', 'certificate')),
    display_order INTEGER DEFAULT 0,
    uploaded_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Product Documents (Brochures, Certificates, Data sheets)
CREATE TABLE product_documents (
    document_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    product_id UUID NOT NULL REFERENCES products(product_id) ON DELETE CASCADE,
    document_type VARCHAR(100) NOT NULL,
    document_name VARCHAR(255) NOT NULL,
    document_url TEXT NOT NULL,
    uploaded_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Brand Standard to Product Mapping
CREATE TABLE brand_standard_products (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    standard_id UUID NOT NULL REFERENCES brand_standards(standard_id) ON DELETE CASCADE,
    generic_product_id UUID REFERENCES generic_products(generic_product_id) ON DELETE CASCADE,
    product_id UUID REFERENCES products(product_id) ON DELETE CASCADE,
    is_mandatory BOOLEAN DEFAULT false,
    is_preferred BOOLEAN DEFAULT false,
    quantity_per_unit INTEGER, -- e.g., 2 pillows per room
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ================================================================
-- 6. INVENTORY MANAGEMENT
-- ================================================================

-- Hotel Inventory
CREATE TABLE hotel_inventory (
    inventory_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    hotel_id UUID NOT NULL REFERENCES hotels(hotel_id) ON DELETE CASCADE,
    area_id UUID REFERENCES hotel_areas(area_id) ON DELETE SET NULL,
    product_id UUID REFERENCES products(product_id) ON DELETE SET NULL,
    generic_product_id UUID REFERENCES generic_products(generic_product_id) ON DELETE SET NULL,
    quantity INTEGER NOT NULL DEFAULT 0,
    unit_of_measurement VARCHAR(50),
    purchase_date DATE,
    purchase_price DECIMAL(15, 2),
    condition VARCHAR(50) CHECK (condition IN ('new', 'good', 'fair', 'needs_replacement', 'damaged')),
    last_maintenance_date DATE,
    next_maintenance_date DATE,
    warranty_expiry_date DATE,
    -- Deepseek-style stock management fields
    minimum_stock_level INTEGER,
    maximum_stock_level INTEGER,
    reorder_point INTEGER,
    reorder_quantity INTEGER,
    average_monthly_usage INTEGER,
    last_restocked_at TIMESTAMP WITH TIME ZONE,
    last_used_at TIMESTAMP WITH TIME ZONE,
    location_details TEXT,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Inventory Transactions (Track all inventory movements)
CREATE TABLE inventory_transactions (
    transaction_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    inventory_id UUID NOT NULL REFERENCES hotel_inventory(inventory_id) ON DELETE CASCADE,
    transaction_type VARCHAR(50) CHECK (transaction_type IN ('purchase', 'consumption', 'transfer', 'maintenance', 'disposal', 'adjustment', 'laundry_out', 'laundry_in')),
    quantity_change INTEGER NOT NULL,
    from_area_id UUID REFERENCES hotel_areas(area_id) ON DELETE SET NULL,
    to_area_id UUID REFERENCES hotel_areas(area_id) ON DELETE SET NULL,
    reason TEXT,
    performed_by UUID REFERENCES users(user_id) ON DELETE SET NULL,
    transaction_date TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    metadata JSONB DEFAULT '{}'::jsonb
);

-- Laundry Management (Track linen in laundry cycle)
CREATE TABLE laundry_tracking (
    laundry_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    hotel_id UUID NOT NULL REFERENCES hotels(hotel_id) ON DELETE CASCADE,
    batch_number VARCHAR(100) UNIQUE NOT NULL,
    batch_date DATE NOT NULL DEFAULT CURRENT_DATE,
    laundry_type VARCHAR(50) CHECK (laundry_type IN ('in_house', 'outsourced')),
    vendor_id UUID REFERENCES vendors(vendor_id) ON DELETE SET NULL, -- If outsourced
    status VARCHAR(50) DEFAULT 'sent' CHECK (status IN ('sent', 'in_process', 'ready', 'received', 'inspected')),
    sent_date TIMESTAMP WITH TIME ZONE,
    expected_return_date DATE,
    actual_return_date TIMESTAMP WITH TIME ZONE,
    total_items_sent INTEGER,
    total_items_received INTEGER,
    items_damaged INTEGER DEFAULT 0,
    items_lost INTEGER DEFAULT 0,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Laundry Tracking Items (Detailed item-wise tracking)
CREATE TABLE laundry_tracking_items (
    item_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    laundry_id UUID NOT NULL REFERENCES laundry_tracking(laundry_id) ON DELETE CASCADE,
    generic_product_id UUID NOT NULL REFERENCES generic_products(generic_product_id) ON DELETE CASCADE,
    area_id UUID REFERENCES hotel_areas(area_id) ON DELETE SET NULL,
    room_type_id UUID REFERENCES room_types(room_type_id) ON DELETE SET NULL,
    quantity_sent INTEGER NOT NULL,
    quantity_received INTEGER,
    quantity_damaged INTEGER DEFAULT 0,
    quantity_lost INTEGER DEFAULT 0,
    condition_notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ================================================================
-- 7. ENQUIRY & RFQ/BOQ MANAGEMENT
-- ================================================================

-- Enquiries from Hotels
CREATE TABLE enquiries (
    enquiry_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    hotel_id UUID NOT NULL REFERENCES hotels(hotel_id) ON DELETE CASCADE,
    enquiry_number VARCHAR(100) UNIQUE NOT NULL,
    enquiry_type VARCHAR(50) CHECK (enquiry_type IN ('new_opening', 'renovation', 'replacement', 'expansion', 'maintenance', 'general')),
    title VARCHAR(255) NOT NULL,
    description TEXT,
    required_by_date DATE,
    budget_range_min DECIMAL(15, 2),
    budget_range_max DECIMAL(15, 2),
    currency VARCHAR(10) DEFAULT 'INR',
    status VARCHAR(50) DEFAULT 'draft' CHECK (status IN ('draft', 'submitted', 'in_review', 'rfq_sent', 'quotes_received', 'evaluation', 'awarded', 'closed', 'cancelled')),
    priority VARCHAR(20) CHECK (priority IN ('low', 'medium', 'high', 'urgent')),
    created_by UUID REFERENCES users(user_id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    metadata JSONB DEFAULT '{}'::jsonb
);

-- Enquiry Items (Products/Services requested)
CREATE TABLE enquiry_items (
    enquiry_item_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    enquiry_id UUID NOT NULL REFERENCES enquiries(enquiry_id) ON DELETE CASCADE,
    area_id UUID REFERENCES hotel_areas(area_id) ON DELETE SET NULL,
    generic_product_id UUID REFERENCES generic_products(generic_product_id) ON DELETE SET NULL,
    item_description TEXT NOT NULL,
    specifications JSONB DEFAULT '{}'::jsonb,
    quantity INTEGER NOT NULL,
    unit_of_measurement VARCHAR(50),
    estimated_unit_price DECIMAL(15, 2),
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Request for Quotation (RFQ)
CREATE TABLE rfqs (
    rfq_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    enquiry_id UUID REFERENCES enquiries(enquiry_id) ON DELETE CASCADE,
    hotel_id UUID NOT NULL REFERENCES hotels(hotel_id) ON DELETE CASCADE,
    rfq_number VARCHAR(100) UNIQUE NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    issue_date DATE NOT NULL DEFAULT CURRENT_DATE,
    submission_deadline DATE NOT NULL,
    valid_until_date DATE,
    terms_and_conditions TEXT,
    status VARCHAR(50) DEFAULT 'draft' CHECK (status IN ('draft', 'issued', 'responses_received', 'evaluation', 'awarded', 'closed', 'cancelled')),
    created_by UUID REFERENCES users(user_id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    metadata JSONB DEFAULT '{}'::jsonb
);

-- RFQ Items
CREATE TABLE rfq_items (
    rfq_item_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    rfq_id UUID NOT NULL REFERENCES rfqs(rfq_id) ON DELETE CASCADE,
    enquiry_item_id UUID REFERENCES enquiry_items(enquiry_item_id) ON DELETE SET NULL,
    area_id UUID REFERENCES hotel_areas(area_id) ON DELETE SET NULL,
    generic_product_id UUID REFERENCES generic_products(generic_product_id) ON DELETE SET NULL,
    item_number VARCHAR(50),
    item_description TEXT NOT NULL,
    specifications JSONB DEFAULT '{}'::jsonb,
    quantity INTEGER NOT NULL,
    unit_of_measurement VARCHAR(50),
    target_unit_price DECIMAL(15, 2),
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- RFQ Vendors (Which vendors received this RFQ)
CREATE TABLE rfq_vendors (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    rfq_id UUID NOT NULL REFERENCES rfqs(rfq_id) ON DELETE CASCADE,
    vendor_id UUID NOT NULL REFERENCES vendors(vendor_id) ON DELETE CASCADE,
    invited_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    viewed_at TIMESTAMP WITH TIME ZONE,
    response_status VARCHAR(50) DEFAULT 'invited' CHECK (response_status IN ('invited', 'viewed', 'quoted', 'declined', 'no_response')),
    UNIQUE(rfq_id, vendor_id)
);

-- Bill of Quantities (BOQ)
CREATE TABLE boqs (
    boq_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    rfq_id UUID REFERENCES rfqs(rfq_id) ON DELETE CASCADE,
    hotel_id UUID NOT NULL REFERENCES hotels(hotel_id) ON DELETE CASCADE,
    boq_number VARCHAR(100) UNIQUE NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    project_type VARCHAR(100),
    total_estimated_value DECIMAL(15, 2),
    currency VARCHAR(10) DEFAULT 'INR',
    status VARCHAR(50) DEFAULT 'draft' CHECK (status IN ('draft', 'finalized', 'approved', 'in_execution', 'completed', 'cancelled')),
    created_by UUID REFERENCES users(user_id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    metadata JSONB DEFAULT '{}'::jsonb
);

-- BOQ Items
CREATE TABLE boq_items (
    boq_item_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    boq_id UUID NOT NULL REFERENCES boqs(boq_id) ON DELETE CASCADE,
    rfq_item_id UUID REFERENCES rfq_items(rfq_item_id) ON DELETE SET NULL,
    area_id UUID REFERENCES hotel_areas(area_id) ON DELETE SET NULL,
    generic_product_id UUID REFERENCES generic_products(generic_product_id) ON DELETE SET NULL,
    item_number VARCHAR(50),
    item_description TEXT NOT NULL,
    specifications JSONB DEFAULT '{}'::jsonb,
    quantity INTEGER NOT NULL,
    unit_of_measurement VARCHAR(50),
    estimated_unit_rate DECIMAL(15, 2),
    estimated_total DECIMAL(15, 2),
    actual_unit_rate DECIMAL(15, 2),
    actual_total DECIMAL(15, 2),
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Vendor Quotations (Responses to RFQs)
CREATE TABLE quotations (
    quotation_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    rfq_id UUID NOT NULL REFERENCES rfqs(rfq_id) ON DELETE CASCADE,
    vendor_id UUID NOT NULL REFERENCES vendors(vendor_id) ON DELETE CASCADE,
    quotation_number VARCHAR(100) UNIQUE NOT NULL,
    quotation_date DATE NOT NULL DEFAULT CURRENT_DATE,
    valid_until_date DATE NOT NULL,
    total_amount DECIMAL(15, 2) NOT NULL,
    currency VARCHAR(10) DEFAULT 'INR',
    payment_terms TEXT,
    delivery_terms TEXT,
    warranty_terms TEXT,
    notes TEXT,
    status VARCHAR(50) DEFAULT 'submitted' CHECK (status IN ('draft', 'submitted', 'under_review', 'accepted', 'rejected', 'expired')),
    submitted_at TIMESTAMP WITH TIME ZONE,
    reviewed_at TIMESTAMP WITH TIME ZONE,
    reviewed_by UUID REFERENCES users(user_id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    metadata JSONB DEFAULT '{}'::jsonb
);

-- Quotation Items
CREATE TABLE quotation_items (
    quotation_item_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    quotation_id UUID NOT NULL REFERENCES quotations(quotation_id) ON DELETE CASCADE,
    rfq_item_id UUID NOT NULL REFERENCES rfq_items(rfq_item_id) ON DELETE CASCADE,
    product_id UUID REFERENCES products(product_id) ON DELETE SET NULL,
    item_description TEXT NOT NULL,
    brand_name VARCHAR(255),
    model_number VARCHAR(100),
    specifications JSONB DEFAULT '{}'::jsonb,
    quantity INTEGER NOT NULL,
    unit_of_measurement VARCHAR(50),
    unit_price DECIMAL(15, 2) NOT NULL,
    tax_percentage DECIMAL(5, 2) DEFAULT 0,
    discount_percentage DECIMAL(5, 2) DEFAULT 0,
    total_price DECIMAL(15, 2) NOT NULL,
    delivery_time_days INTEGER,
    warranty_period_months INTEGER,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ================================================================
-- 8. PURCHASE ORDER MANAGEMENT
-- ================================================================

-- Purchase Orders
CREATE TABLE purchase_orders (
    po_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    hotel_id UUID NOT NULL REFERENCES hotels(hotel_id) ON DELETE CASCADE,
    vendor_id UUID NOT NULL REFERENCES vendors(vendor_id) ON DELETE CASCADE,
    quotation_id UUID REFERENCES quotations(quotation_id) ON DELETE SET NULL,
    rfq_id UUID REFERENCES rfqs(rfq_id) ON DELETE SET NULL,
    po_number VARCHAR(100) UNIQUE NOT NULL,
    po_date DATE NOT NULL DEFAULT CURRENT_DATE,
    expected_delivery_date DATE,
    total_amount DECIMAL(15, 2) NOT NULL,
    tax_amount DECIMAL(15, 2) DEFAULT 0,
    discount_amount DECIMAL(15, 2) DEFAULT 0,
    net_amount DECIMAL(15, 2) NOT NULL,
    currency VARCHAR(10) DEFAULT 'INR',
    payment_terms TEXT,
    delivery_address TEXT NOT NULL,
    billing_address TEXT NOT NULL,
    terms_and_conditions TEXT,
    status VARCHAR(50) DEFAULT 'draft' CHECK (status IN ('draft', 'issued', 'acknowledged', 'in_progress', 'partially_delivered', 'delivered', 'completed', 'cancelled')),
    issued_by UUID REFERENCES users(user_id) ON DELETE SET NULL,
    approved_by UUID REFERENCES users(user_id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    metadata JSONB DEFAULT '{}'::jsonb
);

-- Purchase Order Items
CREATE TABLE po_items (
    po_item_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    po_id UUID NOT NULL REFERENCES purchase_orders(po_id) ON DELETE CASCADE,
    quotation_item_id UUID REFERENCES quotation_items(quotation_item_id) ON DELETE SET NULL,
    product_id UUID REFERENCES products(product_id) ON DELETE SET NULL,
    item_description TEXT NOT NULL,
    specifications JSONB DEFAULT '{}'::jsonb,
    quantity_ordered INTEGER NOT NULL,
    quantity_delivered INTEGER DEFAULT 0,
    unit_of_measurement VARCHAR(50),
    unit_price DECIMAL(15, 2) NOT NULL,
    tax_percentage DECIMAL(5, 2) DEFAULT 0,
    discount_percentage DECIMAL(5, 2) DEFAULT 0,
    total_price DECIMAL(15, 2) NOT NULL,
    delivery_status VARCHAR(50) DEFAULT 'pending' CHECK (delivery_status IN ('pending', 'partially_delivered', 'delivered', 'cancelled')),
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- PO Deliveries (Track multiple deliveries for one PO)
CREATE TABLE po_deliveries (
    delivery_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    po_id UUID NOT NULL REFERENCES purchase_orders(po_id) ON DELETE CASCADE,
    delivery_date DATE NOT NULL,
    delivery_note_number VARCHAR(100),
    received_by UUID REFERENCES users(user_id) ON DELETE SET NULL,
    delivery_status VARCHAR(50) CHECK (delivery_status IN ('partial', 'complete', 'damaged', 'rejected')),
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- PO Delivery Items
CREATE TABLE po_delivery_items (
    delivery_item_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    delivery_id UUID NOT NULL REFERENCES po_deliveries(delivery_id) ON DELETE CASCADE,
    po_item_id UUID NOT NULL REFERENCES po_items(po_item_id) ON DELETE CASCADE,
    quantity_delivered INTEGER NOT NULL,
    quantity_accepted INTEGER NOT NULL,
    quantity_rejected INTEGER DEFAULT 0,
    rejection_reason TEXT,
    condition VARCHAR(50) CHECK (condition IN ('good', 'damaged', 'defective')),
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Invoices (Deepseek-style invoice management linked to POs)
CREATE TABLE invoices (
    invoice_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    po_id UUID NOT NULL REFERENCES purchase_orders(po_id) ON DELETE CASCADE,
    vendor_id UUID NOT NULL REFERENCES vendors(vendor_id) ON DELETE CASCADE,
    hotel_id UUID NOT NULL REFERENCES hotels(hotel_id) ON DELETE CASCADE,
    invoice_number VARCHAR(100) UNIQUE NOT NULL,
    invoice_date DATE NOT NULL,
    due_date DATE,
    total_amount DECIMAL(15, 2) NOT NULL,
    tax_amount DECIMAL(15, 2),
    status VARCHAR(50) DEFAULT 'pending' CHECK (status IN ('pending', 'partial', 'paid', 'overdue', 'cancelled')),
    payment_method VARCHAR(50),
    paid_amount DECIMAL(15, 2) DEFAULT 0,
    paid_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ================================================================
-- 9. FACILITY/REQUIREMENT SHEETS FOR NEW OPENINGS
-- ================================================================

-- Facility Requirement Sheets (For new hotel openings)
CREATE TABLE facility_sheets (
    sheet_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    hotel_id UUID NOT NULL REFERENCES hotels(hotel_id) ON DELETE CASCADE,
    brand_id UUID REFERENCES hotel_brands(brand_id) ON DELETE SET NULL,
    sheet_number VARCHAR(100) UNIQUE NOT NULL,
    sheet_name VARCHAR(255) NOT NULL,
    project_type VARCHAR(50) CHECK (project_type IN ('new_opening', 'renovation', 'expansion', 'refurbishment')),
    project_phase VARCHAR(50) CHECK (project_phase IN ('planning', 'design', 'pre_opening', 'procurement', 'installation', 'completed')),
    estimated_budget DECIMAL(15, 2),
    currency VARCHAR(10) DEFAULT 'INR',
    target_opening_date DATE,
    
    -- Property Details for Calculations
    total_rooms INTEGER,
    total_suites INTEGER,
    total_kitchens INTEGER,
    total_restaurants INTEGER,
    total_bars INTEGER,
    total_spas INTEGER,
    total_gyms INTEGER,
    total_pools INTEGER,
    banquet_halls INTEGER,
    meeting_rooms INTEGER,
    total_building_area_sqft DECIMAL(15, 2),
    property_details JSONB DEFAULT '{}'::jsonb, -- For additional outlets/areas
    
    status VARCHAR(50) DEFAULT 'draft' CHECK (status IN ('draft', 'in_progress', 'review', 'approved', 'completed')),
    calculation_date TIMESTAMP WITH TIME ZONE,
    calculated_by UUID REFERENCES users(user_id) ON DELETE SET NULL,
    created_by UUID REFERENCES users(user_id) ON DELETE SET NULL,
    approved_by UUID REFERENCES users(user_id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    metadata JSONB DEFAULT '{}'::jsonb
);

-- Facility Sheet Items (Requirements for each area)
CREATE TABLE facility_sheet_items (
    item_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    sheet_id UUID NOT NULL REFERENCES facility_sheets(sheet_id) ON DELETE CASCADE,
    area_id UUID NOT NULL REFERENCES hotel_areas(area_id) ON DELETE CASCADE,
    generic_product_id UUID REFERENCES generic_products(generic_product_id) ON DELETE SET NULL,
    template_id UUID REFERENCES product_quantity_templates(template_id) ON DELETE SET NULL,
    
    item_description TEXT NOT NULL,
    specifications JSONB DEFAULT '{}'::jsonb,
    
    -- Calculation Details
    number_of_outlets INTEGER, -- e.g., 100 rooms, 3 kitchens
    outlet_type VARCHAR(50), -- 'room', 'kitchen', 'restaurant', etc.
    quantity_per_outlet DECIMAL(10, 2), -- e.g., 2 pillows per room
    calculation_formula VARCHAR(255), -- e.g., 'rooms * 2', 'kitchens * 5'
    base_quantity DECIMAL(10, 2), -- Manual override base
    multiplier DECIMAL(10, 2) DEFAULT 1.0, -- Additional multiplier
    
    -- Calculated & Final Quantities
    calculated_quantity DECIMAL(10, 2), -- Auto-calculated: outlets * qty_per_outlet * multiplier
    adjusted_quantity INTEGER, -- Manual adjustment by user
    final_quantity INTEGER NOT NULL, -- Final approved quantity
    
    unit_of_measurement VARCHAR(50),
    estimated_unit_cost DECIMAL(15, 2),
    estimated_total_cost DECIMAL(15, 2),
    
    priority VARCHAR(20) CHECK (priority IN ('essential', 'important', 'optional')),
    is_auto_calculated BOOLEAN DEFAULT false,
    calculation_notes TEXT,
    procurement_status VARCHAR(50) DEFAULT 'pending' CHECK (procurement_status IN ('pending', 'sourcing', 'ordered', 'delivered', 'installed', 'completed')),
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Facility Sheet Area Outlets (Detailed outlet breakdown)
CREATE TABLE facility_sheet_outlets (
    outlet_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    sheet_id UUID NOT NULL REFERENCES facility_sheets(sheet_id) ON DELETE CASCADE,
    area_id UUID NOT NULL REFERENCES hotel_areas(area_id) ON DELETE CASCADE,
    room_type_id UUID REFERENCES room_types(room_type_id) ON DELETE CASCADE, -- For room-based outlets
    outlet_name VARCHAR(255) NOT NULL, -- e.g., 'Standard Rooms', 'Deluxe Suites', 'Main Kitchen'
    outlet_code VARCHAR(50),
    outlet_type VARCHAR(100), -- 'standard_room', 'deluxe_room', 'suite', 'restaurant', 'bar', etc.
    number_of_units INTEGER NOT NULL, -- Quantity of this outlet type
    number_of_beds INTEGER, -- For room types
    bed_type VARCHAR(50), -- 'king', 'queen', 'twin'
    unit_area_sqft DECIMAL(10, 2), -- Area per unit
    total_area_sqft DECIMAL(10, 2), -- Total area for this outlet
    seating_capacity INTEGER, -- For restaurants, bars, banquet
    additional_attributes JSONB DEFAULT '{}'::jsonb, -- Flexible attributes
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ================================================================
-- 10. AI MANAGEMENT
-- ================================================================

-- LLM (Large Language Model) Management
CREATE TABLE llm_models (
    model_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    model_name VARCHAR(255) NOT NULL UNIQUE,
    model_provider VARCHAR(100) NOT NULL, -- OpenAI, Anthropic, Google, etc.
    model_version VARCHAR(50),
    model_type VARCHAR(50) CHECK (model_type IN ('chat', 'completion', 'embedding', 'vision', 'multimodal')),
    api_endpoint TEXT,
    max_tokens INTEGER,
    cost_per_1k_input_tokens DECIMAL(10, 6),
    cost_per_1k_output_tokens DECIMAL(10, 6),
    is_active BOOLEAN DEFAULT true,
    configuration JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- AI Agents
CREATE TABLE ai_agents (
    agent_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id UUID REFERENCES tenants(tenant_id) ON DELETE SET NULL,
    agent_name VARCHAR(255) NOT NULL UNIQUE,
    agent_type VARCHAR(100) NOT NULL, -- product_recommender, price_negotiator, requirement_analyzer, etc.
    description TEXT,
    model_id UUID REFERENCES llm_models(model_id) ON DELETE SET NULL,
    system_prompt TEXT NOT NULL,
    temperature DECIMAL(3, 2) DEFAULT 0.7 CHECK (temperature >= 0 AND temperature <= 2),
    max_tokens INTEGER DEFAULT 1000,
    is_active BOOLEAN DEFAULT true,
    configuration JSONB DEFAULT '{}'::jsonb,
    default_prompt_version INTEGER,
    default_policy_version INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- AI Tools/Functions that agents can use
CREATE TABLE ai_tools (
    tool_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id UUID REFERENCES tenants(tenant_id) ON DELETE SET NULL,
    tool_name VARCHAR(255) NOT NULL UNIQUE,
    tool_type VARCHAR(100) NOT NULL, -- search_products, compare_vendors, calculate_cost, etc.
    description TEXT,
    function_definition JSONB NOT NULL, -- OpenAI function calling format
    implementation_endpoint TEXT,
    required_scopes TEXT[],
    data_access_level VARCHAR(50), -- read_only, read_write, pii_access, etc.
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Agent-Tool Mapping (Which tools can which agent use)
CREATE TABLE agent_tools (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    agent_id UUID NOT NULL REFERENCES ai_agents(agent_id) ON DELETE CASCADE,
    tool_id UUID NOT NULL REFERENCES ai_tools(tool_id) ON DELETE CASCADE,
    is_required BOOLEAN DEFAULT false,
    execution_priority INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(agent_id, tool_id)
);

-- AI Prompt library with versioning
CREATE TABLE ai_prompts (
    prompt_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    agent_id UUID REFERENCES ai_agents(agent_id) ON DELETE SET NULL,
    name VARCHAR(255) NOT NULL,
    version INTEGER NOT NULL,
    content TEXT NOT NULL,
    purpose VARCHAR(100), -- system, tool_calling, style, etc.
    is_active BOOLEAN DEFAULT true,
    created_by UUID REFERENCES users(user_id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    metadata JSONB DEFAULT '{}'::jsonb,
    UNIQUE(agent_id, name, version)
);

-- AI safety / behavior policies
CREATE TABLE ai_policies (
    policy_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    policy_type VARCHAR(50) NOT NULL, -- safety, privacy, tone, compliance
    version INTEGER NOT NULL,
    rules JSONB NOT NULL,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    metadata JSONB DEFAULT '{}'::jsonb,
    UNIQUE(name, version)
);

-- AI Chat Conversations
CREATE TABLE ai_conversations (
    conversation_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id UUID REFERENCES tenants(tenant_id) ON DELETE SET NULL,
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    agent_id UUID NOT NULL REFERENCES ai_agents(agent_id) ON DELETE CASCADE,
    conversation_title VARCHAR(255),
    context_type VARCHAR(50), -- enquiry, rfq, product_search, support, etc.
    context_reference_id UUID, -- Reference to enquiry_id, rfq_id, etc.
    status VARCHAR(50) DEFAULT 'active' CHECK (status IN ('active', 'paused', 'completed', 'abandoned')),
    started_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    last_message_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    ended_at TIMESTAMP WITH TIME ZONE,
    retention_policy VARCHAR(50), -- default, long_term, short_term, none
    delete_after TIMESTAMP WITH TIME ZONE,
    metadata JSONB DEFAULT '{}'::jsonb
);

-- AI Chat Messages
CREATE TABLE ai_messages (
    message_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    conversation_id UUID NOT NULL REFERENCES ai_conversations(conversation_id) ON DELETE CASCADE,
    role VARCHAR(50) NOT NULL CHECK (role IN ('user', 'assistant', 'system', 'function')),
    content TEXT NOT NULL,
    tool_calls JSONB, -- Function calls made by the agent
    tool_results JSONB, -- Results from function calls
    tokens_used INTEGER,
    cost DECIMAL(10, 6),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- AI Feedback/Learning (User feedback on AI responses)
CREATE TABLE ai_feedback (
    feedback_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    message_id UUID REFERENCES ai_messages(message_id) ON DELETE CASCADE,
    conversation_id UUID REFERENCES ai_conversations(conversation_id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(user_id) ON DELETE CASCADE,
    feedback_type VARCHAR(50) CHECK (feedback_type IN ('helpful', 'not_helpful', 'incorrect', 'accurate', 'custom')),
    rating INTEGER CHECK (rating >= 1 AND rating <= 5),
    comment TEXT,
    correction_suggestion TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- AI Performance Metrics
CREATE TABLE ai_metrics (
    metric_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    agent_id UUID REFERENCES ai_agents(agent_id) ON DELETE CASCADE,
    conversation_id UUID REFERENCES ai_conversations(conversation_id) ON DELETE CASCADE,
    metric_type VARCHAR(100) NOT NULL, -- response_time, accuracy, satisfaction, conversion, etc.
    metric_value DECIMAL(15, 4),
    metric_unit VARCHAR(50),
    recorded_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    metadata JSONB DEFAULT '{}'::jsonb
);

-- AI evaluation runs for regression testing
CREATE TABLE ai_eval_runs (
    run_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    agent_id UUID REFERENCES ai_agents(agent_id) ON DELETE SET NULL,
    model_id UUID REFERENCES llm_models(model_id) ON DELETE SET NULL,
    dataset_name VARCHAR(255),
    eval_type VARCHAR(100), -- offline, shadow, canary, etc.
    status VARCHAR(50) DEFAULT 'pending' CHECK (status IN ('pending', 'running', 'completed', 'failed', 'cancelled')),
    started_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP WITH TIME ZONE,
    aggregate_metrics JSONB DEFAULT '{}'::jsonb
);

CREATE TABLE ai_eval_samples (
    sample_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    run_id UUID NOT NULL REFERENCES ai_eval_runs(run_id) ON DELETE CASCADE,
    conversation_id UUID REFERENCES ai_conversations(conversation_id) ON DELETE SET NULL,
    input_text TEXT NOT NULL,
    expected_output TEXT,
    actual_output TEXT,
    score DECIMAL(10, 4),
    metrics JSONB DEFAULT '{}'::jsonb
);

-- ================================================================
-- 11. SUPPORT & TICKETING SYSTEM
-- ================================================================

-- Support Tickets
CREATE TABLE support_tickets (
    ticket_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    ticket_number VARCHAR(100) UNIQUE NOT NULL,
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    vendor_id UUID REFERENCES vendors(vendor_id) ON DELETE SET NULL,
    hotel_id UUID REFERENCES hotels(hotel_id) ON DELETE SET NULL,
    category VARCHAR(100) NOT NULL, -- product_issue, delivery_issue, payment, technical, etc.
    subject VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    priority VARCHAR(20) CHECK (priority IN ('low', 'medium', 'high', 'urgent')),
    status VARCHAR(50) DEFAULT 'open' CHECK (status IN ('open', 'in_progress', 'waiting_response', 'resolved', 'closed', 'cancelled')),
    assigned_to UUID REFERENCES users(user_id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    resolved_at TIMESTAMP WITH TIME ZONE,
    closed_at TIMESTAMP WITH TIME ZONE
);

-- Support Ticket Messages
CREATE TABLE support_messages (
    message_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    ticket_id UUID NOT NULL REFERENCES support_tickets(ticket_id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    message_text TEXT NOT NULL,
    is_internal_note BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Support Attachments
CREATE TABLE support_attachments (
    attachment_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    ticket_id UUID REFERENCES support_tickets(ticket_id) ON DELETE CASCADE,
    message_id UUID REFERENCES support_messages(message_id) ON DELETE CASCADE,
    file_name VARCHAR(255) NOT NULL,
    file_url TEXT NOT NULL,
    file_size_bytes BIGINT,
    file_type VARCHAR(100),
    uploaded_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ================================================================
-- 12. NOTIFICATIONS SYSTEM
-- ================================================================

-- Notifications
CREATE TABLE notifications (
    notification_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    notification_type VARCHAR(100) NOT NULL, -- rfq_received, quotation_submitted, po_issued, etc.
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    reference_type VARCHAR(50), -- rfq, po, enquiry, etc.
    reference_id UUID,
    priority VARCHAR(20) CHECK (priority IN ('low', 'medium', 'high')),
    is_read BOOLEAN DEFAULT false,
    read_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ================================================================
-- 13. CHAT CONVERSATIONS & MESSAGES
-- ================================================================

-- Chat Conversations - High level threads between a user and Nexus Buddy
CREATE TABLE chat_conversations (
    conversation_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    title VARCHAR(255),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    last_message_at TIMESTAMP WITH TIME ZONE
);

-- Chat Messages - Individual turns in a conversation
CREATE TABLE chat_messages (
    message_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    conversation_id UUID NOT NULL REFERENCES chat_conversations(conversation_id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(user_id) ON DELETE SET NULL,
    role VARCHAR(20) NOT NULL CHECK (role IN ('user', 'assistant', 'system')),
    content TEXT NOT NULL,
    metadata JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);


-- ================================================================
-- 12A. API ACCESS, QUOTAS & SCOPES
-- ================================================================

CREATE TABLE api_clients (
    client_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id UUID REFERENCES tenants(tenant_id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    api_key_hash VARCHAR(255) NOT NULL,
    scopes TEXT[],
    status VARCHAR(50) DEFAULT 'active' CHECK (status IN ('active', 'suspended', 'revoked')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    last_used_at TIMESTAMP WITH TIME ZONE
);

CREATE TABLE api_usage (
    usage_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    client_id UUID NOT NULL REFERENCES api_clients(client_id) ON DELETE CASCADE,
    period_start TIMESTAMP WITH TIME ZONE NOT NULL,
    period_end TIMESTAMP WITH TIME ZONE NOT NULL,
    requests_count BIGINT DEFAULT 0,
    tokens_in BIGINT DEFAULT 0,
    tokens_out BIGINT DEFAULT 0,
    cost DECIMAL(15, 6) DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE rate_limits (
    limit_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    client_id UUID REFERENCES api_clients(client_id) ON DELETE CASCADE,
    tenant_id UUID REFERENCES tenants(tenant_id) ON DELETE CASCADE,
    window_seconds INTEGER NOT NULL,
    max_requests BIGINT,
    max_tokens BIGINT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- User-level scopes for tools and APIs
CREATE TABLE user_scopes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    tenant_id UUID REFERENCES tenants(tenant_id) ON DELETE CASCADE,
    scope VARCHAR(150) NOT NULL,
    granted_by UUID REFERENCES users(user_id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ================================================================
-- 13. AUDIT LOGS & ACTIVITY TRACKING
-- ================================================================

-- System Activity Logs
CREATE TABLE activity_logs (
    log_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(user_id) ON DELETE SET NULL,
    action_type VARCHAR(100) NOT NULL, -- CREATE, UPDATE, DELETE, LOGIN, etc.
    entity_type VARCHAR(100) NOT NULL, -- vendor, product, rfq, po, etc.
    entity_id UUID,
    description TEXT,
    ip_address INET,
    user_agent TEXT,
    request_data JSONB,
    response_data JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Background job runs (for ETL, syncs, scheduled tasks)
CREATE TABLE job_runs (
    job_run_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    job_name VARCHAR(255) NOT NULL,
    status VARCHAR(50) NOT NULL CHECK (status IN ('queued', 'running', 'succeeded', 'failed', 'cancelled')),
    started_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    finished_at TIMESTAMP WITH TIME ZONE,
    attempts INTEGER DEFAULT 1,
    last_error TEXT,
    metadata JSONB DEFAULT '{}'::jsonb
);

-- External integration events (webhooks, ERP sync, etc.)
CREATE TABLE integration_events (
    event_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    source_system VARCHAR(100),
    event_type VARCHAR(100),
    related_entity_type VARCHAR(100),
    related_entity_id UUID,
    payload JSONB,
    status VARCHAR(50) DEFAULT 'pending' CHECK (status IN ('pending', 'processed', 'failed')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    processed_at TIMESTAMP WITH TIME ZONE,
    error_message TEXT
);

-- Data Change Audit Trail
CREATE TABLE audit_trail (
    audit_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    table_name VARCHAR(100) NOT NULL,
    record_id UUID NOT NULL,
    operation VARCHAR(20) NOT NULL CHECK (operation IN ('INSERT', 'UPDATE', 'DELETE')),
    old_values JSONB,
    new_values JSONB,
    changed_by UUID REFERENCES users(user_id) ON DELETE SET NULL,
    changed_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Data subject access / deletion requests (privacy & compliance)
CREATE TABLE data_subject_requests (
    request_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id UUID REFERENCES tenants(tenant_id) ON DELETE SET NULL,
    user_id UUID REFERENCES users(user_id) ON DELETE SET NULL,
    request_type VARCHAR(50) NOT NULL CHECK (request_type IN ('export', 'delete', 'rectify')),
    status VARCHAR(50) DEFAULT 'pending' CHECK (status IN ('pending', 'in_progress', 'completed', 'rejected')),
    submitted_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    processed_at TIMESTAMP WITH TIME ZONE,
    details JSONB DEFAULT '{}'::jsonb
);

-- ================================================================
-- 14. REVIEWS & RATINGS
-- ================================================================

-- Product Reviews
CREATE TABLE product_reviews (
    review_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    product_id UUID NOT NULL REFERENCES products(product_id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    hotel_id UUID REFERENCES hotels(hotel_id) ON DELETE SET NULL,
    rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
    review_title VARCHAR(255),
    review_text TEXT,
    pros TEXT,
    cons TEXT,
    is_verified_purchase BOOLEAN DEFAULT false,
    is_approved BOOLEAN DEFAULT false,
    helpful_count INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Vendor Reviews
CREATE TABLE vendor_reviews (
    review_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    vendor_id UUID NOT NULL REFERENCES vendors(vendor_id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    hotel_id UUID REFERENCES hotels(hotel_id) ON DELETE SET NULL,
    po_id UUID REFERENCES purchase_orders(po_id) ON DELETE SET NULL,
    rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
    product_quality_rating INTEGER CHECK (product_quality_rating >= 1 AND product_quality_rating <= 5),
    delivery_rating INTEGER CHECK (delivery_rating >= 1 AND delivery_rating <= 5),
    service_rating INTEGER CHECK (service_rating >= 1 AND service_rating <= 5),
    review_title VARCHAR(255),
    review_text TEXT,
    is_verified_purchase BOOLEAN DEFAULT false,
    is_approved BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ================================================================
-- 14A. KNOWLEDGE SOURCES & RAG METADATA
-- ================================================================

-- Knowledge sources used for retrieval-augmented generation
CREATE TABLE knowledge_sources (
    source_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id UUID REFERENCES tenants(tenant_id) ON DELETE SET NULL,
    name VARCHAR(255) NOT NULL,
    source_type VARCHAR(50) NOT NULL, -- file, wiki, db, web, etc.
    uri TEXT NOT NULL,
    access_scope VARCHAR(50), -- public, tenant, private
    description TEXT,
    is_active BOOLEAN DEFAULT true,
    last_synced_at TIMESTAMP WITH TIME ZONE,
    metadata JSONB DEFAULT '{}'::jsonb
);

-- Link conversations to knowledge sources they used
CREATE TABLE conversation_knowledge_links (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    conversation_id UUID NOT NULL REFERENCES ai_conversations(conversation_id) ON DELETE CASCADE,
    source_id UUID NOT NULL REFERENCES knowledge_sources(source_id) ON DELETE CASCADE,
    usage_metadata JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(conversation_id, source_id)
);

-- ================================================================
-- 15. REPORTS & ANALYTICS
-- ================================================================

-- Saved Reports/Dashboards
CREATE TABLE saved_reports (
    report_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    report_name VARCHAR(255) NOT NULL,
    report_type VARCHAR(100) NOT NULL, -- sales, procurement, inventory, vendor_performance, etc.
    filters JSONB DEFAULT '{}'::jsonb,
    chart_config JSONB DEFAULT '{}'::jsonb,
    is_shared BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Vendor performance metrics (Deepseek-style periodic KPIs)
CREATE TABLE vendor_performance (
    performance_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    vendor_id UUID NOT NULL REFERENCES vendors(vendor_id) ON DELETE CASCADE,
    period_date DATE NOT NULL,
    total_orders INTEGER DEFAULT 0,
    total_order_value DECIMAL(15, 2) DEFAULT 0,
    average_response_time_hours DECIMAL(5, 2),
    on_time_delivery_rate DECIMAL(5, 2),
    quality_rating DECIMAL(3, 2),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (vendor_id, period_date)
);

-- Hotel procurement analytics (spend and savings by period)
CREATE TABLE hotel_procurement_analytics (
    analytics_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    hotel_id UUID NOT NULL REFERENCES hotels(hotel_id) ON DELETE CASCADE,
    period_month DATE NOT NULL,
    total_spent DECIMAL(15, 2) DEFAULT 0,
    total_orders INTEGER DEFAULT 0,
    top_category VARCHAR(100),
    top_vendor_id UUID REFERENCES vendors(vendor_id) ON DELETE SET NULL,
    savings_amount DECIMAL(15, 2) DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (hotel_id, period_month)
);

-- Report Schedules (Automated report generation)
CREATE TABLE report_schedules (
    schedule_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    report_id UUID NOT NULL REFERENCES saved_reports(report_id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    frequency VARCHAR(50) CHECK (frequency IN ('daily', 'weekly', 'monthly', 'quarterly')),
    schedule_time TIME,
    schedule_day_of_week INTEGER, -- 0-6 for Sunday-Saturday
    schedule_day_of_month INTEGER, -- 1-31
    email_recipients TEXT[], -- Array of email addresses
    is_active BOOLEAN DEFAULT true,
    last_run_at TIMESTAMP WITH TIME ZONE,
    next_run_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ================================================================
-- 16. SYSTEM CONFIGURATION
-- ================================================================

-- System Settings (Application-wide configuration)
CREATE TABLE system_settings (
    setting_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    setting_key VARCHAR(100) UNIQUE NOT NULL,
    setting_value TEXT,
    setting_type VARCHAR(50) CHECK (setting_type IN ('string', 'number', 'boolean', 'json')),
    description TEXT,
    is_public BOOLEAN DEFAULT false, -- Can be accessed by frontend
    updated_by UUID REFERENCES users(user_id) ON DELETE SET NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Feature flags for gradual rollout
CREATE TABLE feature_flags (
    flag_key VARCHAR(100) PRIMARY KEY,
    description TEXT,
    default_state BOOLEAN DEFAULT false,
    rollout_strategy JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE feature_flag_overrides (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    flag_key VARCHAR(100) REFERENCES feature_flags(flag_key) ON DELETE CASCADE,
    tenant_id UUID REFERENCES tenants(tenant_id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(user_id) ON DELETE CASCADE,
    state BOOLEAN NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(flag_key, tenant_id, user_id)
);

-- Email Templates
CREATE TABLE email_templates (
    template_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    template_name VARCHAR(100) UNIQUE NOT NULL,
    template_type VARCHAR(100) NOT NULL, -- rfq_notification, po_confirmation, etc.
    subject VARCHAR(255) NOT NULL,
    body_html TEXT NOT NULL,
    body_text TEXT,
    variables JSONB DEFAULT '{}'::jsonb, -- List of variables that can be used
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ================================================================
-- INDEXES FOR PERFORMANCE OPTIMIZATION
-- ================================================================

-- Users table indexes
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_user_type ON users(user_type);
CREATE INDEX idx_users_created_at ON users(created_at DESC);

-- Vendors table indexes
CREATE INDEX idx_vendors_user_id ON vendors(user_id);
CREATE INDEX idx_vendors_company_name ON vendors(company_name);
CREATE INDEX idx_vendors_is_verified ON vendors(is_verified);
CREATE INDEX idx_vendors_rating ON vendors(rating DESC);

-- Hotels table indexes
CREATE INDEX idx_hotels_user_id ON hotels(user_id);
CREATE INDEX idx_hotels_chain_id ON hotels(chain_id);
CREATE INDEX idx_hotels_brand_id ON hotels(brand_id);
CREATE INDEX idx_hotels_city ON hotels(city);
CREATE INDEX idx_hotels_status ON hotels(status);

-- Products table indexes
CREATE INDEX idx_products_vendor_id ON products(vendor_id);
CREATE INDEX idx_products_generic_product_id ON products(generic_product_id);
CREATE INDEX idx_products_category_id ON products(category_id);
CREATE INDEX idx_products_product_name ON products USING gin(product_name gin_trgm_ops);
CREATE INDEX idx_products_is_available ON products(is_available);
CREATE INDEX idx_products_rating ON products(rating DESC);

-- Generic products indexes
CREATE INDEX idx_generic_products_category_id ON generic_products(category_id);
CREATE INDEX idx_generic_products_product_name ON generic_products USING gin(product_name gin_trgm_ops);

-- Deepseek-style vendor indexes
CREATE INDEX IF NOT EXISTS idx_vendors_country ON vendors(country);
CREATE INDEX IF NOT EXISTS idx_vendors_approval_status ON vendors(approval_status);

-- Enquiries indexes
CREATE INDEX idx_enquiries_hotel_id ON enquiries(hotel_id);
CREATE INDEX idx_enquiries_status ON enquiries(status);
CREATE INDEX idx_enquiries_created_at ON enquiries(created_at DESC);

-- RFQs indexes
CREATE INDEX idx_rfqs_hotel_id ON rfqs(hotel_id);
CREATE INDEX idx_rfqs_enquiry_id ON rfqs(enquiry_id);
CREATE INDEX idx_rfqs_status ON rfqs(status);
CREATE INDEX idx_rfqs_submission_deadline ON rfqs(submission_deadline);

-- Quotations indexes
CREATE INDEX idx_quotations_rfq_id ON quotations(rfq_id);
CREATE INDEX idx_quotations_vendor_id ON quotations(vendor_id);
CREATE INDEX idx_quotations_status ON quotations(status);
CREATE INDEX idx_quotations_quotation_date ON quotations(quotation_date DESC);

-- Purchase Orders indexes
CREATE INDEX idx_purchase_orders_hotel_id ON purchase_orders(hotel_id);
CREATE INDEX idx_purchase_orders_vendor_id ON purchase_orders(vendor_id);
CREATE INDEX idx_purchase_orders_status ON purchase_orders(status);
CREATE INDEX idx_purchase_orders_po_date ON purchase_orders(po_date DESC);

-- Inventory indexes
CREATE INDEX idx_hotel_inventory_hotel_id ON hotel_inventory(hotel_id);
CREATE INDEX idx_hotel_inventory_area_id ON hotel_inventory(area_id);
CREATE INDEX idx_hotel_inventory_product_id ON hotel_inventory(product_id);

-- AI Conversations indexes
CREATE INDEX idx_ai_conversations_user_id ON ai_conversations(user_id);
CREATE INDEX idx_ai_conversations_agent_id ON ai_conversations(agent_id);
CREATE INDEX idx_ai_conversations_status ON ai_conversations(status);
CREATE INDEX idx_ai_conversations_started_at ON ai_conversations(started_at DESC);

-- AI Messages indexes
CREATE INDEX idx_ai_messages_conversation_id ON ai_messages(conversation_id);
CREATE INDEX idx_ai_messages_created_at ON ai_messages(created_at DESC);

-- Support Tickets indexes
CREATE INDEX idx_support_tickets_user_id ON support_tickets(user_id);
CREATE INDEX idx_support_tickets_status ON support_tickets(status);
CREATE INDEX idx_support_tickets_priority ON support_tickets(priority);
CREATE INDEX idx_support_tickets_created_at ON support_tickets(created_at DESC);

-- Notifications indexes
CREATE INDEX idx_notifications_user_id ON notifications(user_id);
CREATE INDEX idx_notifications_is_read ON notifications(is_read);
CREATE INDEX idx_notifications_created_at ON notifications(created_at DESC);

-- Facility sheets indexes
CREATE INDEX idx_facility_sheets_hotel_id ON facility_sheets(hotel_id);
CREATE INDEX idx_facility_sheets_brand_id ON facility_sheets(brand_id);
CREATE INDEX idx_facility_sheets_status ON facility_sheets(status);
CREATE INDEX idx_facility_sheet_items_sheet_id ON facility_sheet_items(sheet_id);
CREATE INDEX idx_facility_sheet_items_area_id ON facility_sheet_items(area_id);
CREATE INDEX idx_facility_sheet_outlets_sheet_id ON facility_sheet_outlets(sheet_id);
CREATE INDEX idx_product_quantity_templates_area ON product_quantity_templates(area_id);
CREATE INDEX idx_product_quantity_templates_brand ON product_quantity_templates(brand_id);
CREATE INDEX idx_product_quantity_templates_room_type ON product_quantity_templates(room_type_id);

-- Room types and PAR level indexes
CREATE INDEX idx_room_types_code ON room_types(room_type_code);
CREATE INDEX idx_room_types_category ON room_types(category);
CREATE INDEX idx_hotel_room_inventory_hotel ON hotel_room_inventory(hotel_id);
CREATE INDEX idx_hotel_room_inventory_room_type ON hotel_room_inventory(room_type_id);
CREATE INDEX idx_par_levels_hotel ON par_levels(hotel_id);
CREATE INDEX idx_par_levels_generic_product ON par_levels(generic_product_id);
CREATE INDEX idx_par_levels_room_type ON par_levels(room_type_id);

-- Laundry tracking indexes
CREATE INDEX idx_laundry_tracking_hotel ON laundry_tracking(hotel_id);
CREATE INDEX idx_laundry_tracking_batch ON laundry_tracking(batch_number);
CREATE INDEX idx_laundry_tracking_status ON laundry_tracking(status);
CREATE INDEX idx_laundry_tracking_items_laundry ON laundry_tracking_items(laundry_id);

-- Activity logs indexes
CREATE INDEX idx_activity_logs_user_id ON activity_logs(user_id);
CREATE INDEX idx_activity_logs_entity_type ON activity_logs(entity_type);
CREATE INDEX idx_activity_logs_created_at ON activity_logs(created_at DESC);

-- ================================================================
-- TRIGGERS FOR AUTOMATIC TIMESTAMP UPDATES
-- ================================================================

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Apply trigger to relevant tables
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_vendors_updated_at BEFORE UPDATE ON vendors
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_hotels_updated_at BEFORE UPDATE ON hotels
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_products_updated_at BEFORE UPDATE ON products
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_generic_products_updated_at BEFORE UPDATE ON generic_products
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_enquiries_updated_at BEFORE UPDATE ON enquiries
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_rfqs_updated_at BEFORE UPDATE ON rfqs
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_quotations_updated_at BEFORE UPDATE ON quotations
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_purchase_orders_updated_at BEFORE UPDATE ON purchase_orders
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_hotel_inventory_updated_at BEFORE UPDATE ON hotel_inventory
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_facility_sheets_updated_at BEFORE UPDATE ON facility_sheets
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_facility_sheet_items_updated_at BEFORE UPDATE ON facility_sheet_items
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_product_quantity_templates_updated_at BEFORE UPDATE ON product_quantity_templates
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_room_types_updated_at BEFORE UPDATE ON room_types
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_hotel_room_inventory_updated_at BEFORE UPDATE ON hotel_room_inventory
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_par_levels_updated_at BEFORE UPDATE ON par_levels
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_laundry_tracking_updated_at BEFORE UPDATE ON laundry_tracking
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ================================================================
-- VIEWS FOR COMMON QUERIES
-- ================================================================

-- View: Complete Vendor Information
CREATE VIEW v_vendor_complete AS
SELECT 
    v.*,
    u.email,
    u.phone_number AS user_phone,
    u.is_active AS user_active,
    COUNT(DISTINCT p.product_id) AS total_products,
    COUNT(DISTINCT q.quotation_id) AS total_quotations,
    COUNT(DISTINCT po.po_id) AS total_pos
FROM vendors v
JOIN users u ON v.user_id = u.user_id
LEFT JOIN products p ON v.vendor_id = p.vendor_id
LEFT JOIN quotations q ON v.vendor_id = q.vendor_id
LEFT JOIN purchase_orders po ON v.vendor_id = po.vendor_id
GROUP BY v.vendor_id, u.user_id;

-- View: Complete Hotel Information
CREATE VIEW v_hotel_complete AS
SELECT 
    h.*,
    hc.chain_name,
    hb.brand_name,
    u.email AS user_email,
    u.full_name AS contact_name,
    COUNT(DISTINCT ham.area_id) AS total_areas,
    COUNT(DISTINCT hi.inventory_id) AS total_inventory_items
FROM hotels h
LEFT JOIN hotel_chains hc ON h.chain_id = hc.chain_id
LEFT JOIN hotel_brands hb ON h.brand_id = hb.brand_id
JOIN users u ON h.user_id = u.user_id
LEFT JOIN hotel_area_mapping ham ON h.hotel_id = ham.hotel_id
LEFT JOIN hotel_inventory hi ON h.hotel_id = hi.hotel_id
GROUP BY h.hotel_id, hc.chain_name, hb.brand_name, u.email, u.full_name;

-- View: Product with Vendor Information
CREATE VIEW v_product_details AS
SELECT 
    p.*,
    v.company_name AS vendor_name,
    v.rating AS vendor_rating,
    gp.product_name AS generic_product_name,
    pc.category_name,
    COUNT(DISTINCT pi.image_id) AS image_count
FROM products p
JOIN vendors v ON p.vendor_id = v.vendor_id
LEFT JOIN generic_products gp ON p.generic_product_id = gp.generic_product_id
LEFT JOIN product_categories pc ON p.category_id = pc.category_id
LEFT JOIN product_images pi ON p.product_id = pi.product_id
GROUP BY p.product_id, v.company_name, v.rating, gp.product_name, pc.category_name;

-- View: RFQ Summary
CREATE VIEW v_rfq_summary AS
SELECT 
    r.*,
    h.hotel_name,
    COUNT(DISTINCT ri.rfq_item_id) AS total_items,
    COUNT(DISTINCT rv.vendor_id) AS vendors_invited,
    COUNT(DISTINCT q.quotation_id) AS quotations_received
FROM rfqs r
JOIN hotels h ON r.hotel_id = h.hotel_id
LEFT JOIN rfq_items ri ON r.rfq_id = ri.rfq_id
LEFT JOIN rfq_vendors rv ON r.rfq_id = rv.rfq_id
LEFT JOIN quotations q ON r.rfq_id = q.rfq_id
GROUP BY r.rfq_id, h.hotel_name;

-- View: Purchase Order Summary
CREATE VIEW v_po_summary AS
SELECT 
    po.*,
    h.hotel_name,
    v.company_name AS vendor_name,
    COUNT(DISTINCT poi.po_item_id) AS total_items,
    SUM(poi.quantity_ordered) AS total_quantity_ordered,
    SUM(poi.quantity_delivered) AS total_quantity_delivered
FROM purchase_orders po
JOIN hotels h ON po.hotel_id = h.hotel_id
JOIN vendors v ON po.vendor_id = v.vendor_id
LEFT JOIN po_items poi ON po.po_id = poi.po_id
GROUP BY po.po_id, h.hotel_name, v.company_name;

-- Deepseek-style vendor dashboard view
CREATE VIEW vendor_dashboard_view AS
SELECT 
    v.vendor_id,
    v.company_name,
    v.rating,
    COUNT(DISTINCT p.product_id) AS total_products,
    COUNT(DISTINCT po.po_id) AS total_orders,
    COALESCE(SUM(po.total_amount), 0) AS total_revenue
FROM vendors v
LEFT JOIN products p ON v.vendor_id = p.vendor_id AND p.is_available = true
LEFT JOIN purchase_orders po ON v.vendor_id = po.vendor_id AND po.status IN ('delivered', 'completed')
GROUP BY v.vendor_id, v.company_name, v.rating;

-- Deepseek-style hotel procurement overview
CREATE VIEW hotel_procurement_view AS
SELECT 
    h.hotel_id,
    h.hotel_name,
    hb.brand_name,
    COUNT(DISTINCT po.po_id) AS total_purchase_orders,
    COALESCE(SUM(po.total_amount), 0) AS total_spent,
    COUNT(DISTINCT v.vendor_id) AS vendors_used,
    MAX(po.created_at) AS last_order_date
FROM hotels h
LEFT JOIN hotel_brands hb ON h.brand_id = hb.brand_id
LEFT JOIN purchase_orders po ON h.hotel_id = po.hotel_id
LEFT JOIN vendors v ON po.vendor_id = v.vendor_id
GROUP BY h.hotel_id, h.hotel_name, hb.brand_name;

-- ================================================================
-- SAMPLE DATA FOR TESTING (Optional - Comment out for production)
-- ================================================================

-- Insert sample hotel chains
INSERT INTO hotel_chains (chain_name, chain_code, description) VALUES
('Taj Hotels', 'TAJ', 'Indian Hotels Company Limited'),
('Marriott International', 'MARRIOTT', 'Global hospitality company'),
('Hilton Hotels', 'HILTON', 'American multinational hospitality company'),
('IHG Hotels & Resorts', 'IHG', 'InterContinental Hotels Group'),
('Hyatt Hotels', 'HYATT', 'American multinational hospitality company');

-- Insert sample product categories
INSERT INTO product_categories (category_name, category_code, level) VALUES
('Furniture', 'FURN', 1),
('Bed & Bath Linen', 'LINEN', 1),
('Kitchen Equipment', 'KITCHEN', 1),
('Electrical Equipment', 'ELEC', 1),
('Decorative Items', 'DECOR', 1),
('Bathroom Fixtures', 'BATHROOM', 1),
('Guest Amenities', 'AMENITIES', 1),
('Cleaning Supplies', 'CLEANING', 1);

-- Insert sub-categories
INSERT INTO product_categories (parent_category_id, category_name, category_code, level) 
SELECT category_id, 'Beds', 'BED', 2 FROM product_categories WHERE category_code = 'FURN';

INSERT INTO product_categories (parent_category_id, category_name, category_code, level) 
SELECT category_id, 'Wardrobes', 'WARDROBE', 2 FROM product_categories WHERE category_code = 'FURN';

INSERT INTO product_categories (parent_category_id, category_name, category_code, level) 
SELECT category_id, 'Bed Sheets', 'BEDSHEET', 2 FROM product_categories WHERE category_code = 'LINEN';

INSERT INTO product_categories (parent_category_id, category_name, category_code, level) 
SELECT category_id, 'Towels', 'TOWEL', 2 FROM product_categories WHERE category_code = 'LINEN';

-- ================================================================
-- SAMPLE PRODUCT QUANTITY TEMPLATES BY ROOM TYPE
-- ================================================================

-- King Room Templates (4 pillows for king bed)
INSERT INTO product_quantity_templates (generic_product_id, room_type_id, quantity_per_unit, unit_type, calculation_formula, notes)
SELECT 
    gp.generic_product_id,
    rt.room_type_id,
    4.0, -- 4 pillows for king bed
    'per_room',
    'rooms * 4',
    'King bed standard: 4 pillows'
FROM generic_products gp
CROSS JOIN room_types rt
WHERE gp.product_name LIKE '%Pillow%' 
AND rt.bed_type = 'king'
LIMIT 1;

-- Queen Room Templates (2 pillows for queen bed)
INSERT INTO product_quantity_templates (generic_product_id, room_type_id, quantity_per_unit, unit_type, calculation_formula, notes)
SELECT 
    gp.generic_product_id,
    rt.room_type_id,
    2.0, -- 2 pillows for queen bed
    'per_room',
    'rooms * 2',
    'Queen bed standard: 2 pillows'
FROM generic_products gp
CROSS JOIN room_types rt
WHERE gp.product_name LIKE '%Pillow%' 
AND rt.bed_type = 'queen'
LIMIT 1;

-- Twin Room Templates (4 pillows for 2 twin beds)
INSERT INTO product_quantity_templates (generic_product_id, room_type_id, quantity_per_unit, unit_type, calculation_formula, notes)
SELECT 
    gp.generic_product_id,
    rt.room_type_id,
    4.0, -- 4 pillows (2 per twin bed)
    'per_room',
    'rooms * 4',
    'Twin beds standard: 2 pillows per bed × 2 beds'
FROM generic_products gp
CROSS JOIN room_types rt
WHERE gp.product_name LIKE '%Pillow%' 
AND rt.bed_type = 'twin'
LIMIT 1;

-- Towel Templates (4 towels per room)
INSERT INTO product_quantity_templates (generic_product_id, area_id, quantity_per_unit, unit_type, calculation_formula, notes)
SELECT 
    gp.generic_product_id,
    ha.area_id,
    4.0, -- 4 towels per room
    'per_room',
    'rooms * 4',
    'Standard: 2 bath towels + 2 hand towels per room'
FROM generic_products gp
CROSS JOIN hotel_areas ha
WHERE gp.product_name LIKE '%Towel%' 
AND ha.area_code = 'GUEST_ROOM'
LIMIT 1;

-- Bed Sheet Templates (PAR level 3)
INSERT INTO product_quantity_templates (generic_product_id, area_id, quantity_per_unit, unit_type, calculation_formula, notes)
SELECT 
    gp.generic_product_id,
    ha.area_id,
    3.0, -- PAR 3: 1 on bed + 1 in laundry + 1 backup
    'per_room',
    'rooms * 3',
    'PAR Level 3: 1 on bed, 1 in laundry, 1 backup'
FROM generic_products gp
CROSS JOIN hotel_areas ha
WHERE gp.product_name LIKE '%Bed Sheet%' 
AND ha.area_code = 'GUEST_ROOM'
LIMIT 1;

-- ================================================================
-- SAMPLE PAR LEVELS (Industry Standard: PAR 3 for linen)
-- ================================================================

-- Sample PAR Level for Bed Sheets (PAR 3 standard)
COMMENT ON TABLE par_levels IS 'PAR Level Example:
For 100 King Rooms with PAR 3:
- On Bed: 100 sets (currently in use)
- In Laundry: 100 sets (being washed)
- Backup: 100 sets (clean reserve)
- Total PAR: 300 sets

Laundry Cycle: Daily
Replacement: Every 12 months';

-- ================================================================
-- END OF SCHEMA
-- ================================================================

COMMENT ON DATABASE CURRENT_DATABASE IS 'AI-Powered Hotel OS&E Management Platform Database';
