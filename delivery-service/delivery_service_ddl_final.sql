SET ROLE NONE;
DROP SCHEMA IF EXISTS develop CASCADE;
--DROP ROLE admin_role, app_role, dev_role, owner_role, analyst_role, readonly_role;

CREATE SCHEMA IF NOT EXISTS develop;

--SET search_path TO develop,public;
--SHOW search_path;
--SHOW ROLE;

-- DCL
/*
 * Owner – створює обʼєкти в бд, повний доступ
 * */
CREATE ROLE owner_role;
GRANT ALL PRIVILEGES ON SCHEMA develop TO owner_role;
/*
 * Admin – повний доступ до схеми (без права створення обʼєктів)
 * Може створювати інші ролі
 * Може додавати ролі до групи owner
 * Може надавати право користуватися схемою іншим ролям
 * Може надавати право користуватися обʼєктами ownerʼа
 * */
CREATE ROLE admin_role WITH CREATEROLE LOGIN;
GRANT owner_role TO admin_role WITH ADMIN OPTION;
GRANT USAGE ON SCHEMA develop TO admin_role WITH GRANT OPTION;
ALTER DEFAULT PRIVILEGES FOR ROLE owner_role IN SCHEMA develop
GRANT ALL ON TABLES TO admin_role;
/*
 * Dev – повний доступ до таблиць (без права створення обʼєктів)
 * */
CREATE ROLE dev_role WITH LOGIN;
GRANT owner_role TO dev_role WITH INHERIT FALSE;
GRANT USAGE ON SCHEMA develop TO dev_role;
ALTER DEFAULT PRIVILEGES FOR ROLE owner_role IN SCHEMA develop
GRANT ALL ON TABLES TO dev_role;
/*
 * App – доступ до CRUD для всіх таблиць
 * */
CREATE ROLE app_role WITH NOINHERIT LOGIN;
GRANT USAGE ON SCHEMA develop TO app_role;
ALTER DEFAULT PRIVILEGES FOR ROLE owner_role IN SCHEMA develop
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO app_role;
/*
 * Readonly – має право тільки на читання
 * Admin може додавати ролі до цієї групи
 * Admin не може перемикатися на readonly
 * */
CREATE ROLE readonly_role;
GRANT USAGE ON SCHEMA develop TO readonly_role;
ALTER DEFAULT PRIVILEGES FOR ROLE owner_role IN SCHEMA develop
GRANT SELECT ON TABLES TO readonly_role;
GRANT readonly_role TO admin_role WITH ADMIN OPTION, SET FALSE;

SET ROLE admin_role;
/*
 * Analyst – наслідує readonly, не може перемикатися на readonly
 * */
CREATE ROLE analyst_role WITH LOGIN;
GRANT readonly_role TO analyst_role WITH SET FALSE;



SET ROLE owner_role;



-- DDL
CREATE TABLE IF NOT EXISTS develop.customers (
    customer_id uuid PRIMARY KEY,
    name text NOT NULL,
    phone text UNIQUE,
    email text,
    created_at timestamptz DEFAULT now() NOT NULL
);

CREATE UNIQUE INDEX IF NOT EXISTS customers_lower_email_unique_idx ON develop.customers (lower(email));

CREATE TABLE IF NOT EXISTS develop.customer_addresses (
    address_id uuid PRIMARY KEY,
    customer_id uuid NOT NULL REFERENCES develop.customers (customer_id),
    address jsonb NOT NULL,
    is_default bool NOT NULL DEFAULT FALSE
);

CREATE UNIQUE INDEX IF NOT EXISTS customer_addresses_is_default_customer_unique_idx ON develop.customer_addresses (customer_id, is_default)
WHERE is_default;

CREATE INDEX IF NOT EXISTS customer_addresses_customer_id_idx ON develop.customer_addresses (customer_id);

CREATE TABLE IF NOT EXISTS develop.users (
    user_id uuid PRIMARY KEY,
    first_name text,
    last_name text,
    email text,
    phone text,
    created_at timestamptz DEFAULT now() NOT NULL
);

CREATE UNIQUE INDEX IF NOT EXISTS users_lower_email_unique_idx ON develop.users (lower(email));

