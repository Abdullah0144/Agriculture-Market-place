-- Row Level Security (RLS) policies for Supabase
-- Run this after 001_init.sql to enable security

-- Enable RLS on all tables
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE favorites ENABLE ROW LEVEL SECURITY;
ALTER TABLE carts ENABLE ROW LEVEL SECURITY;
ALTER TABLE cart_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE order_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE conversations ENABLE ROW LEVEL SECURITY;
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;

-- Products policies
-- Anyone can read products
DO $do$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policy WHERE polname = 'Products are viewable by everyone') THEN
    EXECUTE $$CREATE POLICY "Products are viewable by everyone" ON products
      FOR SELECT USING (true);$$;
  END IF;
END;
$do$;

-- Only authenticated users can insert products
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policy WHERE polname = 'Users can insert their own products') THEN
    EXECUTE $$CREATE POLICY "Users can insert their own products" ON products
      FOR INSERT WITH CHECK (auth.uid() = farmer_id);$$;
  END IF;
END;
$$;

-- Users can update their own products
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policy WHERE polname = 'Users can update their own products') THEN
    EXECUTE $$CREATE POLICY "Users can update their own products" ON products
      FOR UPDATE USING (auth.uid() = farmer_id);$$;
  END IF;
END;
$$;

-- Users can delete their own products
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policy WHERE polname = 'Users can delete their own products') THEN
    EXECUTE $$CREATE POLICY "Users can delete their own products" ON products
      FOR DELETE USING (auth.uid() = farmer_id);$$;
  END IF;
END;
$$;

-- Favorites policies
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policy WHERE polname = 'Users can view their own favorites') THEN
    EXECUTE $$CREATE POLICY "Users can view their own favorites" ON favorites
      FOR SELECT USING (auth.uid() = user_id);$$;
  END IF;
END;
$$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policy WHERE polname = 'Users can insert their own favorites') THEN
    EXECUTE $$CREATE POLICY "Users can insert their own favorites" ON favorites
      FOR INSERT WITH CHECK (auth.uid() = user_id);$$;
  END IF;
END;
$$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policy WHERE polname = 'Users can delete their own favorites') THEN
    EXECUTE $$CREATE POLICY "Users can delete their own favorites" ON favorites
      FOR DELETE USING (auth.uid() = user_id);$$;
  END IF;
END;
$$;

-- Carts policies
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policy WHERE polname = 'Users can view their own cart') THEN
    EXECUTE $$CREATE POLICY "Users can view their own cart" ON carts
      FOR SELECT USING (auth.uid() = user_id);$$;
  END IF;
END;
$$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policy WHERE polname = 'Users can insert their own cart') THEN
    EXECUTE $$CREATE POLICY "Users can insert their own cart" ON carts
      FOR INSERT WITH CHECK (auth.uid() = user_id);$$;
  END IF;
END;
$$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policy WHERE polname = 'Users can update their own cart') THEN
    EXECUTE $$CREATE POLICY "Users can update their own cart" ON carts
      FOR UPDATE USING (auth.uid() = user_id);$$;
  END IF;
END;
$$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policy WHERE polname = 'Users can delete their own cart') THEN
    EXECUTE $$CREATE POLICY "Users can delete their own cart" ON carts
      FOR DELETE USING (auth.uid() = user_id);$$;
  END IF;
END;
$$;

-- Cart items policies
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policy WHERE polname = 'Users can view their own cart items') THEN
    EXECUTE $$CREATE POLICY "Users can view their own cart items" ON cart_items
      FOR SELECT USING (
        EXISTS (
          SELECT 1 FROM carts WHERE carts.id = cart_items.cart_id AND carts.user_id = auth.uid()
        )
      );$$;
  END IF;
END;
$$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policy WHERE polname = 'Users can insert their own cart items') THEN
    EXECUTE $$CREATE POLICY "Users can insert their own cart items" ON cart_items
      FOR INSERT WITH CHECK (
        EXISTS (
          SELECT 1 FROM carts WHERE carts.id = cart_items.cart_id AND carts.user_id = auth.uid()
        )
      );$$;
  END IF;
END;
$$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policy WHERE polname = 'Users can update their own cart items') THEN
    EXECUTE $$CREATE POLICY "Users can update their own cart items" ON cart_items
      FOR UPDATE USING (
        EXISTS (
          SELECT 1 FROM carts WHERE carts.id = cart_items.cart_id AND carts.user_id = auth.uid()
        )
      );$$;
  END IF;
END;
$$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policy WHERE polname = 'Users can delete their own cart items') THEN
    EXECUTE $$CREATE POLICY "Users can delete their own cart items" ON cart_items
      FOR DELETE USING (
        EXISTS (
          SELECT 1 FROM carts WHERE carts.id = cart_items.cart_id AND carts.user_id = auth.uid()
        )
      );$$;
  END IF;
END;
$$;

