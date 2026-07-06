-- =========================================================
-- Vendor Details API - Database Schema (PostgreSQL)
-- =========================================================

DROP TABLE IF EXISTS reviews CASCADE;
DROP TABLE IF EXISTS subscription_plans CASCADE;
DROP TABLE IF EXISTS vendor_documents CASCADE;
DROP TABLE IF EXISTS vendors CASCADE;
DROP TABLE IF EXISTS categories CASCADE;

-- ---------------------------------------------------------
-- Categories
-- ---------------------------------------------------------
CREATE TABLE categories (
    category_id   SERIAL PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE
);

-- ---------------------------------------------------------
-- Vendors
-- ---------------------------------------------------------
CREATE TABLE vendors (
    vendor_id     SERIAL PRIMARY KEY,
    business_name VARCHAR(150) NOT NULL,
    owner_name    VARCHAR(100) NOT NULL,
    mobile        VARCHAR(15)  NOT NULL,
    email         VARCHAR(150) NOT NULL,
    address       VARCHAR(255) NOT NULL,
    is_premium    BOOLEAN NOT NULL DEFAULT FALSE,
    vendor_status VARCHAR(20) NOT NULL DEFAULT 'Active'
                  CHECK (vendor_status IN ('Active', 'Inactive', 'Suspended')),
    category_id   INTEGER REFERENCES categories(category_id) ON DELETE SET NULL,
    created_at    TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_vendors_category_id ON vendors(category_id);

-- ---------------------------------------------------------
-- Vendor Documents
-- ---------------------------------------------------------
CREATE TABLE vendor_documents (
    doc_id              SERIAL PRIMARY KEY,
    vendor_id           INTEGER NOT NULL REFERENCES vendors(vendor_id) ON DELETE CASCADE,
    doc_type            VARCHAR(20) NOT NULL
                         CHECK (doc_type IN ('Aadhaar', 'PAN', 'GST', 'Shop Photo', 'Other')),
    doc_url             VARCHAR(255) NOT NULL,
    verification_status VARCHAR(20) NOT NULL DEFAULT 'Pending'
                         CHECK (verification_status IN ('Pending', 'Verified', 'Rejected')),
    uploaded_at          TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_documents_vendor_id ON vendor_documents(vendor_id);

-- ---------------------------------------------------------
-- Subscription Plans
-- ---------------------------------------------------------
CREATE TABLE subscription_plans (
    plan_id      SERIAL PRIMARY KEY,
    vendor_id    INTEGER NOT NULL REFERENCES vendors(vendor_id) ON DELETE CASCADE,
    plan_name    VARCHAR(100) NOT NULL,
    start_date   DATE NOT NULL,
    expiry_date  DATE NOT NULL,
    plan_status  VARCHAR(20) NOT NULL DEFAULT 'Active'
                 CHECK (plan_status IN ('Active', 'Expired', 'Cancelled'))
);

CREATE INDEX idx_subscriptions_vendor_id ON subscription_plans(vendor_id);

-- ---------------------------------------------------------
-- Reviews
-- ---------------------------------------------------------
CREATE TABLE reviews (
    review_id     SERIAL PRIMARY KEY,
    vendor_id     INTEGER NOT NULL REFERENCES vendors(vendor_id) ON DELETE CASCADE,
    customer_name VARCHAR(100) NOT NULL,
    rating        NUMERIC(2,1) NOT NULL CHECK (rating BETWEEN 0 AND 5),
    review_text   TEXT,
    review_date   TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_reviews_vendor_id ON reviews(vendor_id);
CREATE INDEX idx_reviews_vendor_date ON reviews(vendor_id, review_date DESC);

-- =========================================================
-- Sample seed data
-- =========================================================

INSERT INTO categories (category_name) VALUES
    ('Grocery Store'),
    ('Electronics'),
    ('Restaurant');

INSERT INTO vendors (business_name, owner_name, mobile, email, address, is_premium, vendor_status, category_id)
VALUES
    ('Sharma General Store', 'Ramesh Sharma', '9876543210', 'ramesh@sharmastore.com', '12 MG Road, Hyderabad, Telangana', TRUE, 'Active', 1),
    ('Verma Electronics', 'Suresh Verma', '9123456780', 'suresh@vermaelectronics.com', '45 Nehru Nagar, Pune, Maharashtra', FALSE, 'Active', 2);

INSERT INTO vendor_documents (vendor_id, doc_type, doc_url, verification_status) VALUES
    (1, 'Aadhaar', '/docs/aadhaar_1.pdf', 'Verified'),
    (1, 'PAN', '/docs/pan_1.pdf', 'Verified'),
    (1, 'GST', '/docs/gst_1.pdf', 'Pending'),
    (1, 'Shop Photo', '/docs/shop_1.jpg', 'Verified'),
    (2, 'Aadhaar', '/docs/aadhaar_2.pdf', 'Verified'),
    (2, 'PAN', '/docs/pan_2.pdf', 'Rejected');

INSERT INTO subscription_plans (vendor_id, plan_name, start_date, expiry_date, plan_status) VALUES
    (1, 'Gold Plan', CURRENT_DATE - INTERVAL '30 days', CURRENT_DATE + INTERVAL '60 days', 'Active'),
    (2, 'Silver Plan', CURRENT_DATE - INTERVAL '400 days', CURRENT_DATE - INTERVAL '35 days', 'Expired');

INSERT INTO reviews (vendor_id, customer_name, rating, review_text) VALUES
    (1, 'Anita', 4.5, 'Great service, always fresh stock.'),
    (1, 'Vikram', 4.0, 'Good prices, friendly staff.'),
    (1, 'Sunita', 5.0, 'Best grocery store in the area.'),
    (1, 'Karan', 3.5, 'Decent but crowded on weekends.'),
    (1, 'Priya', 4.5, 'Quick delivery and quality products.'),
    (1, 'Deepak', 4.0, 'Reliable vendor, recommended.'),
    (2, 'Meena', 3.0, 'Average experience, delayed response.');