CREATE TYPE develop.service_role AS ENUM ('admin', 'support', 'analyst', 'marketing');

CREATE TABLE IF NOT EXISTS develop.service_members (
    user_id uuid PRIMARY KEY REFERENCES develop.users (user_id),
    role develop.service_role NOT NULL
);

CREATE TYPE develop.partner_category AS ENUM ('food', 'shop', 'supermarket');

CREATE TABLE IF NOT EXISTS develop.partners (
    partner_id uuid PRIMARY KEY,
    created_by uuid NOT NULL REFERENCES develop.users (user_id),
    company_name text NOT NULL,
    category develop.partner_category NOT NULL,
    description text,
    image_url text,
    created_at timestamptz DEFAULT now() NOT NULL
);

CREATE UNIQUE INDEX IF NOT EXISTS partners_lower_name_unique_idx ON develop.partners (company_name);

CREATE INDEX IF NOT EXISTS parterns_category_idx ON develop.partners (category);

CREATE INDEX IF NOT EXISTS parterns_created_by_idx ON develop.partners (created_by);

CREATE TYPE develop.partner_role AS ENUM ('owner', 'partner_admin', 'regional_manager');

CREATE TABLE IF NOT EXISTS develop.partner_members (
    user_id uuid REFERENCES develop.users (user_id),
    partner_id uuid REFERENCES develop.partners (partner_id),
    role develop.partner_role NOT NULL,
    PRIMARY KEY (user_id, partner_id)
);

CREATE TABLE IF NOT EXISTS develop.partner_locations (
    location_id uuid PRIMARY KEY,
    partner_id uuid NOT NULL REFERENCES develop.partners (partner_id),
    address jsonb NOT NULL,
    schedule jsonb NOT NULL
);

-- FK index
CREATE INDEX IF NOT EXISTS partner_locations_partner_id_idx ON develop.partner_locations (partner_id);

CREATE TYPE develop.location_role AS ENUM ('location_manager');

CREATE TABLE IF NOT EXISTS develop.partner_location_members (
    user_id uuid REFERENCES develop.users (user_id),
    location_id uuid REFERENCES develop.partner_locations (location_id),
    role develop.location_role NOT NULL,
    PRIMARY KEY (user_id, location_id)
);

CREATE TABLE IF NOT EXISTS develop.favourite_partners (
    customer_id uuid REFERENCES develop.customers (customer_id),
    partner_id uuid REFERENCES develop.partners (partner_id),
    PRIMARY KEY (customer_id, partner_id)
);

CREATE TABLE IF NOT EXISTS develop.product_categories (
    category_id serial PRIMARY KEY,
    partner_id uuid NOT NULL REFERENCES develop.partners (partner_id),
    parent_id int REFERENCES develop.product_categories (category_id),
    name text NOT NULL,
    description text,
    image_url text,
    is_archived bool DEFAULT FALSE
);

-- FK index
CREATE INDEX IF NOT EXISTS partner_locations_partner_id_idx ON develop.partner_locations (partner_id);

CREATE TABLE IF NOT EXISTS develop.products (
--    product_key serial PRIMARY KEY,
    product_id uuid PRIMARY KEY,
    partner_id uuid NOT NULL REFERENCES develop.partners (partner_id),
    category_id int NOT NULL REFERENCES develop.product_categories (category_id),
    name text NOT NULL,
    details jsonb,
    image_url text,
    price numeric NOT NULL CHECK (price >= 0),
    is_individualy_orderable bool NOT NULL DEFAULT TRUE,
--    is_option bool NOT NULL DEFAULT FALSE,
    is_archived bool NOT NULL DEFAULT FALSE,
--    effective_from timestamptz DEFAULT now() NOT NULL,
--    effective_to timestamptz,
--    is_current bool NOT NULL,
    created_at timestamptz DEFAULT now() NOT NULL
);

-- FK index
CREATE INDEX IF NOT EXISTS products_partner_id_idx ON develop.products (partner_id);

CREATE INDEX IF NOT EXISTS products_category_id_idx ON develop.products (category_id);

CREATE TABLE IF NOT EXISTS develop.favourite_products (
    customer_id uuid REFERENCES develop.customers (customer_id),
    product_id uuid REFERENCES develop.products (product_id),
    PRIMARY KEY (customer_id, product_id)
);

