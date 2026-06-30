# Orders Setup Guide for Supabase

This guide explains how to set up the orders functionality in your Supabase project and common edge cases handled by the app.

## Required Database Tables

The orders feature requires these tables in your Supabase database:

### 1. Orders Table
```sql
CREATE TABLE IF NOT EXISTS orders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE SET NULL,
  status text NOT NULL DEFAULT 'pending',
  total numeric(12,2) NOT NULL DEFAULT 0,
  currency text NOT NULL DEFAULT 'usd',
  payment_id text,  -- Stores payment reference (can be UUID or string)
  metadata jsonb DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  paid_at timestamptz
);

-- Index for faster user queries
CREATE INDEX IF NOT EXISTS idx_orders_user_id ON orders(user_id);
CREATE INDEX IF NOT EXISTS idx_orders_status ON orders(status);
CREATE INDEX IF NOT EXISTS idx_orders_created_at ON orders(created_at DESC);
```

### 2. Order Items Table
```sql
CREATE TABLE IF NOT EXISTS order_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id uuid NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  product_id uuid REFERENCES products(id) ON DELETE SET NULL,
  product_key text,  -- Alternative identifier for products
  title text,
  price numeric(10,2) NOT NULL DEFAULT 0,
  quantity integer NOT NULL DEFAULT 1,
  metadata jsonb DEFAULT '{}'::jsonb
);

-- Index for faster order item queries
CREATE INDEX IF NOT EXISTS idx_order_items_order_id ON order_items(order_id);
```

### 3. Trigger for Updated Timestamp
```sql
-- Create function if it doesn't exist
CREATE OR REPLACE FUNCTION set_timestamp()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger for orders table
DROP TRIGGER IF EXISTS orders_set_timestamp ON orders;
CREATE TRIGGER orders_set_timestamp 
  BEFORE UPDATE ON orders 
  FOR EACH ROW 
  EXECUTE FUNCTION set_timestamp();
```

## Row Level Security (RLS) Policies

Enable RLS and create appropriate policies:

```sql
-- Enable RLS
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE order_items ENABLE ROW LEVEL SECURITY;

-- Orders policies
CREATE POLICY "Users can view their own orders" ON orders
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own orders" ON orders
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own orders" ON orders
  FOR UPDATE USING (auth.uid() = user_id);

-- Order items policies
CREATE POLICY "Users can view their own order items" ON order_items
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM orders 
      WHERE orders.id = order_items.order_id 
      AND orders.user_id = auth.uid()
    )
  );

CREATE POLICY "Users can insert their own order items" ON order_items
  FOR INSERT WITH CHECK (
    EXISTS (
      SELECT 1 FROM orders 
      WHERE orders.id = order_items.order_id 
      AND orders.user_id = auth.uid()
    )
  );
```

## Quick Setup (Run All at Once)

Copy and paste this entire script into your Supabase SQL Editor:

```sql
-- ORDERS SETUP SCRIPT
-- Run this in Supabase SQL Editor

-- 1. Create orders table
CREATE TABLE IF NOT EXISTS orders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE SET NULL,
  status text NOT NULL DEFAULT 'pending',
  total numeric(12,2) NOT NULL DEFAULT 0,
  currency text NOT NULL DEFAULT 'usd',
  payment_id text,
  metadata jsonb DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  paid_at timestamptz
);

-- 2. Create order_items table
CREATE TABLE IF NOT EXISTS order_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id uuid NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  product_id uuid REFERENCES products(id) ON DELETE SET NULL,
  product_key text,
  title text,
  price numeric(10,2) NOT NULL DEFAULT 0,
  quantity integer NOT NULL DEFAULT 1,
  metadata jsonb DEFAULT '{}'::jsonb
);

-- 3. Create indexes
CREATE INDEX IF NOT EXISTS idx_orders_user_id ON orders(user_id);
CREATE INDEX IF NOT EXISTS idx_orders_status ON orders(status);
CREATE INDEX IF NOT EXISTS idx_order_items_order_id ON order_items(order_id);

-- 4. Create timestamp trigger
CREATE OR REPLACE FUNCTION set_timestamp()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS orders_set_timestamp ON orders;
CREATE TRIGGER orders_set_timestamp 
  BEFORE UPDATE ON orders 
  FOR EACH ROW 
  EXECUTE FUNCTION set_timestamp();

-- 5. Enable RLS
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE order_items ENABLE ROW LEVEL SECURITY;

-- 6. Create RLS policies (drop if exist first to avoid conflicts)
DROP POLICY IF EXISTS "Users can view their own orders" ON orders;
DROP POLICY IF EXISTS "Users can insert their own orders" ON orders;
DROP POLICY IF EXISTS "Users can update their own orders" ON orders;
DROP POLICY IF EXISTS "Users can view their own order items" ON order_items;
DROP POLICY IF EXISTS "Users can insert their own order items" ON order_items;

CREATE POLICY "Users can view their own orders" ON orders
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own orders" ON orders
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own orders" ON orders
  FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users can view their own order items" ON order_items
  FOR SELECT USING (
    EXISTS (SELECT 1 FROM orders WHERE orders.id = order_items.order_id AND orders.user_id = auth.uid())
  );

CREATE POLICY "Users can insert their own order items" ON order_items
  FOR INSERT WITH CHECK (
    EXISTS (SELECT 1 FROM orders WHERE orders.id = order_items.order_id AND orders.user_id = auth.uid())
  );

-- Done!
SELECT 'Orders setup complete!' as result;
```

## Order Statuses

The app supports these order statuses:

| Status | Description |
|--------|-------------|
| `pending` | Order created, awaiting payment |
| `awaiting_payment` | Cash on Delivery orders |
| `paid` | Payment received |
| `processing` | Order being prepared |
| `shipped` | Order shipped |
| `delivered` | Order delivered |
| `cancelled` | Order cancelled |

## Edge Cases Handled

The app now handles these edge cases:

1. **Empty cart checkout** - Prevents checkout with no items
2. **Invalid order status** - Validates status values
3. **Concurrent operations** - Prevents double-submission
4. **Missing user authentication** - Checks auth before operations
5. **Network errors** - Shows user-friendly error messages
6. **Product unavailability** - Handles deleted products gracefully
7. **Cancel restrictions** - Cannot cancel shipped/delivered orders
8. **Session expiration** - Prompts re-login when needed

## Testing the Flow

1. **Demo Mode**: The app works without Supabase (demo mode)
2. **With Supabase**:
   - Sign up/login
   - Add items to cart
   - Go to checkout
   - Enter delivery details
   - Choose payment method (use card 4242 4242 4242 4242 for success)
   - View order in "My Orders"

## Troubleshooting

### "Failed to create order" error
- Check if the `orders` and `order_items` tables exist
- Verify RLS policies are correctly set up
- Check Supabase connection in the app

### Orders not showing
- Ensure user is logged in
- Check the `orders` RLS policy allows SELECT for the user
- Verify the order was created with the correct `user_id`

### Cannot cancel order
- Orders can only be cancelled if status is `pending` or `awaiting_payment`
- Shipped/delivered orders cannot be cancelled

### Payment_id column issues
If you get errors about the `payment_id` column type:
```sql
-- Change payment_id to text if needed
ALTER TABLE orders ALTER COLUMN payment_id TYPE text;
```
