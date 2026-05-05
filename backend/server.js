require('dotenv').config();

const cors = require('cors');
const express = require('express');
const nodemailer = require('nodemailer');
const Stripe = require('stripe');

const app = express();
app.use(cors());
app.use(express.json());

const port = process.env.PORT || 3000;
const stripe = process.env.STRIPE_SECRET_KEY
  ? new Stripe(process.env.STRIPE_SECRET_KEY)
  : null;

const hasMailerConfig =
  process.env.SMTP_HOST &&
  process.env.SMTP_PORT &&
  process.env.SMTP_USER &&
  process.env.SMTP_PASS;

const transporter = hasMailerConfig
  ? nodemailer.createTransport({
      host: process.env.SMTP_HOST,
      port: Number(process.env.SMTP_PORT),
      secure: String(process.env.SMTP_SECURE).toLowerCase() === 'true',
      auth: {
        user: process.env.SMTP_USER,
        pass: process.env.SMTP_PASS,
      },
    })
  : null;

app.get('/health', (_, res) => {
  res.json({
    ok: true,
    stripeConfigured: Boolean(stripe),
    mailConfigured: Boolean(transporter),
  });
});

app.post('/create-payment-intent', async (req, res) => {
  try {
    if (!stripe) {
      return res.status(400).json({
        error: 'Stripe secret key is not configured.',
      });
    }

    const {
      amount,
      currency = 'usd',
      customerName = '',
      customerEmail = '',
      orderId = '',
    } = req.body || {};

    if (!amount || Number(amount) < 50) {
      return res.status(400).json({
        error: 'Amount must be at least 50 cents.',
      });
    }

    const paymentIntent = await stripe.paymentIntents.create({
      amount: Number(amount),
      currency,
      automatic_payment_methods: {
        enabled: true,
      },
      receipt_email: customerEmail || undefined,
      description: orderId
        ? `payment_app order ${orderId}`
        : 'payment_app direct payment',
      metadata: {
        customerName,
        customerEmail,
        orderId,
      },
    });

    return res.json({
      paymentIntentId: paymentIntent.id,
      clientSecret: paymentIntent.client_secret,
    });
  } catch (error) {
    return res.status(500).json({
      error: error.message || 'Unable to create payment intent.',
    });
  }
});

app.post('/send-order-confirmation', async (req, res) => {
  try {
    if (!transporter) {
      return res.status(400).json({
        error: 'SMTP configuration is missing.',
      });
    }

    const {
      orderId,
      customerName = 'Customer',
      customerEmail,
      deliveryAddress = '',
      total = 0,
      items = [],
    } = req.body || {};

    if (!customerEmail) {
      return res.status(400).json({
        error: 'customerEmail is required.',
      });
    }

    const itemLines = items
      .map((item) => `- ${item.title} x${item.quantity} = $${Number(item.total || 0).toFixed(2)}`)
      .join('\n');

    await transporter.sendMail({
      from: process.env.MAIL_FROM || process.env.SMTP_USER,
      to: customerEmail,
      subject: `payment_app order ${orderId} confirmation`,
      text: [
        `Hi ${customerName},`,
        '',
        'Thanks for your order with payment_app.',
        `Order ID: ${orderId}`,
        `Total: $${Number(total).toFixed(2)}`,
        `Delivery address: ${deliveryAddress}`,
        '',
        'Items:',
        itemLines || '- No items provided',
      ].join('\n'),
    });

    return res.json({
      success: true,
      message: 'Confirmation email sent.',
    });
  } catch (error) {
    return res.status(500).json({
      error: error.message || 'Unable to send confirmation email.',
    });
  }
});

app.listen(port, () => {
  console.log(`payment_app backend listening on port ${port}`);
});