CREATE TABLE IF NOT EXISTS develop.stock_items (
    item_id serial PRIMARY KEY,
    partner_id uuid REFERENCES develop.partners (partner_id),
    name text NOT NULL,
    units text NOT NULL CHECK (units IN ('pc', 'ml', 'g'))
);

CREATE INDEX IF NOT EXISTS stock_items_partner_id_idx ON develop.stock_items (partner_id);

CREATE TABLE IF NOT EXISTS develop.product_to_stock_items (
    product_id uuid REFERENCES develop.products (product_id),
    stock_item_id int REFERENCES develop.stock_items (item_id),
    required_quantity int NOT NULL CHECK (required_quantity >= 0),
    PRIMARY KEY (product_id, stock_item_id)
);

CREATE TABLE IF NOT EXISTS develop.stock_item_arrivals (
    arrival_id serial PRIMARY KEY,
    item_id int REFERENCES develop.stock_items (item_id),
    location_id uuid REFERENCES develop.partner_locations (location_id),
    quantity int NOT NULL CHECK (quantity >= 0),
    arrival_date date NOT NULL 
);

CREATE INDEX IF NOT EXISTS stock_item_arrivals_item_id_idx ON develop.stock_item_arrivals (item_id);
CREATE INDEX IF NOT EXISTS stock_item_arrivals_location_id_idx ON develop.stock_item_arrivals (location_id);

CREATE TABLE IF NOT EXISTS develop.product_option_groups (
    group_id serial PRIMARY KEY,
    name text NOT NULL,
    is_requried bool NOT NULL DEFAULT FALSE
);

CREATE TABLE IF NOT EXISTS develop.product_to_product_options (
    product_id uuid REFERENCES develop.products (product_id),
    option_for_id uuid REFERENCES develop.products (product_id),
    min_quantity int NOT NULL DEFAULT 0,
    max_quantity int,
    default_quantity int NOT NULL,
    price_override numeric CHECK (price_override >= 0),
    PRIMARY KEY (product_id, option_for_id)
);

CREATE TYPE develop.courier_status AS ENUM ('offline', 'online', 'available', 'busy', 'break');

CREATE TABLE IF NOT EXISTS develop.couriers (
    courier_id uuid PRIMARY KEY,
    first_name text NOT NULL,
    last_name text NOT NULL,
    phone text NOT NULL UNIQUE,
    driver_license text UNIQUE,
    status develop.courier_status NOT NULL,
    created_at timestamptz DEFAULT now() NOT NULL
);

CREATE TYPE develop.vehicle_type AS ENUM ('car', 'bicycle', 'motorbike', 'scooter');

CREATE TABLE IF NOT EXISTS develop.vehicles (
    vehicle_id serial PRIMARY KEY,
    partner_id uuid REFERENCES develop.partners (partner_id),
    type develop.vehicle_type NOT NULL,
    vehicle_number text,
    model text,
    created_at timestamptz DEFAULT now() NOT NULL
);

-- FK index
CREATE INDEX IF NOT EXISTS product_vehicles_partner_id_idx ON develop.vehicles (partner_id);

CREATE TABLE IF NOT EXISTS develop.courier_vehicles (
    vehicle_id serial REFERENCES develop.vehicles (vehicle_id),
    courier_id uuid REFERENCES develop.couriers (courier_id),
    assigned_at timestamptz,
    PRIMARY KEY (vehicle_id, courier_id, assigned_at)
);

CREATE TYPE develop.order_status AS ENUM ('created', 'preparing', 'ready', 'delivering', 'delivered', 'cancelled');