-- Orders policies
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policy WHERE polname = 'Users can view their own orders') THEN
    EXECUTE $$CREATE POLICY "Users can view their own orders" ON orders
      FOR SELECT USING (auth.uid() = user_id);$$;
  END IF;
END;
$$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policy WHERE polname = 'Users can insert their own orders') THEN
    EXECUTE $$CREATE POLICY "Users can insert their own orders" ON orders
      FOR INSERT WITH CHECK (auth.uid() = user_id);$$;
  END IF;
END;
$$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policy WHERE polname = 'Users can update their own orders') THEN
    EXECUTE $$CREATE POLICY "Users can update their own orders" ON orders
      FOR UPDATE USING (auth.uid() = user_id);$$;
  END IF;
END;
$$;

-- Order items policies
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policy WHERE polname = 'Users can view their own order items') THEN
    EXECUTE $$CREATE POLICY "Users can view their own order items" ON order_items
      FOR SELECT USING (
        EXISTS (
          SELECT 1 FROM orders WHERE orders.id = order_items.order_id AND orders.user_id = auth.uid()
        )
      );$$;
  END IF;
END;
$$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policy WHERE polname = 'Users can insert their own order items') THEN
    EXECUTE $$CREATE POLICY "Users can insert their own order items" ON order_items
      FOR INSERT WITH CHECK (
        EXISTS (
          SELECT 1 FROM orders WHERE orders.id = order_items.order_id AND orders.user_id = auth.uid()
        )
      );$$;
  END IF;
END;
$$;

-- Payments policies
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policy WHERE polname = 'Users can view their own payments') THEN
    EXECUTE $$CREATE POLICY "Users can view their own payments" ON payments
      FOR SELECT USING (
        EXISTS (
          SELECT 1 FROM orders WHERE orders.id = payments.order_id AND orders.user_id = auth.uid()
        )
      );$$;
  END IF;
END;
$$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policy WHERE polname = 'Users can insert their own payments') THEN
    EXECUTE $$CREATE POLICY "Users can insert their own payments" ON payments
      FOR INSERT WITH CHECK (
        EXISTS (
          SELECT 1 FROM orders WHERE orders.id = payments.order_id AND orders.user_id = auth.uid()
        )
      );$$;
  END IF;
END;
$$;

-- User profiles policies
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policy WHERE polname = 'Users can view all profiles') THEN
    EXECUTE $$CREATE POLICY "Users can view all profiles" ON user_profiles
      FOR SELECT USING (true);$$;
  END IF;
END;
$$;

-- Allow profile creation during signup (even without confirmed email)
-- This policy allows inserts when the ID matches the authenticated user
-- OR allows service role to insert (for signup flow)
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policy WHERE polname = 'Users can insert their own profile') THEN
    EXECUTE $$CREATE POLICY "Users can insert their own profile" ON user_profiles
      FOR INSERT WITH CHECK (
        auth.uid() = id OR 
        auth.uid() IS NULL OR
        EXISTS (SELECT 1 FROM auth.users WHERE auth.users.id = user_profiles.id)
      );$$;
  END IF;
END;
$$;

-- Users can update their own profile
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policy WHERE polname = 'Users can update their own profile') THEN
    EXECUTE $$CREATE POLICY "Users can update their own profile" ON user_profiles
      FOR UPDATE USING (auth.uid() = id);$$;
  END IF;
END;
$$;

-- Conversations policies
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policy WHERE polname = 'Users can view their own conversations') THEN
    EXECUTE $$CREATE POLICY "Users can view their own conversations" ON conversations
      FOR SELECT USING (auth.uid() = user1_id OR auth.uid() = user2_id);$$;
  END IF;
END;
$$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policy WHERE polname = 'Users can create conversations') THEN
    EXECUTE $$CREATE POLICY "Users can create conversations" ON conversations
      FOR INSERT WITH CHECK (auth.uid() = user1_id OR auth.uid() = user2_id);$$;
  END IF;
END;
$$;

-- Messages policies
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policy WHERE polname = 'Users can view messages in their conversations') THEN
    EXECUTE $$CREATE POLICY "Users can view messages in their conversations" ON messages
      FOR SELECT USING (
        EXISTS (
          SELECT 1 FROM conversations 
          WHERE conversations.id = messages.conversation_id 
          AND (conversations.user1_id = auth.uid() OR conversations.user2_id = auth.uid())
        )
      );$$;
  END IF;
END;
$$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policy WHERE polname = 'Users can send messages') THEN
    EXECUTE $$CREATE POLICY "Users can send messages" ON messages
      FOR INSERT WITH CHECK (auth.uid() = sender_id);$$;
  END IF;
END;
$$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policy WHERE polname = 'Users can update their own messages') THEN
    EXECUTE $$CREATE POLICY "Users can update their own messages" ON messages
      FOR UPDATE USING (auth.uid() = sender_id);$$;
  END IF;
END;
$$;

