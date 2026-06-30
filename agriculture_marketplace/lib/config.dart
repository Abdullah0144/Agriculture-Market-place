// ignore_for_file: constant_identifier_names
// Configuration placeholders for sensitive keys.
// Set `STRIPE_PUBLISHABLE_KEY` to your test publishable key when integrating Stripe.
// Set `BACKEND_URL` to your local or remote backend that creates PaymentIntents.
// Set `SUPABASE_URL` and `SUPABASE_ANON_KEY` from your Supabase project settings.

const String? STRIPE_PUBLISHABLE_KEY = null; // e.g. 'pk_test_...'
const String? BACKEND_URL =
    null; // e.g. 'http://10.0.2.2:4242' or 'http://localhost:4242'

// Supabase Configuration
// Get these from your Supabase project: https://app.supabase.com/project/_/settings/api
const String SUPABASE_URL =
    'https://onnvcfwdzafvyibdwwyr.supabase.co'; // e.g. 'https://your-project.supabase.co'
const String SUPABASE_ANON_KEY ='eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9ubnZjZndkemFmdnlpYmR3d3lyIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjU4OTY2ODgsImV4cCI6MjA4MTQ3MjY4OH0.25O_pKjhJJ8jXKozlCTzLbzhcqdZTa-6r_PcPIYhAAA'; // e.g. 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...'