CREATE TABLE IF NOT EXISTS develop.orders (
    order_id uuid PRIMARY KEY,
    customer_id uuid NOT NULL REFERENCES develop.customers (customer_id),
    location_id uuid NOT NULL REFERENCES develop.partner_locations (location_id),
    recipient_name text,
    recipient_phone text,
    address jsonb NOT NULL,
    status develop.order_status NOT NULL DEFAULT 'created',
    subtotal numeric NOT NULL CHECK (subtotal >= 0),
    operational_fee numeric DEFAULT 0 CHECK (operational_fee >= 0),
    delivery_fee numeric DEFAULT 0 CHECK (delivery_fee >= 0),
    tips numeric DEFAULT 0 CHECK (tips >= 0),
    products_discount_total numeric DEFAULT 0 CHECK (products_discount_total >= 0),
    order_discount_total numeric DEFAULT 0 CHECK (order_discount_total >= 0),
    total numeric NOT NULL CHECK (total >= 0),
    courier_rating smallint,
    order_rating smallint,
    review text,
    delivered_at timestamptz,
    created_at timestamptz DEFAULT now() NOT NULL
);

-- FK index
CREATE INDEX IF NOT EXISTS orders_customer_id_idx ON develop.orders (customer_id);

CREATE INDEX IF NOT EXISTS orders_location_id_idx ON develop.orders (location_id);

CREATE TABLE IF NOT EXISTS develop.order_lines (
    order_line_id serial PRIMARY KEY,
    order_id uuid NOT NULL REFERENCES develop.orders (order_id),
    product_id uuid NOT NULL REFERENCES develop.products (product_id),
    quantity smallint NOT NULL CHECK (quantity > 0),
    unit_price numeric NOT NULL CHECK (unit_price >= 0),
    unit_discount numeric NOT NULL DEFAULT 0 CHECK (unit_discount >= 0),
    final_unit_price numeric NOT NULL CHECK (final_unit_price >= 0),
    name text NOT NULL,
    created_at timestamptz DEFAULT now() NOT NULL
);

-- FK index
CREATE INDEX IF NOT EXISTS order_lines_order_id_idx ON develop.order_lines (order_id);

CREATE INDEX IF NOT EXISTS order_lines_product_id_idx ON develop.order_lines (product_id);

CREATE TABLE IF NOT EXISTS develop.order_lines_to_product_options (
    order_line_id int REFERENCES develop.order_lines (order_line_id),
    option_for_id uuid,
    product_id uuid,
    quantity smallint NOT NULL CHECK (quantity > 0),
    price numeric NOT NULL CHECK (price >= 0),
    name text,
    PRIMARY KEY (order_line_id, option_for_id, product_id),
    FOREIGN KEY (option_for_id, product_id) REFERENCES develop.product_to_product_options (option_for_id, product_id)
);

CREATE TYPE develop.payment_method AS ENUM ('cash', 'credit_card');
CREATE TYPE develop.payment_status AS ENUM ('pending', 'paid');

CREATE TABLE IF NOT EXISTS develop.payments (
    order_id uuid PRIMARY KEY REFERENCES develop.orders (order_id),
    payment_method develop.payment_method NOT NULL,
    payment_status develop.payment_status NOT NULL,
    card_last4 char(4) NULL,
    amount numeric NOT NULL CHECK (amount >= 0),
    payed_at timestamptz,
    created_at timestamptz DEFAULT now() NOT NULL
);

CREATE INDEX IF NOT EXISTS payments_sum_idx ON develop.payments (amount);

CREATE TABLE IF NOT EXISTS develop.order_assignments (
    event_id serial PRIMARY KEY,
    order_id uuid NOT NULL REFERENCES develop.orders (order_id),
    courier_id uuid NOT NULL REFERENCES develop.couriers (courier_id),
    assigned_at timestamptz NOT NULL,
    unassigned_at timestamptz,
    reason text,
    CHECK (unassigned_at > assigned_at)
);

CREATE INDEX IF NOT EXISTS order_assignments_order_id_idx ON develop.order_assignments (order_id);

CREATE INDEX IF NOT EXISTS order_assignments_courier_id_idx ON develop.order_assignments (courier_id);

CREATE TYPE develop.courier_activity_state AS ENUM ('shift', 'waiting', 'returning', 'break');

CREATE TABLE IF NOT EXISTS develop.courier_activity (
    activity_id uuid PRIMARY KEY,
    courier_id uuid NOT NULL REFERENCES develop.couriers (courier_id),
    order_id uuid REFERENCES develop.orders (order_id),
    vehicle_id int REFERENCES develop.vehicles (vehicle_id),
    activity_type develop.courier_activity_state NOT NULL,
    start_at timestamptz NOT NULL,
    end_at timestamptz
);

