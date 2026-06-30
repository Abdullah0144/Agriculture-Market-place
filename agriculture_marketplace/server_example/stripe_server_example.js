// Minimal Node/Express example to create a PaymentIntent for testing Stripe
// Usage:
// 1. Install: npm init -y && npm install express stripe body-parser
// 2. Set environment variable: STRIPE_SECRET_KEY=sk_test_... node stripe_server_example.js
// 3. POST /create-payment-intent with { amount, currency } to get { clientSecret }

const express = require('express');
const bodyParser = require('body-parser');
const fs = require('fs');
const path = require('path');

const app = express();

// We will parse JSON for the create-payment-intent route, but
// the /webhook endpoint needs the raw body for signature verification.
// See below where we mount a different parser for that route.

const stripeKey = process.env.STRIPE_SECRET_KEY;
if (!stripeKey) {
  console.error('Please set STRIPE_SECRET_KEY env variable');
  process.exit(1);
}

const Stripe = require('stripe');
const stripe = Stripe(stripeKey);

// For the create-payment-intent route we expect JSON bodies
app.use('/create-payment-intent', bodyParser.json());

app.post('/create-payment-intent', async (req, res) => {
  try {
    const { amount, currency = 'usd', metadata } = req.body || {};
    if (!amount) return res.status(400).send({ error: 'Missing amount' });

    const paymentIntent = await stripe.paymentIntents.create({
      amount: Math.round(amount * 100), // amount in cents
      currency,
      metadata: metadata || {integration_check: 'accept_a_payment'},
    });

    console.log(`Created PaymentIntent ${paymentIntent.id} for ${paymentIntent.amount} ${paymentIntent.currency}`);
    res.send({ clientSecret: paymentIntent.client_secret });
  } catch (err) {
    console.error('Error creating payment intent', err);
    res.status(500).send({ error: err.message });
  }
});

// Stripe webhooks require the raw body to validate the signature header.
// Mount a raw body parser for the /webhook endpoint only.
app.post('/webhook', bodyParser.raw({type: 'application/json'}), (req, res) => {
  const sig = req.headers['stripe-signature'];
  const webhookSecret = process.env.STRIPE_WEBHOOK_SECRET; // optional

  let event;
  try {
    if (webhookSecret) {
      // Verify the event by constructing it with the raw body and the webhook secret
      event = stripe.webhooks.constructEvent(req.body, sig, webhookSecret);
    } else {
      // No webhook secret configured — parse the JSON body directly (less secure, local testing only)
      event = JSON.parse(req.body.toString());
    }
  } catch (err) {
    console.error('⚠️  Webhook signature verification failed.', err.message);
    return res.status(400).send(`Webhook Error: ${err.message}`);
  }

  // Handle the event types you care about
  switch (event.type) {
    case 'payment_intent.succeeded': {
      const paymentIntent = event.data.object;
      console.log(`💰 PaymentIntent succeeded: ${paymentIntent.id} amount=${paymentIntent.amount}`);
      if (paymentIntent.metadata) {
        console.log('PaymentIntent metadata:', paymentIntent.metadata);
        if (paymentIntent.metadata.order_id) {
          console.log(`  -> associated order id: ${paymentIntent.metadata.order_id}`);
          // Here you would update your orders DB to mark order_id as paid.
        }
      }
      break;
    }
    case 'payment_intent.payment_failed': {
      const failedIntent = event.data.object;
      console.log(`❌ PaymentIntent failed: ${failedIntent.id}`);
      break;
    }
    default:
      console.log(`Unhandled event type ${event.type}`);
  }

  // Return a 200 response to acknowledge receipt of the event
  res.json({received: true});
});

// --- Simple orders store (file-backed) -------------------------------------------------
// This is a tiny helper to persist order mappings locally so you can test
// webhook flows end-to-end. Not for production use.
const ORDERS_FILE = path.resolve(__dirname, 'orders_store.json');

async function loadOrders() {
  try {
    const raw = await fs.promises.readFile(ORDERS_FILE, 'utf8');
    return JSON.parse(raw);
  } catch (e) {
    return {};
  }
}

