-- =============================================================================
-- V1__init_schema.sql
-- WMS PostgreSQL 18 — Full schema initialisation
-- Generated: 2026-05-30
-- =============================================================================

-- ============================================================
-- 1. USERS
-- ============================================================
CREATE TABLE users (
    id            BIGSERIAL PRIMARY KEY,
    username      VARCHAR(100) NOT NULL UNIQUE,
    email         VARCHAR(255) NOT NULL UNIQUE,
    password_hash TEXT         NOT NULL,
    full_name     VARCHAR(255),
    phone         VARCHAR(30),
    role          VARCHAR(50)  NOT NULL
                      CHECK (role IN ('ADMIN','MANAGER','WAREHOUSE_STAFF','ACCOUNTANT','SALES','DRIVER','CEO')),
    is_active     BOOLEAN      NOT NULL DEFAULT TRUE,
    avatar_url    TEXT,
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at    TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- ============================================================
-- 2. WAREHOUSES
-- ============================================================
CREATE TABLE warehouses (
    id          BIGSERIAL PRIMARY KEY,
    code        VARCHAR(50)  NOT NULL UNIQUE,
    name        VARCHAR(255) NOT NULL,
    type        VARCHAR(50)  NOT NULL DEFAULT 'STANDARD'
                    CHECK (type IN ('STANDARD','IN_TRANSIT','VIRTUAL','BONDED')),
    address     TEXT,
    province    VARCHAR(100),
    manager_id  BIGINT REFERENCES users(id),          -- nullable: virtual warehouses have no manager
    is_active   BOOLEAN      NOT NULL DEFAULT TRUE,
    notes       TEXT,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- ============================================================
-- 3. USER_WAREHOUSE_ASSIGNMENTS
-- ============================================================
CREATE TABLE user_warehouse_assignments (
    id           BIGSERIAL PRIMARY KEY,
    user_id      BIGINT       NOT NULL REFERENCES users(id),
    warehouse_id BIGINT       NOT NULL REFERENCES warehouses(id),
    role         VARCHAR(50)  NOT NULL
                     CHECK (role IN ('MANAGER','WAREHOUSE_STAFF','VIEWER')),
    assigned_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    assigned_by  BIGINT       REFERENCES users(id),
    is_active    BOOLEAN      NOT NULL DEFAULT TRUE,
    UNIQUE (user_id, warehouse_id)
);

-- ============================================================
-- 4. WAREHOUSE_LOCATIONS
-- ============================================================
CREATE TABLE warehouse_locations (
    id           BIGSERIAL PRIMARY KEY,
    warehouse_id BIGINT       NOT NULL REFERENCES warehouses(id),
    parent_id    BIGINT       REFERENCES warehouse_locations(id),  -- nullable: top-level zones
    code         VARCHAR(100) NOT NULL,
    name         VARCHAR(255) NOT NULL,
    type         VARCHAR(50)  NOT NULL DEFAULT 'BIN'
                     CHECK (type IN ('ZONE','AISLE','RACK','SHELF','BIN')),
    capacity     DECIMAL(10,2),
    is_active    BOOLEAN      NOT NULL DEFAULT TRUE,
    notes        TEXT,
    created_at   TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    UNIQUE (warehouse_id, code)
);

-- ============================================================
-- 5. PRODUCTS
-- ============================================================
CREATE TABLE products (
    id               BIGSERIAL PRIMARY KEY,
    sku              VARCHAR(100) NOT NULL UNIQUE,
    barcode          VARCHAR(100),
    name             VARCHAR(255) NOT NULL,
    description      TEXT,
    category         VARCHAR(100),
    unit             VARCHAR(50)  NOT NULL DEFAULT 'UNIT',
    unit_weight_kg   DECIMAL(10,2),
    unit_volume_m3   DECIMAL(10,4),
    base_price       DECIMAL(18,2),
    cost_price       DECIMAL(18,2),
    reorder_level    DECIMAL(10,2) NOT NULL DEFAULT 0,
    reorder_qty      DECIMAL(10,2) NOT NULL DEFAULT 0,
    shelf_life_days  INT,
    storage_temp_min DECIMAL(5,2),
    storage_temp_max DECIMAL(5,2),
    image_url        TEXT,
    attributes       JSONB,
    is_active        BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at       TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at       TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- ============================================================
-- 6. DEALERS
-- ============================================================
CREATE TABLE dealers (
    id               BIGSERIAL PRIMARY KEY,
    code             VARCHAR(50)  NOT NULL UNIQUE,
    name             VARCHAR(255) NOT NULL,
    contact_person   VARCHAR(255),
    phone            VARCHAR(30),
    email            VARCHAR(255),
    address          TEXT,
    province         VARCHAR(100),
    tax_code         VARCHAR(50),
    credit_limit     DECIMAL(18,2) NOT NULL DEFAULT 0,
    payment_term_days INT          NOT NULL DEFAULT 30,
    current_balance  DECIMAL(18,2) NOT NULL DEFAULT 0,
    status           VARCHAR(50)  NOT NULL DEFAULT 'ACTIVE'
                         CHECK (status IN ('ACTIVE','INACTIVE','CREDIT_HOLD')),
    notes            TEXT,
    created_at       TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at       TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- ============================================================
-- 7. SUPPLIERS
-- ============================================================
CREATE TABLE suppliers (
    id               BIGSERIAL PRIMARY KEY,
    code             VARCHAR(50)  NOT NULL UNIQUE,
    name             VARCHAR(255) NOT NULL,
    contact_person   VARCHAR(255),
    phone            VARCHAR(30),
    email            VARCHAR(255),
    address          TEXT,
    province         VARCHAR(100),
    tax_code         VARCHAR(50),
    payment_term_days INT         NOT NULL DEFAULT 30,
    current_balance  DECIMAL(18,2) NOT NULL DEFAULT 0,
    status           VARCHAR(50)  NOT NULL DEFAULT 'ACTIVE'
                         CHECK (status IN ('ACTIVE','INACTIVE')),
    notes            TEXT,
    created_at       TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at       TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- ============================================================
-- 8. VEHICLES
-- ============================================================
CREATE TABLE vehicles (
    id               BIGSERIAL PRIMARY KEY,
    plate_number     VARCHAR(20)  NOT NULL UNIQUE,
    type             VARCHAR(50)  NOT NULL
                         CHECK (type IN ('TRUCK','VAN','MOTORBIKE','CONTAINER','OTHER')),
    brand            VARCHAR(100),
    model            VARCHAR(100),
    capacity_kg      DECIMAL(10,2),
    capacity_m3      DECIMAL(10,2),
    status           VARCHAR(50)  NOT NULL DEFAULT 'AVAILABLE'
                         CHECK (status IN ('AVAILABLE','IN_USE','MAINTENANCE','RETIRED')),
    notes            TEXT,
    created_at       TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at       TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- ============================================================
-- 9. DRIVERS
-- ============================================================
CREATE TABLE drivers (
    id              BIGSERIAL PRIMARY KEY,
    user_id         BIGINT       NOT NULL REFERENCES users(id) UNIQUE,
    license_number  VARCHAR(50)  NOT NULL UNIQUE,
    license_class   VARCHAR(20),
    license_expiry  DATE,
    status          VARCHAR(50)  NOT NULL DEFAULT 'AVAILABLE'
                        CHECK (status IN ('AVAILABLE','ON_TRIP','OFF_DUTY','INACTIVE')),
    notes           TEXT,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- ============================================================
-- 10. ACCOUNTING_PERIODS
-- ============================================================
CREATE TABLE accounting_periods (
    id          BIGSERIAL PRIMARY KEY,
    period_name VARCHAR(20)  NOT NULL UNIQUE,   -- e.g. '2025-01'
    start_date  DATE         NOT NULL,
    end_date    DATE         NOT NULL,
    status      VARCHAR(20)  NOT NULL DEFAULT 'OPEN'
                    CHECK (status IN ('OPEN','CLOSED','LOCKED')),
    closed_at   TIMESTAMPTZ,
    closed_by   BIGINT       REFERENCES users(id),
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    CONSTRAINT ap_date_range CHECK (end_date >= start_date)
);

-- ============================================================
-- 11. PRICE_HISTORY
-- ============================================================
CREATE TABLE price_history (
    id             BIGSERIAL PRIMARY KEY,
    product_id     BIGINT       NOT NULL REFERENCES products(id),
    price_type     VARCHAR(50)  NOT NULL
                       CHECK (price_type IN ('BASE_PRICE','COST_PRICE','PROMO_PRICE')),
    old_price      DECIMAL(18,2),
    new_price      DECIMAL(18,2) NOT NULL,
    effective_date DATE         NOT NULL,
    end_date       DATE,
    changed_by     BIGINT       NOT NULL REFERENCES users(id),
    approved_by    BIGINT       REFERENCES users(id),
    reason         TEXT,
    created_at     TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- ============================================================
-- 12. BATCHES
-- ============================================================
CREATE TABLE batches (
    id               BIGSERIAL PRIMARY KEY,
    product_id       BIGINT       NOT NULL REFERENCES products(id),
    warehouse_id     BIGINT       NOT NULL REFERENCES warehouses(id),
    batch_number     VARCHAR(100) NOT NULL,
    lot_number       VARCHAR(100),
    manufacture_date DATE,
    expiry_date      DATE,
    quantity         DECIMAL(10,2) NOT NULL DEFAULT 0
                         CHECK (quantity >= 0),
    unit_cost        DECIMAL(18,2),
    status           VARCHAR(50)  NOT NULL DEFAULT 'ACTIVE'
                         CHECK (status IN ('ACTIVE','QUARANTINE','EXPIRED','CONSUMED')),
    notes            TEXT,
    created_at       TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at       TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    UNIQUE (product_id, warehouse_id, batch_number)
);

-- ============================================================
-- 13. INVENTORIES
-- ============================================================
CREATE TABLE inventories (
    id           BIGSERIAL PRIMARY KEY,
    warehouse_id BIGINT        NOT NULL REFERENCES warehouses(id),
    product_id   BIGINT        NOT NULL REFERENCES products(id),
    batch_id     BIGINT        NOT NULL REFERENCES batches(id),
    location_id  BIGINT        REFERENCES warehouse_locations(id),
    total_qty    DECIMAL(10,2) NOT NULL DEFAULT 0,
    reserved_qty DECIMAL(10,2) NOT NULL DEFAULT 0,
    updated_at   TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    UNIQUE (warehouse_id, product_id, batch_id, location_id),
    CHECK (total_qty >= 0),
    CHECK (reserved_qty >= 0),
    CHECK (total_qty - reserved_qty >= 0)
);

-- ============================================================
-- 14. PURCHASE_ORDERS
-- ============================================================
CREATE TABLE purchase_orders (
    id             BIGSERIAL PRIMARY KEY,
    po_number      VARCHAR(50)   NOT NULL UNIQUE,
    supplier_id    BIGINT        NOT NULL REFERENCES suppliers(id),
    warehouse_id   BIGINT        NOT NULL REFERENCES warehouses(id),
    created_by     BIGINT        NOT NULL REFERENCES users(id),
    approved_by    BIGINT        REFERENCES users(id),
    status         VARCHAR(50)   NOT NULL DEFAULT 'DRAFT'
                       CHECK (status IN ('DRAFT','SUBMITTED','APPROVED','PARTIALLY_RECEIVED','RECEIVED','CANCELLED')),
    order_date     DATE          NOT NULL DEFAULT CURRENT_DATE,
    expected_date  DATE,
    total_amount   DECIMAL(18,2) NOT NULL DEFAULT 0,
    notes          TEXT,
    created_at     TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    updated_at     TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

-- ============================================================
-- 15. PURCHASE_ORDER_ITEMS
-- ============================================================
CREATE TABLE purchase_order_items (
    id              BIGSERIAL PRIMARY KEY,
    po_id           BIGINT        NOT NULL REFERENCES purchase_orders(id),
    product_id      BIGINT        NOT NULL REFERENCES products(id),
    ordered_qty     DECIMAL(10,2) NOT NULL,
    received_qty    DECIMAL(10,2) NOT NULL DEFAULT 0,
    unit_price      DECIMAL(18,2) NOT NULL,
    discount_pct    DECIMAL(5,2)  NOT NULL DEFAULT 0,
    line_total      DECIMAL(18,2) NOT NULL,
    notes           TEXT,
    CONSTRAINT poi_qty_positive CHECK (ordered_qty > 0),
    CONSTRAINT poi_received_gte_zero CHECK (received_qty >= 0)
);

-- ============================================================
-- 16. RECEIPTS
-- ============================================================
CREATE TABLE receipts (
    id                  BIGSERIAL PRIMARY KEY,
    receipt_number      VARCHAR(50)   NOT NULL UNIQUE,
    warehouse_id        BIGINT        NOT NULL REFERENCES warehouses(id),
    supplier_id         BIGINT        REFERENCES suppliers(id),
    dealer_id           BIGINT        REFERENCES dealers(id),
    po_id               BIGINT        REFERENCES purchase_orders(id),
    type                VARCHAR(50)   NOT NULL
                            CHECK (type IN ('PURCHASE','RETURN_FROM_DEALER','INTERNAL_TRANSFER','ADJUSTMENT','OTHER')),
    status              VARCHAR(50)   NOT NULL DEFAULT 'DRAFT'
                            CHECK (status IN ('DRAFT','PENDING','APPROVED','COMPLETED','CANCELLED')),
    received_by         BIGINT        NOT NULL REFERENCES users(id),
    approved_by         BIGINT        REFERENCES users(id),
    accounting_period_id BIGINT       REFERENCES accounting_periods(id),
    receipt_date        DATE          NOT NULL DEFAULT CURRENT_DATE,
    total_amount        DECIMAL(18,2) NOT NULL DEFAULT 0,
    notes               TEXT,
    created_at          TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

-- ============================================================
-- 17. RECEIPT_ITEMS
-- ============================================================
CREATE TABLE receipt_items (
    id           BIGSERIAL PRIMARY KEY,
    receipt_id   BIGINT        NOT NULL REFERENCES receipts(id),
    product_id   BIGINT        NOT NULL REFERENCES products(id),
    batch_id     BIGINT        REFERENCES batches(id),
    location_id  BIGINT        REFERENCES warehouse_locations(id),
    quantity     DECIMAL(10,2) NOT NULL,
    unit_cost    DECIMAL(18,2) NOT NULL DEFAULT 0,
    line_total   DECIMAL(18,2) NOT NULL DEFAULT 0,
    expiry_date  DATE,
    notes        TEXT,
    CONSTRAINT ri_qty_positive CHECK (quantity > 0)
);

-- ============================================================
-- 18. DELIVERY_ORDERS
-- ============================================================
CREATE TABLE delivery_orders (
    id                  BIGSERIAL PRIMARY KEY,
    do_number           VARCHAR(50)   NOT NULL UNIQUE,
    dealer_id           BIGINT        NOT NULL REFERENCES dealers(id),
    warehouse_id        BIGINT        NOT NULL REFERENCES warehouses(id),
    created_by          BIGINT        NOT NULL REFERENCES users(id),
    accounting_period_id BIGINT       REFERENCES accounting_periods(id),
    status              VARCHAR(50)   NOT NULL DEFAULT 'DRAFT'
                            CHECK (status IN (
                                'DRAFT','PENDING_APPROVAL','WAREHOUSE_APPROVED',
                                'DISPATCHED','DELIVERED','CANCELLED','RETURNED'
                            )),
    priority            VARCHAR(20)   NOT NULL DEFAULT 'NORMAL'
                            CHECK (priority IN ('LOW','NORMAL','HIGH','URGENT')),
    order_date          DATE          NOT NULL DEFAULT CURRENT_DATE,
    requested_date      DATE,
    delivery_address    TEXT,
    total_amount        DECIMAL(18,2) NOT NULL DEFAULT 0,
    discount_amount     DECIMAL(18,2) NOT NULL DEFAULT 0,
    tax_amount          DECIMAL(18,2) NOT NULL DEFAULT 0,
    notes               TEXT,
    created_at          TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

-- ============================================================
-- 19. DELIVERY_ORDER_ITEMS
-- ============================================================
CREATE TABLE delivery_order_items (
    id           BIGSERIAL PRIMARY KEY,
    do_id        BIGINT        NOT NULL REFERENCES delivery_orders(id),
    product_id   BIGINT        NOT NULL REFERENCES products(id),
    batch_id     BIGINT        REFERENCES batches(id),
    location_id  BIGINT        REFERENCES warehouse_locations(id),
    ordered_qty  DECIMAL(10,2) NOT NULL,
    picked_qty   DECIMAL(10,2) NOT NULL DEFAULT 0,
    unit_price   DECIMAL(18,2) NOT NULL,
    discount_pct DECIMAL(5,2)  NOT NULL DEFAULT 0,
    line_total   DECIMAL(18,2) NOT NULL,
    notes        TEXT,
    CONSTRAINT doi_ordered_qty_positive CHECK (ordered_qty > 0),
    CONSTRAINT doi_picked_qty_gte_zero  CHECK (picked_qty >= 0)
);

-- ============================================================
-- 20. DELIVERY_ORDER_APPROVALS  (sales / management approval)
-- ============================================================
CREATE TABLE delivery_order_approvals (
    id          BIGSERIAL PRIMARY KEY,
    do_id       BIGINT      NOT NULL REFERENCES delivery_orders(id),
    approver_id BIGINT      NOT NULL REFERENCES users(id),
    action      VARCHAR(50) NOT NULL
                    CHECK (action IN ('APPROVED','REJECTED','REQUESTED_CHANGES')),
    comment     TEXT,
    acted_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================
-- 21. DELIVERY_ORDER_WAREHOUSE_APPROVALS  (warehouse picker approval)
-- ============================================================
CREATE TABLE delivery_order_warehouse_approvals (
    id          BIGSERIAL PRIMARY KEY,
    do_id       BIGINT      NOT NULL REFERENCES delivery_orders(id),
    approver_id BIGINT      NOT NULL REFERENCES users(id),
    action      VARCHAR(50) NOT NULL
                    CHECK (action IN ('APPROVED','REJECTED','PARTIAL')),
    comment     TEXT,
    acted_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================
-- 22. TRIPS
-- ============================================================
CREATE TABLE trips (
    id             BIGSERIAL PRIMARY KEY,
    trip_number    VARCHAR(50)  NOT NULL UNIQUE,
    vehicle_id     BIGINT       NOT NULL REFERENCES vehicles(id),
    driver_id      BIGINT       NOT NULL REFERENCES drivers(id),
    created_by     BIGINT       NOT NULL REFERENCES users(id),
    status         VARCHAR(50)  NOT NULL DEFAULT 'PLANNED'
                       CHECK (status IN ('PLANNED','IN_PROGRESS','COMPLETED','CANCELLED')),
    planned_date   DATE         NOT NULL,
    departed_at    TIMESTAMPTZ,
    completed_at   TIMESTAMPTZ,
    total_distance_km DECIMAL(10,2),
    notes          TEXT,
    created_at     TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at     TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- ============================================================
-- 23. TRIP_DELIVERY_ORDERS
-- ============================================================
CREATE TABLE trip_delivery_orders (
    id         BIGSERIAL PRIMARY KEY,
    trip_id    BIGINT  NOT NULL REFERENCES trips(id),
    do_id      BIGINT  NOT NULL REFERENCES delivery_orders(id),
    stop_order INT     NOT NULL,
    notes      TEXT,
    UNIQUE (do_id),                      -- one DO can only be on one trip
    UNIQUE (trip_id, stop_order)         -- no two stops with the same sequence on a trip
);

-- ============================================================
-- 24. DELIVERIES
-- ============================================================
CREATE TABLE deliveries (
    id                BIGSERIAL PRIMARY KEY,
    do_id             BIGINT      NOT NULL REFERENCES delivery_orders(id),
    trip_id           BIGINT      REFERENCES trips(id),
    vehicle_id        BIGINT      NOT NULL REFERENCES vehicles(id),
    driver_id         BIGINT      NOT NULL REFERENCES drivers(id),
    status            VARCHAR(50) NOT NULL DEFAULT 'PENDING'
                          CHECK (status IN ('PENDING','IN_TRANSIT','DELIVERED','FAILED','RETURNED')),
    dispatched_at     TIMESTAMPTZ,
    delivered_at      TIMESTAMPTZ,
    recipient_name    VARCHAR(255),
    recipient_phone   VARCHAR(30),
    delivery_proof    TEXT,      -- URL or reference
    failure_reason    TEXT,
    notes             TEXT,
    created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at        TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================
-- 25. TRANSFERS
-- ============================================================
CREATE TABLE transfers (
    id                   BIGSERIAL PRIMARY KEY,
    transfer_number      VARCHAR(50)   NOT NULL UNIQUE,
    source_warehouse_id  BIGINT        NOT NULL REFERENCES warehouses(id),
    target_warehouse_id  BIGINT        NOT NULL REFERENCES warehouses(id),
    created_by           BIGINT        NOT NULL REFERENCES users(id),
    approved_by          BIGINT        REFERENCES users(id),
    completed_by         BIGINT        REFERENCES users(id),
    accounting_period_id BIGINT        REFERENCES accounting_periods(id),
    status               VARCHAR(50)   NOT NULL DEFAULT 'DRAFT'
                             CHECK (status IN ('DRAFT','PENDING','IN_TRANSIT','COMPLETED','CANCELLED')),
    transfer_date        DATE          NOT NULL DEFAULT CURRENT_DATE,
    expected_arrival_date DATE,
    total_amount         DECIMAL(18,2) NOT NULL DEFAULT 0,
    notes                TEXT,
    created_at           TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    updated_at           TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    CONSTRAINT tf_different_warehouses CHECK (source_warehouse_id <> target_warehouse_id)
);

-- ============================================================
-- 26. TRANSFER_ITEMS
-- ============================================================
CREATE TABLE transfer_items (
    id                  BIGSERIAL PRIMARY KEY,
    transfer_id         BIGINT        NOT NULL REFERENCES transfers(id),
    product_id          BIGINT        NOT NULL REFERENCES products(id),
    batch_id            BIGINT        NOT NULL REFERENCES batches(id),
    source_location_id  BIGINT        REFERENCES warehouse_locations(id),
    target_location_id  BIGINT        REFERENCES warehouse_locations(id),
    requested_qty       DECIMAL(10,2) NOT NULL,
    transferred_qty     DECIMAL(10,2) NOT NULL DEFAULT 0,
    received_qty        DECIMAL(10,2) NOT NULL DEFAULT 0,
    unit_cost           DECIMAL(18,2),
    notes               TEXT,
    CONSTRAINT ti_requested_qty_positive  CHECK (requested_qty > 0),
    CONSTRAINT ti_transferred_qty_gte_zero CHECK (transferred_qty >= 0),
    CONSTRAINT ti_received_qty_gte_zero   CHECK (received_qty >= 0)
);

-- ============================================================
-- 27. STOCK_TAKES
-- ============================================================
CREATE TABLE stock_takes (
    id                   BIGSERIAL PRIMARY KEY,
    stock_take_number    VARCHAR(50)  NOT NULL UNIQUE,
    warehouse_id         BIGINT       NOT NULL REFERENCES warehouses(id),
    created_by           BIGINT       NOT NULL REFERENCES users(id),
    approved_by          BIGINT       REFERENCES users(id),
    accounting_period_id BIGINT       REFERENCES accounting_periods(id),
    status               VARCHAR(50)  NOT NULL DEFAULT 'DRAFT'
                             CHECK (status IN ('DRAFT','IN_PROGRESS','PENDING_APPROVAL','APPROVED','CANCELLED')),
    take_date            DATE         NOT NULL DEFAULT CURRENT_DATE,
    completed_at         TIMESTAMPTZ,
    variance_amount      DECIMAL(18,2),
    notes                TEXT,
    created_at           TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at           TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- ============================================================
-- 28. STOCK_TAKE_ITEMS
-- ============================================================
CREATE TABLE stock_take_items (
    id              BIGSERIAL PRIMARY KEY,
    stock_take_id   BIGINT        NOT NULL REFERENCES stock_takes(id),
    product_id      BIGINT        NOT NULL REFERENCES products(id),
    batch_id        BIGINT        NOT NULL REFERENCES batches(id),
    location_id     BIGINT        NOT NULL REFERENCES warehouse_locations(id),
    system_qty      DECIMAL(10,2) NOT NULL DEFAULT 0,
    counted_qty     DECIMAL(10,2),
    variance_qty    DECIMAL(10,2) GENERATED ALWAYS AS (counted_qty - system_qty) STORED,
    unit_cost       DECIMAL(18,2),
    variance_amount DECIMAL(18,2),
    notes           TEXT
);

-- ============================================================
-- 29. ADJUSTMENTS
-- ============================================================
CREATE TABLE adjustments (
    id                   BIGSERIAL PRIMARY KEY,
    adjustment_number    VARCHAR(50)   NOT NULL UNIQUE,
    warehouse_id         BIGINT        NOT NULL REFERENCES warehouses(id),
    product_id           BIGINT        NOT NULL REFERENCES products(id),
    batch_id             BIGINT        REFERENCES batches(id),
    location_id          BIGINT        REFERENCES warehouse_locations(id),
    created_by           BIGINT        NOT NULL REFERENCES users(id),
    approved_by          BIGINT        REFERENCES users(id),
    accounting_period_id BIGINT        REFERENCES accounting_periods(id),
    type                 VARCHAR(50)   NOT NULL
                             CHECK (type IN ('INCREASE','DECREASE','DAMAGE','EXPIRY','RECOUNT','OTHER')),
    status               VARCHAR(50)   NOT NULL DEFAULT 'DRAFT'
                             CHECK (status IN ('DRAFT','PENDING','APPROVED','REJECTED')),
    qty_before           DECIMAL(10,2) NOT NULL,
    qty_change           DECIMAL(10,2) NOT NULL,
    qty_after            DECIMAL(10,2) NOT NULL,
    unit_cost            DECIMAL(18,2),
    reason               TEXT          NOT NULL,
    notes                TEXT,
    created_at           TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    updated_at           TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

-- ============================================================
-- 30. DAMAGE_REPORTS
-- ============================================================
CREATE TABLE damage_reports (
    id              BIGSERIAL PRIMARY KEY,
    report_number   VARCHAR(50)   NOT NULL UNIQUE,
    warehouse_id    BIGINT        NOT NULL REFERENCES warehouses(id),
    product_id      BIGINT        NOT NULL REFERENCES products(id),
    batch_id        BIGINT        REFERENCES batches(id),
    reported_by     BIGINT        NOT NULL REFERENCES users(id),
    status          VARCHAR(50)   NOT NULL DEFAULT 'OPEN'
                        CHECK (status IN ('OPEN','UNDER_REVIEW','RESOLVED','WRITTEN_OFF')),
    damaged_qty     DECIMAL(10,2) NOT NULL,
    unit_cost       DECIMAL(18,2),
    total_loss      DECIMAL(18,2),
    damage_type     VARCHAR(50)   NOT NULL
                        CHECK (damage_type IN ('PHYSICAL','MOISTURE','EXPIRY','PEST','FIRE','OTHER')),
    occurred_at     TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    description     TEXT          NOT NULL,
    evidence_urls   JSONB,
    resolution      TEXT,
    resolved_at     TIMESTAMPTZ,
    created_at      TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    CONSTRAINT dr_damaged_qty_positive CHECK (damaged_qty > 0)
);

-- ============================================================
-- 31. INVOICES
-- ============================================================
CREATE TABLE invoices (
    id                   BIGSERIAL PRIMARY KEY,
    invoice_number       VARCHAR(50)   NOT NULL UNIQUE,
    do_id                BIGINT        NOT NULL REFERENCES delivery_orders(id),
    dealer_id            BIGINT        NOT NULL REFERENCES dealers(id),
    issued_by            BIGINT        NOT NULL REFERENCES users(id),
    accounting_period_id BIGINT        REFERENCES accounting_periods(id),
    status               VARCHAR(50)   NOT NULL DEFAULT 'DRAFT'
                             CHECK (status IN ('DRAFT','ISSUED','PARTIALLY_PAID','PAID','OVERDUE','CANCELLED','BAD_DEBT')),
    issue_date           DATE          NOT NULL DEFAULT CURRENT_DATE,
    due_date             DATE          NOT NULL,
    subtotal             DECIMAL(18,2) NOT NULL DEFAULT 0,
    discount_amount      DECIMAL(18,2) NOT NULL DEFAULT 0,
    tax_amount           DECIMAL(18,2) NOT NULL DEFAULT 0,
    total_amount         DECIMAL(18,2) NOT NULL DEFAULT 0,
    paid_amount          DECIMAL(18,2) NOT NULL DEFAULT 0,
    outstanding_amount   DECIMAL(18,2) NOT NULL DEFAULT 0,
    notes                TEXT,
    created_at           TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    updated_at           TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    CONSTRAINT inv_due_after_issue CHECK (due_date >= issue_date)
);

-- ============================================================
-- 32. PAYMENT_RECEIPTS
-- ============================================================
CREATE TABLE payment_receipts (
    id                   BIGSERIAL PRIMARY KEY,
    receipt_number       VARCHAR(50)   NOT NULL UNIQUE,
    dealer_id            BIGINT        NOT NULL REFERENCES dealers(id),
    invoice_id           BIGINT        NOT NULL REFERENCES invoices(id),
    received_by          BIGINT        NOT NULL REFERENCES users(id),
    accounting_period_id BIGINT        REFERENCES accounting_periods(id),
    payment_method       VARCHAR(50)   NOT NULL
                             CHECK (payment_method IN ('CASH','BANK_TRANSFER','CHEQUE','OTHER')),
    payment_date         DATE          NOT NULL DEFAULT CURRENT_DATE,
    amount               DECIMAL(18,2) NOT NULL,
    reference_number     VARCHAR(100),
    notes                TEXT,
    created_at           TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    CONSTRAINT pr_amount_positive CHECK (amount > 0)
);

-- ============================================================
-- 33. CREDIT_NOTES
-- ============================================================
CREATE TABLE credit_notes (
    id                   BIGSERIAL PRIMARY KEY,
    cn_number            VARCHAR(50)   NOT NULL UNIQUE,
    dealer_id            BIGINT        NOT NULL REFERENCES dealers(id),
    receipt_id           BIGINT        REFERENCES receipts(id),       -- nullable: may not be linked to a receipt
    issued_by            BIGINT        NOT NULL REFERENCES users(id),
    accounting_period_id BIGINT        REFERENCES accounting_periods(id),
    status               VARCHAR(50)   NOT NULL DEFAULT 'DRAFT'
                             CHECK (status IN ('DRAFT','ISSUED','APPLIED','CANCELLED')),
    issue_date           DATE          NOT NULL DEFAULT CURRENT_DATE,
    amount               DECIMAL(18,2) NOT NULL,
    reason               VARCHAR(50)   NOT NULL
                             CHECK (reason IN ('RETURN','PRICE_ADJUSTMENT','DAMAGE','OVERCHARGE','OTHER')),
    description          TEXT,
    notes                TEXT,
    created_at           TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    updated_at           TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    CONSTRAINT cn_amount_positive CHECK (amount > 0)
);

-- ============================================================
-- 34. DEBIT_NOTES
-- ============================================================
CREATE TABLE debit_notes (
    id                   BIGSERIAL PRIMARY KEY,
    dn_number            VARCHAR(50)   NOT NULL UNIQUE,
    supplier_id          BIGINT        NOT NULL REFERENCES suppliers(id),
    receipt_id           BIGINT        REFERENCES receipts(id),       -- nullable: may not be linked to a receipt
    issued_by            BIGINT        NOT NULL REFERENCES users(id),
    accounting_period_id BIGINT        REFERENCES accounting_periods(id),
    status               VARCHAR(50)   NOT NULL DEFAULT 'DRAFT'
                             CHECK (status IN ('DRAFT','ISSUED','APPLIED','CANCELLED')),
    issue_date           DATE          NOT NULL DEFAULT CURRENT_DATE,
    amount               DECIMAL(18,2) NOT NULL,
    reason               VARCHAR(50)   NOT NULL
                             CHECK (reason IN ('RETURN','PRICE_ADJUSTMENT','SHORT_DELIVERY','DAMAGE','UNDERCHARGE','OTHER')),
    description          TEXT,
    notes                TEXT,
    created_at           TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    updated_at           TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    CONSTRAINT dn_amount_positive CHECK (amount > 0)
);

-- ============================================================
-- 35. SYSTEM_CONFIGS
-- ============================================================
CREATE TABLE system_configs (
    id           BIGSERIAL PRIMARY KEY,
    config_key   VARCHAR(100) NOT NULL UNIQUE,
    config_value TEXT         NOT NULL,
    description  TEXT,
    updated_by   BIGINT       REFERENCES users(id),     -- nullable: system-managed entries
    updated_at   TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- ============================================================
-- 36. AUDIT_LOGS
-- ============================================================
CREATE TABLE audit_logs (
    id          BIGSERIAL PRIMARY KEY,
    actor_id    BIGINT       REFERENCES users(id),       -- nullable: system/batch jobs
    entity_type VARCHAR(100) NOT NULL,
    entity_id   BIGINT       NOT NULL,
    action      VARCHAR(50)  NOT NULL
                    CHECK (action IN ('CREATE','UPDATE','DELETE','APPROVE','REJECT','CANCEL','RESTORE','LOGIN','LOGOUT','OTHER')),
    old_values  JSONB,
    new_values  JSONB,
    ip_address  VARCHAR(45),
    user_agent  TEXT,
    occurred_at TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- =============================================================================
-- PERFORMANCE INDEXES
-- =============================================================================
CREATE INDEX idx_inventories_warehouse_product   ON inventories(warehouse_id, product_id);
CREATE INDEX idx_inventories_batch               ON inventories(batch_id);
CREATE INDEX idx_delivery_orders_dealer_status   ON delivery_orders(dealer_id, status);
CREATE INDEX idx_delivery_orders_warehouse_status ON delivery_orders(warehouse_id, status);
CREATE INDEX idx_receipts_warehouse_status       ON receipts(warehouse_id, status);
CREATE INDEX idx_invoices_dealer_status          ON invoices(dealer_id, status);
CREATE INDEX idx_invoices_due_date               ON invoices(due_date);
CREATE INDEX idx_audit_logs_entity               ON audit_logs(entity_type, entity_id);
CREATE INDEX idx_audit_logs_actor                ON audit_logs(actor_id);
CREATE INDEX idx_batches_product_warehouse       ON batches(product_id, warehouse_id);
CREATE INDEX idx_transfers_source_status         ON transfers(source_warehouse_id, status);
CREATE INDEX idx_stock_takes_warehouse_status    ON stock_takes(warehouse_id, status);

-- =============================================================================
-- SEED DATA
-- =============================================================================

-- Seed: IN_TRANSIT virtual warehouse
INSERT INTO warehouses (code, name, type, is_active, created_at)
VALUES ('IN_TRANSIT', 'Kho ảo In-Transit', 'IN_TRANSIT', true, NOW());

-- Seed: Current accounting period
INSERT INTO accounting_periods (period_name, start_date, end_date, status, created_at)
VALUES (
    TO_CHAR(NOW(), 'YYYY-MM'),
    DATE_TRUNC('month', NOW())::DATE,
    (DATE_TRUNC('month', NOW()) + INTERVAL '1 month' - INTERVAL '1 day')::DATE,
    'OPEN',
    NOW()
);

-- Seed: System configs (updated_by is NULL — admin user inserted in V2)
INSERT INTO system_configs (config_key, config_value, description, updated_by, updated_at)
VALUES
    ('DEFAULT_CREDIT_LIMIT',                 '50000000',  'Hạn mức công nợ mặc định (VNĐ)',             NULL, NOW()),
    ('DEFAULT_PAYMENT_TERM_DAYS',            '30',        'Kỳ hạn thanh toán mặc định (ngày)',          NULL, NOW()),
    ('CREDIT_HOLD_OVERDUE_DAYS',             '30',        'Số ngày quá hạn trước khi khóa tín dụng',   NULL, NOW()),
    ('CREDIT_UNLOCK_BUFFER_PCT',             '0.8',       'Ngưỡng mở khóa tín dụng (80%)',              NULL, NOW()),
    ('STOCKTAKE_APPROVAL_THRESHOLD_MANAGER', '5000000',   'Ngưỡng duyệt Trưởng kho (VNĐ)',              NULL, NOW()),
    ('STOCKTAKE_APPROVAL_THRESHOLD_CEO',     '100000000', 'Ngưỡng duyệt CEO (VNĐ)',                     NULL, NOW());
