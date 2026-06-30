-- 007_farmer_order_policies.sql
-- REQUIRED: Run this in Supabase SQL Editor to allow farmers to see orders
-- Go to: Supabase Dashboard > SQL Editor > New Query > Paste this > Run

-- ============================================
-- STEP 1: Fix ORDER_ITEMS - Allow farmers to see items with their products
-- ============================================

-- Drop existing restrictive policy
DROP POLICY IF EXISTS "Users can view their own order items" ON order_items;
DROP POLICY IF EXISTS "Users can view order items for their orders or their products" ON order_items;

-- Create new policy: customers see their order items, farmers see items with their products
CREATE POLICY "Users can view order items" ON order_items
  FOR SELECT USING (
    -- Customer: can see items in their orders
    EXISTS (
      SELECT 1 FROM orders
      WHERE orders.id = order_items.order_id
      AND orders.user_id = auth.uid()
    )
    OR
    -- Farmer: can see items that are their products
    EXISTS (
      SELECT 1 FROM products
      WHERE products.id = order_items.product_id
      AND products.farmer_id = auth.uid()
    )
  );

-- ============================================
-- STEP 2: Fix ORDERS - Allow farmers to see orders containing their products
-- ============================================

-- Drop existing restrictive policies
DROP POLICY IF EXISTS "Users can view their own orders" ON orders;
DROP POLICY IF EXISTS "Users can view their own orders or orders with their products" ON orders;

-- Create new SELECT policy
CREATE POLICY "Users can view relevant orders" ON orders
  FOR SELECT USING (
    -- Customer: can see their own orders
    auth.uid() = user_id
    OR
    -- Farmer: can see orders that have their products
    EXISTS (
      SELECT 1 FROM order_items oi
      JOIN products p ON oi.product_id = p.id
      WHERE oi.order_id = orders.id
      AND p.farmer_id = auth.uid()
    )
  );

-- Drop existing update policy
DROP POLICY IF EXISTS "Users can update their own orders" ON orders;
DROP POLICY IF EXISTS "Users can update their own orders or orders with their products" ON orders;

-- Create new UPDATE policy (farmers need to accept/decline orders)
CREATE POLICY "Users can update relevant orders" ON orders
  FOR UPDATE USING (
    auth.uid() = user_id
    OR
    EXISTS (
      SELECT 1 FROM order_items oi
      JOIN products p ON oi.product_id = p.id
      WHERE oi.order_id = orders.id
      AND p.farmer_id = auth.uid()
    )
  );

-- ============================================
-- VERIFY: Run this to check policies are applied
-- ============================================
-- SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual
-- FROM pg_policies 
-- WHERE tablename IN ('orders', 'order_items');
