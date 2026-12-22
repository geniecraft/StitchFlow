--liquibase formatted sql

--changeset geniecraft:1
CREATE TABLE users (
    id BIGSERIAL PRIMARY KEY,
    login VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    role VARCHAR(20) NOT NULL, -- ADMIN, MANAGER, WORKER
    hire_date DATE NOT NULL DEFAULT CURRENT_DATE,
    tax_deduction_monthly NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

--changeset geniecraft:2
CREATE TABLE products (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'APPROVED', -- APPROVED, PENDING
    created_by BIGINT REFERENCES users(id),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

--changeset geniecraft:3
CREATE TABLE operations (
    id BIGSERIAL PRIMARY KEY,
    product_id BIGINT NOT NULL REFERENCES products(id) ON DELETE CASCADE,
    name VARCHAR(150) NOT NULL,
    price NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    sort_order INT NOT NULL DEFAULT 1
);

--changeset geniecraft:4
CREATE TABLE shipments (
    id BIGSERIAL PRIMARY KEY,
    shipment_date DATE NOT NULL DEFAULT CURRENT_DATE,
    created_by BIGINT NOT NULL REFERENCES users(id),
    comment VARCHAR(255),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

--changeset geniecraft:5
CREATE TABLE shipment_items (
    id BIGSERIAL PRIMARY KEY,
    shipment_id BIGINT NOT NULL REFERENCES shipments(id) ON DELETE CASCADE,
    product_id BIGINT NOT NULL REFERENCES products(id),
    quantity INT NOT NULL CHECK (quantity > 0)
);

--changeset geniecraft:6
CREATE TABLE work_logs (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id),
    product_id BIGINT NOT NULL REFERENCES products(id),
    operation_id BIGINT NOT NULL REFERENCES operations(id),
    quantity INT NOT NULL CHECK (quantity > 0),
    price_snapshot NUMERIC(12, 2) NOT NULL,
    work_date DATE NOT NULL DEFAULT CURRENT_DATE,
    shipment_id BIGINT REFERENCES shipments(id) ON DELETE SET NULL,
    payroll_item_id BIGINT, -- заполнится после включения в ведомость ЗП
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_work_logs_user_date ON work_logs(user_id, work_date);
CREATE INDEX idx_work_logs_unshipped ON work_logs(shipment_id) WHERE shipment_id IS NULL;
