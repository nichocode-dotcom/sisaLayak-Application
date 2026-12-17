-- ============================================================================
-- SisaLayak Database Schema (PostgreSQL / Supabase)
-- ============================================================================
-- Mencakup tabel relasional, constraint integritas, Row Level Security (RLS),
-- serta fungsi RPC atomik untuk pemesanan, pembatalan, dan verifikasi QR.

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 1. ENUM TYPES
DO $$ BEGIN
    CREATE TYPE user_role AS ENUM ('buyer', 'merchant');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE bundle_category AS ENUM ('roti_kue', 'nasi_lauk', 'minuman', 'jajanan_pasar');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE order_status AS ENUM ('CONFIRMED', 'COMPLETED', 'CANCELLED', 'EXPIRED');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- 2. TABLES
CREATE TABLE IF NOT EXISTS profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    full_name TEXT NOT NULL,
    phone TEXT,
    role user_role NOT NULL DEFAULT 'buyer',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS stores (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    owner_id UUID NOT NULL UNIQUE REFERENCES profiles(id) ON DELETE CASCADE,
    store_name TEXT NOT NULL,
    address TEXT NOT NULL,
    latitude DOUBLE PRECISION NOT NULL,
    longitude DOUBLE PRECISION NOT NULL,
    close_time TIME NOT NULL,
    logo_url TEXT,
    is_open BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS food_bundles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    store_id UUID NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    category bundle_category NOT NULL,
    description TEXT,
    image_url TEXT,
    original_price INTEGER NOT NULL CHECK (original_price > 0),
    discounted_price INTEGER NOT NULL CHECK (discounted_price > 0 AND discounted_price < original_price),
    stock_total INTEGER NOT NULL CHECK (stock_total >= 0),
    stock_available INTEGER NOT NULL CHECK (stock_available >= 0 AND stock_available <= stock_total),
    pickup_start_at TIMESTAMPTZ NOT NULL,
    pickup_end_at TIMESTAMPTZ NOT NULL CHECK (pickup_end_at > pickup_start_at),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    buyer_id UUID NOT NULL REFERENCES profiles(id) ON DELETE RESTRICT,
    store_id UUID NOT NULL REFERENCES stores(id) ON DELETE RESTRICT,
    bundle_id UUID NOT NULL REFERENCES food_bundles(id) ON DELETE RESTRICT,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    total_price INTEGER NOT NULL CHECK (total_price > 0),
    status order_status NOT NULL DEFAULT 'CONFIRMED',
    payment_method TEXT NOT NULL DEFAULT 'PAY_AT_STORE',
    qr_token TEXT NOT NULL UNIQUE,
    pickup_code CHAR(6) NOT NULL UNIQUE,
    expires_at TIMESTAMPTZ NOT NULL,
    verified_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. INDEXES
CREATE INDEX IF NOT EXISTS idx_food_bundles_store_id ON food_bundles(store_id);
CREATE INDEX IF NOT EXISTS idx_food_bundles_active ON food_bundles(is_active, stock_available, pickup_end_at);
CREATE INDEX IF NOT EXISTS idx_orders_buyer_id ON orders(buyer_id);
CREATE INDEX IF NOT EXISTS idx_orders_store_id ON orders(store_id);
CREATE INDEX IF NOT EXISTS idx_orders_status ON orders(status);

-- 4. ATOMIC RPC FUNCTIONS

-- 4a. Create Order (Mencegah race condition saat stok sisa 1)
CREATE OR REPLACE FUNCTION create_order_atomic(
    p_bundle_id UUID,
    p_quantity INTEGER,
    p_payment_method TEXT DEFAULT 'PAY_AT_STORE'
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    v_buyer_id UUID := auth.uid();
    v_bundle RECORD;
    v_order_id UUID;
    v_qr_token TEXT;
    v_pickup_code CHAR(6);
    v_total_price INTEGER;
BEGIN
    IF v_buyer_id IS NULL THEN
        RAISE EXCEPTION 'UNAUTHORIZED: Pengguna belum terautentikasi';
    END IF;

    IF p_quantity <= 0 THEN
        RAISE EXCEPTION 'BAD_REQUEST: Jumlah pesanan minimal 1';
    END IF;

    -- Kunci baris paket agar transaksi konkuren menunggu giliran
    SELECT fb.*, s.is_open
    INTO v_bundle
    FROM food_bundles fb
    JOIN stores s ON s.id = fb.store_id
    WHERE fb.id = p_bundle_id
    FOR UPDATE OF fb;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'NOT_FOUND: Paket makanan tidak ditemukan';
    END IF;

    IF NOT v_bundle.is_active OR NOT v_bundle.is_open THEN
        RAISE EXCEPTION 'CONFLICT: Paket atau gerai sedang tidak aktif';
    END IF;

    IF NOW() > v_bundle.pickup_end_at THEN
        RAISE EXCEPTION 'GONE: Batas waktu pengambilan paket sudah berakhir';
    END IF;

    IF v_bundle.stock_available < p_quantity THEN
        RAISE EXCEPTION 'CONFLICT: Stok paket tidak mencukupi';
    END IF;

    -- Kurangi stok
    UPDATE food_bundles
    SET stock_available = stock_available - p_quantity,
        updated_at = NOW()
    WHERE id = p_bundle_id;

    -- Generate token QR & kode 6 karakter
    v_qr_token := 'SLY-' || UPPER(SUBSTRING(REPLACE(gen_random_uuid()::TEXT, '-', '') FROM 1 FOR 16));
    v_pickup_code := UPPER(SUBSTRING(MD5(gen_random_uuid()::TEXT) FROM 1 FOR 6));
    v_total_price := v_bundle.discounted_price * p_quantity;

    INSERT INTO orders (
        buyer_id, store_id, bundle_id, quantity, total_price,
        status, payment_method, qr_token, pickup_code, expires_at
    )
    VALUES (
        v_buyer_id, v_bundle.store_id, p_bundle_id, p_quantity, v_total_price,
        'CONFIRMED', p_payment_method, v_qr_token, v_pickup_code, v_bundle.pickup_end_at
    )
    RETURNING id INTO v_order_id;

    RETURN jsonb_build_object(
        'order_id', v_order_id,
        'status', 'CONFIRMED',
        'quantity', p_quantity,
        'total_price', v_total_price,
        'qr_token', v_qr_token,
        'pickup_code', v_pickup_code,
        'expires_at', v_bundle.pickup_end_at
    );
END;
$$;

-- 4b. Cancel Order (Mengembalikan stok secara atomik)
CREATE OR REPLACE FUNCTION cancel_order_atomic(p_order_id UUID)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    v_buyer_id UUID := auth.uid();
    v_order RECORD;
BEGIN
    SELECT * INTO v_order
    FROM orders
    WHERE id = p_order_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'NOT_FOUND: Pesanan tidak ditemukan';
    END IF;

    IF v_order.buyer_id <> v_buyer_id THEN
        RAISE EXCEPTION 'FORBIDDEN: Anda tidak berhak membatalkan pesanan ini';
    END IF;

    IF v_order.status <> 'CONFIRMED' THEN
        RAISE EXCEPTION 'CONFLICT: Pesanan tidak dapat dibatalkan karena berstatus %', v_order.status;
    END IF;

    IF NOW() > v_order.expires_at THEN
        UPDATE orders SET status = 'EXPIRED', updated_at = NOW() WHERE id = p_order_id;
        RAISE EXCEPTION 'GONE: Batas waktu pengambilan sudah berakhir';
    END IF;

    UPDATE orders
    SET status = 'CANCELLED', updated_at = NOW()
    WHERE id = p_order_id;

    UPDATE food_bundles
    SET stock_available = LEAST(stock_total, stock_available + v_order.quantity),
        updated_at = NOW()
    WHERE id = v_order.bundle_id;

    RETURN jsonb_build_object(
        'order_id', p_order_id,
        'status', 'CANCELLED'
    );
END;
$$;

-- 4c. Verify QR Code / Pickup Code (Oleh Penjual)
CREATE OR REPLACE FUNCTION verify_order_qr(p_code TEXT)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    v_merchant_id UUID := auth.uid();
    v_order RECORD;
BEGIN
    SELECT o.*, s.owner_id, p.full_name AS buyer_name, fb.title AS bundle_title
    INTO v_order
    FROM orders o
    JOIN stores s ON s.id = o.store_id
    JOIN profiles p ON p.id = o.buyer_id
    JOIN food_bundles fb ON fb.id = o.bundle_id
    WHERE o.qr_token = TRIM(p_code) OR UPPER(o.pickup_code) = UPPER(TRIM(p_code))
    FOR UPDATE OF o;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'NOT_FOUND: Kode QR atau kode pengambilan tidak terdaftar';
    END IF;

    IF v_order.owner_id <> v_merchant_id THEN
        RAISE EXCEPTION 'FORBIDDEN: Kode ini bukan milik gerai Anda';
    END IF;

    IF v_order.status = 'COMPLETED' THEN
        RAISE EXCEPTION 'CONFLICT: Kode sudah pernah digunakan pada %', v_order.verified_at;
    END IF;

    IF v_order.status <> 'CONFIRMED' THEN
        RAISE EXCEPTION 'CONFLICT: Pesanan berstatus % dan tidak dapat diambil', v_order.status;
    END IF;

    IF NOW() > v_order.expires_at THEN
        UPDATE orders SET status = 'EXPIRED', updated_at = NOW() WHERE id = v_order.id;
        RAISE EXCEPTION 'GONE: Pesanan sudah kedaluwarsa';
    END IF;

    UPDATE orders
    SET status = 'COMPLETED',
        verified_at = NOW(),
        updated_at = NOW()
    WHERE id = v_order.id;

    RETURN jsonb_build_object(
        'order_id', v_order.id,
        'buyer_name', v_order.buyer_name,
        'bundle_title', v_order.bundle_title,
        'quantity', v_order.quantity,
        'total_price', v_order.total_price,
        'status', 'COMPLETED',
        'verified_at', NOW()
    );
END;
$$;

-- 5. ROW LEVEL SECURITY (RLS)
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE stores ENABLE ROW LEVEL SECURITY;
ALTER TABLE food_bundles ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;

-- Profiles
CREATE POLICY "Users can read own profile" ON profiles
    FOR SELECT USING (auth.uid() = id);
CREATE POLICY "Users can update own profile" ON profiles
    FOR UPDATE USING (auth.uid() = id);

-- Stores
CREATE POLICY "Anyone can view open stores" ON stores
    FOR SELECT USING (is_open = TRUE OR owner_id = auth.uid());
CREATE POLICY "Merchant manages own store" ON stores
    FOR ALL USING (owner_id = auth.uid());

-- Food Bundles
CREATE POLICY "Anyone can view active bundles" ON food_bundles
    FOR SELECT USING (
        is_active = TRUE
        OR EXISTS (SELECT 1 FROM stores s WHERE s.id = food_bundles.store_id AND s.owner_id = auth.uid())
    );
CREATE POLICY "Merchant manages own bundles" ON food_bundles
    FOR ALL USING (
        EXISTS (SELECT 1 FROM stores s WHERE s.id = food_bundles.store_id AND s.owner_id = auth.uid())
    );

-- Orders
CREATE POLICY "Buyer reads own orders" ON orders
    FOR SELECT USING (buyer_id = auth.uid());
CREATE POLICY "Merchant reads store orders" ON orders
    FOR SELECT USING (
        EXISTS (SELECT 1 FROM stores s WHERE s.id = orders.store_id AND s.owner_id = auth.uid())
    );