# School Finance Portal

A school financial management application built with Flutter and Dart, designed to simplify tuition management, financial transactions, reporting, and administrative workflows.

This repository contains a standalone demonstration of a finance management system originally developed for an educational institution. The demonstration uses fictional school branding and synthetic financial records to protect institutional and personal information.

## Overview

The application centralizes school financial operations into a single interface, reducing reliance on spreadsheets and manual record-keeping.

The demonstration operates under the fictional institution **Alderwick Academy**.

## Screenshots

[![Dashboard showing income, expenses, fee collection and overdue payment alerts](docs/screenshots/dashboard.png)](docs/screenshots/dashboard.png)

| Student fees and balances | Ledger and transaction details |
| --- | --- |
| [![Student list with tuition payments, discounts and outstanding fees](docs/screenshots/students.png)](docs/screenshots/students.png) | [![Monthly ledger with a selected transfer between two accounts](docs/screenshots/ledger.png)](docs/screenshots/ledger.png) |

## Features

- **Financial Dashboard** — Overview of financial activity, income, expenses, and outstanding balances.
- **Student Management** — Manage student financial profiles and payment records.
- **Tuition Management** — Track tuition fees, payments, outstanding balances, and overpayments.
- **Transaction Ledger** — Record and review financial transactions and account transfers.
- **Financial Reporting** — Review financial performance and transaction history.
- **Role-Based Access Control** — Demonstrate different administrative roles and permission levels.
- **Audit Trail** — Track financial operations and administrative activity.
- **Responsive Interface** — Support desktop and mobile screen sizes.

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | User interface and application framework |
| Dart | Application logic and data models |
| Flutter Web | Browser-based application |
| Flutter Test | Automated unit and widget testing |
| Git | Version control |

## Architecture

The application is organized around three main layers:

- **Presentation Layer:** Screens, reusable widgets, dashboards, forms, and navigation.
- **Business Logic Layer:** Financial calculations, transaction processing, tuition management, and permission handling.
- **Data Layer:** Synthetic student records, financial transactions, and demonstration data.

The demonstration runs independently of the original production infrastructure.

## Getting Started

### Prerequisites

- Flutter SDK
- Google Chrome
- Git

### Installation

Clone the repository:

```bash
git clone https://github.com/misosoup005/school_finance_demo.git
cd school_finance_demo
```

Install the dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run -d chrome --web-port=3000
```

The application will be available at `http://localhost:3000`.

## Testing

Run the automated test suite:

```bash
flutter test
```

Run static code analysis:

```bash
flutter analyze
```

The test suite covers financial calculations, transaction handling, permission behavior, and user interface functionality.

## My Contribution

I contributed to the development and maintenance of the original financial management system as part of a broader initiative to digitalize school administrative operations.

My responsibilities included:

- Developing financial management interfaces and administrative workflows.
- Implementing tuition tracking and financial reporting functionality.
- Maintaining and improving existing application features.
- Identifying and resolving software issues.
- Supporting staff in adopting digital administrative tools.
- Translating operational requirements into practical software solutions.

AI-assisted development tools were used during development, debugging, and refactoring.

## Data Privacy and Authentication

This repository is intended for educational and portfolio demonstration purposes.

- All school branding is fictional.
- All student, staff, and financial records are synthetic.
- Production credentials and service endpoints are excluded.
- Original institutional Git history is not included.
- The demonstration is disconnected from production infrastructure.

The role-switching functionality is exclusive to this portfolio demonstration. It allows users to explore different permission levels without creating an account.

The original production application requires authenticated login using authorized staff accounts. Production credentials, authentication configuration, institutional data, and backend connections are excluded from this repository.

The demo's financial records are client-side and reset on reload. Repository-level permission checks protect demo workflows from accidental unauthorized actions, not from a modified browser client. Full JSON backups are restricted to the demo administrator and are unencrypted; use fictional records only. CSV imports are limited to 2 MB and 5,000 data rows. Generated files and exported records are excluded from Git.

## Future Improvements

- Optional backend integration with secure authentication for the standalone demo.
- Expanded automated test coverage.
- Additional financial reporting and visualization.
- Improved accessibility and responsive layouts.
- Continuous integration and automated deployment.

## Author

**Kaung Zaw Hein**

B.Sc. Information Engineering Student  
Technical University of Munich

[GitHub](https://github.com/misosoup005)