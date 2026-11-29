BEGIN;

CREATE TABLE orders (
    order_id uuid PRIMARY KEY,
    tenant_id uuid NOT NULL,
    sku text NOT NULL CHECK (sku ~ '^[A-Z0-9_-]{1,64}$'),
    quantity integer NOT NULL CHECK (quantity BETWEEN 1 AND 100),
    status text NOT NULL DEFAULT 'accepted' CHECK (status = 'accepted'),
    created_at timestamptz NOT NULL DEFAULT transaction_timestamp()
);

CREATE INDEX orders_tenant_created_idx
    ON orders (tenant_id, created_at DESC, order_id DESC);

COMMIT;
