--liquibase formatted sql

--changeset geniecraft:7
CREATE TABLE payroll_runs (
    id                     BIGSERIAL PRIMARY KEY,
    period_start           DATE NOT NULL,
    period_end             DATE NOT NULL,
    total_gross            NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    total_ndfl             NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    total_net              NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    total_vacation_reserve NUMERIC(12, 2) NOT NULL DEFAULT 0.00, -- 8% от суммы дохода
    is_reserve_transferred BOOLEAN NOT NULL DEFAULT FALSE, -- отметка о переводе на сбер. счет
    reserve_transferred_at TIMESTAMP,
    created_by             BIGINT NOT NULL REFERENCES users(id),
    created_at             TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

--changeset geniecraft:8
CREATE TABLE payroll_items (
    id                      BIGSERIAL PRIMARY KEY,
    payroll_run_id          BIGINT NOT NULL REFERENCES payroll_runs(id) ON DELETE CASCADE,
    user_id                 BIGINT NOT NULL REFERENCES users(id),
    gross_amount            NUMERIC(12, 2) NOT NULL,
    tax_deduction_applied   NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    ndfl_amount             NUMERIC(12, 2) NOT NULL,
    net_payout              NUMERIC(12, 2) NOT NULL,
    vacation_accrued_amount NUMERIC(12, 2) NOT NULL,
    vacation_days_accrued   NUMERIC(5, 2) NOT NULL
);

--changeset geniecraft:9
ALTER TABLE work_logs
ADD CONSTRAINT fk_work_logs_payroll_item
FOREIGN KEY (payroll_item_id) REFERENCES payroll_items(id) ON DELETE SET NULL;

--changeset geniecraft:10
CREATE TABLE vacation_payouts (
    id             BIGSERIAL PRIMARY KEY,
    user_id        BIGINT NOT NULL REFERENCES users(id),
    days_used      NUMERIC(5, 2) NOT NULL CHECK (days_used > 0),
    amount         NUMERIC(12, 2) NOT NULL CHECK (amount > 0),
    funding_source VARCHAR(30) NOT NULL, -- SAVINGS_ACCOUNT, CURRENT_PROFIT
    payout_date    DATE NOT NULL DEFAULT CURRENT_DATE,
    comment        VARCHAR(255),
    created_by     BIGINT NOT NULL REFERENCES users(id),
    created_at     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
