-- 006_add_payment_method.sql
-- Adds payment_method column to orders table for tracking payment type
-- This supports the mock payment system with card, cash_on_delivery, and mobile_money options

-- Add payment_method column to orders if it doesn't exist
DO $$ 
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'orders' AND column_name = 'payment_method'
  ) THEN
    ALTER TABLE orders ADD COLUMN payment_method text;
  END IF;
END $$;

-- Add delivery_name and delivery_address columns for storing delivery info
DO $$ 
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'orders' AND column_name = 'delivery_name'
  ) THEN
    ALTER TABLE orders ADD COLUMN delivery_name text;
  END IF;
  
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'orders' AND column_name = 'delivery_address'
  ) THEN
    ALTER TABLE orders ADD COLUMN delivery_address text;
  END IF;
END $$;

-- Update payments table to support mock payments
DO $$ 
BEGIN
  -- Add payment_method column to payments table
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'payments' AND column_name = 'payment_method'
  ) THEN
    ALTER TABLE payments ADD COLUMN payment_method text DEFAULT 'card';
  END IF;
  
  -- Add mock_payment_id for tracking mock transaction IDs
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'payments' AND column_name = 'mock_payment_id'
  ) THEN
    ALTER TABLE payments ADD COLUMN mock_payment_id text;
  END IF;
  
  -- Add is_mock flag to distinguish real vs mock payments
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'payments' AND column_name = 'is_mock'
  ) THEN
    ALTER TABLE payments ADD COLUMN is_mock boolean DEFAULT true;
  END IF;
END $$;

-- Add index for payment_method queries
CREATE INDEX IF NOT EXISTS idx_orders_payment_method ON orders(payment_method);
CREATE INDEX IF NOT EXISTS idx_orders_status ON orders(status);

-- Comment on the payment_method column
COMMENT ON COLUMN orders.payment_method IS 'Payment method used: card, cash_on_delivery, mobile_money';
COMMENT ON COLUMN orders.delivery_name IS 'Customer name for delivery';
COMMENT ON COLUMN orders.delivery_address IS 'Delivery address';
