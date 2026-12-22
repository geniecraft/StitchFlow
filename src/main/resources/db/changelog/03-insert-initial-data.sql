--liquibase formatted sql

--changeset geniecraft:11
INSERT INTO users (login, password_hash, full_name, role, hire_date)
VALUES (
    'admin',
    '$2a$10$8.UnVuG9HHgffUDAlk8qfOuVGkqRzgVymGe07xd00DMxs.AQubh4a',
    'Руководитель цеха',
    'ADMIN',
    CURRENT_DATE
);

--changeset geniecraft:12
INSERT INTO products (name, status, created_by)
VALUES ('Футболка базовая (пример)', 'APPROVED', 1);

INSERT INTO operations (product_id, name, price, sort_order)
VALUES (1, 'Пошив изделия целиком', 120.00, 1);
