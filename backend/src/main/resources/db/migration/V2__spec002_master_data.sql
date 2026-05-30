-- Spec 002: Master Data additions

-- products: add category, has_expiry, optimistic lock version
ALTER TABLE products
    ADD COLUMN IF NOT EXISTS category VARCHAR(100),
    ADD COLUMN IF NOT EXISTS has_expiry BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN IF NOT EXISTS version INTEGER NOT NULL DEFAULT 0;

-- warehouses: add optimistic lock version
ALTER TABLE warehouses
    ADD COLUMN IF NOT EXISTS version INTEGER NOT NULL DEFAULT 0;

-- warehouse_locations: add bin-specific fields
ALTER TABLE warehouse_locations
    ADD COLUMN IF NOT EXISTS zone VARCHAR(20),
    ADD COLUMN IF NOT EXISTS aisle VARCHAR(10),
    ADD COLUMN IF NOT EXISTS rack VARCHAR(10),
    ADD COLUMN IF NOT EXISTS level_number VARCHAR(10),
    ADD COLUMN IF NOT EXISTS capacity_qty DECIMAL(10,2),
    ADD COLUMN IF NOT EXISTS occupied_qty DECIMAL(10,2) DEFAULT 0,
    ADD COLUMN IF NOT EXISTS version INTEGER NOT NULL DEFAULT 0;

-- dealers: add payment_terms label and optimistic lock version
ALTER TABLE dealers
    ADD COLUMN IF NOT EXISTS payment_terms VARCHAR(10),
    ADD COLUMN IF NOT EXISTS version INTEGER NOT NULL DEFAULT 0;

-- user_role_assignments: ensure table exists (created by Spec 001 entities)
-- roles: ensure table exists

-- Indexes for performance
CREATE INDEX IF NOT EXISTS idx_products_category ON products(category);
CREATE INDEX IF NOT EXISTS idx_products_sku_active ON products(sku, is_active);
CREATE INDEX IF NOT EXISTS idx_warehouse_locations_bin_code ON warehouse_locations(code);
CREATE INDEX IF NOT EXISTS idx_dealers_credit_status ON dealers(credit_status);
CREATE INDEX IF NOT EXISTS idx_vehicles_status ON vehicles(status);