async function saveOrders(store) {
  try {
    await fs.promises.writeFile(ORDERS_FILE, JSON.stringify(store, null, 2), 'utf8');
  } catch (e) {
    console.error('Failed to save orders store', e);
  }
}

// When creating a payment intent, if metadata.order_id is provided we
// record a lightweight order entry here so webhooks can update it later.
app.post('/create-payment-intent', bodyParser.json(), async (req, res) => {
  try {
    const { amount, currency = 'usd', metadata } = req.body || {};
    if (!amount) return res.status(400).send({ error: 'Missing amount' });

    const paymentIntent = await stripe.paymentIntents.create({
      amount: Math.round(amount * 100), // amount in cents
      currency,
      metadata: metadata || {integration_check: 'accept_a_payment'},
    });

    // Persist mapping if order_id present
    if (metadata && metadata.order_id) {
      const store = await loadOrders();
      store[metadata.order_id] = store[metadata.order_id] || {};
      store[metadata.order_id].orderId = metadata.order_id;
      store[metadata.order_id].amount = amount;
      store[metadata.order_id].currency = currency;
      store[metadata.order_id].paymentIntentId = paymentIntent.id;
      store[metadata.order_id].status = 'AwaitingPayment';
      store[metadata.order_id].createdAt = new Date().toISOString();
      await saveOrders(store);
      console.log(`Recorded local order mapping for ${metadata.order_id}`);
    }

    console.log(`Created PaymentIntent ${paymentIntent.id} for ${paymentIntent.amount} ${paymentIntent.currency}`);
    res.send({ clientSecret: paymentIntent.client_secret });
  } catch (err) {
    console.error('Error creating payment intent', err);
    res.status(500).send({ error: err.message });
  }
});

// Endpoint to view local stored orders (for testing)
app.get('/orders', async (req, res) => {
  const store = await loadOrders();
  res.json(store);
});

// Enhance webhook handler to update orders_store when metadata.order_id present
// We re-register the webhook handling route to reuse the raw parser above.
app.post('/webhook', bodyParser.raw({type: 'application/json'}), async (req, res) => {
  const sig = req.headers['stripe-signature'];
  const webhookSecret = process.env.STRIPE_WEBHOOK_SECRET; // optional

  let event;
  try {
    if (webhookSecret) {
      event = stripe.webhooks.constructEvent(req.body, sig, webhookSecret);
    } else {
      event = JSON.parse(req.body.toString());
    }
  } catch (err) {
    console.error('⚠️  Webhook signature verification failed.', err.message);
    return res.status(400).send(`Webhook Error: ${err.message}`);
  }

  // Handle relevant events and update local store when order_id present
  switch (event.type) {
    case 'payment_intent.succeeded': {
      const paymentIntent = event.data.object;
      console.log(`💰 Webhook: PaymentIntent succeeded: ${paymentIntent.id}`);
      if (paymentIntent.metadata && paymentIntent.metadata.order_id) {
        const oid = paymentIntent.metadata.order_id;
        const store = await loadOrders();
        store[oid] = store[oid] || {};
        store[oid].status = 'Paid';
        store[oid].paidAt = new Date().toISOString();
        store[oid].paymentIntentId = paymentIntent.id;
        await saveOrders(store);
        console.log(`Updated local order ${oid} -> Paid`);
      }
      break;
    }
    case 'payment_intent.payment_failed': {
      const paymentIntent = event.data.object;
      console.log(`❌ Webhook: PaymentIntent failed: ${paymentIntent.id}`);
      if (paymentIntent.metadata && paymentIntent.metadata.order_id) {
        const oid = paymentIntent.metadata.order_id;
        const store = await loadOrders();
        store[oid] = store[oid] || {};
        store[oid].status = 'PaymentFailed';
        store[oid].paymentIntentId = paymentIntent.id;
        await saveOrders(store);
        console.log(`Updated local order ${oid} -> PaymentFailed`);
      }
      break;
    }
    default:
      console.log(`Webhook received: ${event.type}`);
  }

  res.json({received: true});
});

const PORT = process.env.PORT || 4242;
app.listen(PORT, () => console.log(`Stripe example server running on ${PORT}`));