-- FK index
CREATE INDEX IF NOT EXISTS courier_activity_courier_id_idx ON develop.courier_activity (courier_id);

CREATE INDEX IF NOT EXISTS courier_activity_order_id_idx ON develop.courier_activity (order_id);

CREATE INDEX IF NOT EXISTS courier_activity_vehicle_id_idx ON develop.courier_activity (vehicle_id);

CREATE TYPE develop.promotion_type AS ENUM ('discount', 'free_delivery', 'buy_x_get_y');
CREATE TYPE develop.discount_type AS ENUM ('percentage', 'fixed_amount');
CREATE TYPE develop.promotion_activation AS ENUM ('coupon', 'automatic');

CREATE TABLE IF NOT EXISTS develop.promotions (
    promotion_id serial PRIMARY KEY,
    name text NOT NULL,
    activation develop.promotion_activation NOT NULL,
    promo_type develop.promotion_type NOT NULL,
    discount_type develop.discount_type,
    discount_value numeric CHECK (discount_value >= 0),
    start_at timestamptz,
    end_at timestamptz,
    new_customer_only bool NOT NULL DEFAULT FALSE,
    min_order_price numeric CHECK (min_order_price >= 0),
    created_at timestamptz DEFAULT now() NOT NULL,
    CHECK (end_at > start_at)
);

CREATE TABLE IF NOT EXISTS develop.used_promotions (
    promotion_id int REFERENCES develop.promotions (promotion_id),
    customer_id uuid REFERENCES develop.customers (customer_id),
    order_id uuid REFERENCES develop.orders (order_id),
    used_at timestamptz NOT NULL,
    PRIMARY KEY (promotion_id, customer_id)
);

CREATE INDEX used_promotions_order_id_idx ON develop.used_promotions (order_id);

CREATE TABLE IF NOT EXISTS develop.promotion_to_products (
    promotion_id int REFERENCES develop.promotions (promotion_id),
    product_id uuid REFERENCES develop.products (product_id),
    PRIMARY KEY (promotion_id, product_id)
);

CREATE TABLE IF NOT EXISTS develop.promotion_to_partners (
    promotion_id int REFERENCES develop.promotions (promotion_id),
    partner_id uuid REFERENCES develop.partners (partner_id),
    PRIMARY KEY (promotion_id, partner_id)
);

CREATE TABLE IF NOT EXISTS develop.promotion_bundle_products (
    bundle_id serial PRIMARY KEY,
    product_id uuid REFERENCES develop.products (product_id),
    quantity int NOT NULL CHECK (quantity > 0)
);

CREATE TABLE IF NOT EXISTS develop.promotion_reward_products (
    reward_id serial PRIMARY KEY,
    product_id uuid REFERENCES develop.products (product_id),
    quantity int NOT NULL CHECK (quantity > 0)
);

CREATE TABLE IF NOT EXISTS develop.promotion_bundle_rewards (
    promotion_id int REFERENCES develop.promotions (promotion_id),
    bundle_id int REFERENCES develop.promotion_bundle_products (bundle_id),
    reward_id int REFERENCES develop.promotion_reward_products (reward_id),
    PRIMARY KEY (promotion_id, bundle_id, reward_id)
);

CREATE TABLE IF NOT EXISTS develop.order_promotions (
    order_id uuid REFERENCES develop.orders (order_id),
    promotion_id int REFERENCES develop.promotions (promotion_id),
    amount NUMERIC NOT NULL CHECK (amount >= 0),
    PRIMARY KEY (order_id, promotion_id)
);

CREATE TABLE IF NOT EXISTS develop.coupons (
    coupon_id uuid PRIMARY KEY,
    promotion_id int NOT NULL REFERENCES develop.promotions (promotion_id),
    code text NOT NULL,
    start_at timestamptz,
    end_at timestamptz,
    max_uses int DEFAULT 1 CHECK (max_uses >= 0),
    max_uses_per_customer int NOT NULL DEFAULT 1 CHECK (max_uses_per_customer >= 1),
    created_at timestamptz DEFAULT now() NOT NULL,
    CHECK (end_at > start_at)
);

CREATE INDEX coupons_promotion_id_idx ON develop.coupons (promotion_id);



