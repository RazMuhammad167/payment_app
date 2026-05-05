# Neuro App Internship - Payment App

A Flutter payment and e-commerce demo app built for the Neuro App Internship.

The project focuses on a clean Dart/Flutter implementation with MVVM-style organization, product browsing, cart management, checkout flow, payment handling, order tracking, and reviews.

## Features

- Product catalog and product details
- Cart and checkout flow
- Address and order summary screens
- Payment flow using Stripe-related services
- Order history and order details
- Product reviews and ratings
- Local persistence with shared preferences
- Provider-based state management

## Project Structure

```text
lib/
  core/          Shared constants, theme, utilities, and bootstrap logic
  data/          Models, repositories, and services
  viewmodels/    App state and business logic
  views/         App screens and pages
  widgets/       Reusable UI components
```

## Getting Started

Install dependencies:

```bash
flutter pub get
```

Analyze the project:

```bash
flutter analyze
```

Run the app:

```bash
flutter run
```

## Notes

- This repository is configured to keep the focus on Dart and Flutter app code.
- Android builds require Java/JDK to be configured correctly with `JAVA_HOME`.
- Stripe payment flows may require valid publishable keys and backend payment intent support.
