# Project Structure

```
crypto-pos/
├── android/                      # Android-specific files
├── ios/                          # iOS-specific files
├── lib/                          # Main Flutter application code
│   ├── main.dart                 # Application entry point
│   ├── models/                   # Data models
│   │   ├── merchant.dart         # Merchant model
│   │   ├── transaction.dart      # Transaction model
│   │   ├── product.dart          # Product model
│   │   └── wallet.dart           # Wallet model
│   ├── services/                 # Business logic services
│   │   ├── auth_service.dart     # Authentication service
│   │   ├── blockchain_service.dart    # Blockchain interaction
│   │   ├── wallet_service.dart   # Wallet management
│   │   ├── database_service.dart # SQLite database
│   │   └── smart_contract_service.dart # Smart contract calls
│   ├── providers/                # State management (Provider)
│   │   ├── auth_provider.dart    # Authentication state
│   │   ├── transaction_provider.dart  # Transaction state
│   │   └── wallet_provider.dart  # Wallet state
│   └── screens/                  # UI screens
│       ├── login_screen.dart     # Login/Register screen
│       ├── dashboard_screen.dart # Main dashboard
│       ├── transaction_screen.dart    # Transactions list
│       ├── wallet_screen.dart    # Wallet management
│       └── settings_screen.dart  # Settings
├── contracts/                    # Solidity smart contracts
│   ├── POSPayment.sol           # Payment processing contract
│   ├── MerchantRegistry.sol     # Merchant management contract
│   └── README.md                # Contract documentation
├── test/                        # Unit and widget tests
├── assets/                      # Images, icons, fonts
│   ├── images/
│   └── icons/
├── pubspec.yaml                 # Flutter dependencies
├── .gitignore                   # Git ignore rules
├── README.md                    # Main documentation
├── SETUP.md                     # Setup instructions
└── LICENSE                      # MIT License
```

## Directory Details

### `/lib`
Main application source code written in Dart/Flutter.

#### `/lib/models`
Data models representing business entities:
- **merchant.dart**: Merchant account information
- **transaction.dart**: Transaction details with blockchain info
- **product.dart**: Product catalog items
- **wallet.dart**: Cryptocurrency wallet information

#### `/lib/services`
Business logic and external service integrations:
- **auth_service.dart**: Firebase authentication, 2FA, biometrics
- **blockchain_service.dart**: Web3 integration, blockchain queries
- **wallet_service.dart**: Wallet generation, imports, balance checks
- **database_service.dart**: SQLite operations for local storage
- **smart_contract_service.dart**: Smart contract interaction

#### `/lib/providers`
State management using Provider pattern:
- **auth_provider.dart**: Authentication state and user session
- **transaction_provider.dart**: Transaction list and operations
- **wallet_provider.dart**: Wallet management and balances

#### `/lib/screens`
User interface screens:
- **login_screen.dart**: Authentication UI
- **dashboard_screen.dart**: Main app screen with analytics
- **transaction_screen.dart**: Transaction history and new payments
- **wallet_screen.dart**: Wallet list and management
- **settings_screen.dart**: App settings and configuration

### `/contracts`
Solidity smart contracts for blockchain:
- **POSPayment.sol**: Core payment processing logic
- **MerchantRegistry.sol**: Merchant verification and registry

### `/test`
Testing files:
- Unit tests for services
- Widget tests for UI
- Integration tests

### `/assets`
Static resources:
- Images and logos
- Icons
- Fonts (if custom fonts used)

## Key Files

### `pubspec.yaml`
Flutter project configuration:
- Dependencies
- Assets
- App metadata

### `main.dart`
Application entry point:
- Firebase initialization
- Provider setup
- Material App configuration
- Routing

### `.gitignore`
Files to exclude from version control:
- Build artifacts
- IDE files
- Environment variables
- Private keys

### `README.md`
Comprehensive project documentation:
- Overview and features
- Installation guide
- Usage instructions
- Team information

### `SETUP.md`
Detailed setup instructions:
- Prerequisites
- Step-by-step configuration
- Troubleshooting

## Data Flow

```
User Input (UI)
    ↓
Provider (State Management)
    ↓
Service (Business Logic)
    ↓
External Services (Firebase, Blockchain, SQLite)
    ↓
Data Models
    ↓
Provider (Update State)
    ↓
UI (Re-render)
```

## Technology Stack

### Frontend
- **Framework**: Flutter
- **Language**: Dart
- **UI**: Material Design 3
- **Charts**: fl_chart
- **QR**: qr_flutter

### State Management
- **Pattern**: Provider
- **Packages**: provider

### Backend Services
- **Authentication**: Firebase Auth
- **Database**: SQLite (local), Firestore (cloud)
- **Storage**: Flutter Secure Storage

### Blockchain
- **Library**: web3dart
- **Network**: Ethereum (Sepolia testnet)
- **Smart Contracts**: Solidity 0.8.19

## Code Organization Principles

1. **Separation of Concerns**: Models, Services, Providers, UI are separate
2. **Single Responsibility**: Each file has one clear purpose
3. **Dependency Injection**: Services injected into Providers
4. **State Management**: Centralized in Providers
5. **Reusability**: Common widgets and utilities extracted

## File Naming Conventions

- **Models**: `noun.dart` (e.g., `transaction.dart`)
- **Services**: `noun_service.dart` (e.g., `auth_service.dart`)
- **Providers**: `noun_provider.dart` (e.g., `wallet_provider.dart`)
- **Screens**: `noun_screen.dart` (e.g., `login_screen.dart`)
- **Widgets**: `_widget_name.dart` for private widgets

## Import Structure

```dart
// Flutter/Dart imports
import 'package:flutter/material.dart';

// Package imports
import 'package:provider/provider.dart';

// Local imports
import '../models/transaction.dart';
import '../services/blockchain_service.dart';
```

---

This structure promotes:
- ✅ Clean code organization
- ✅ Easy navigation
- ✅ Scalability
- ✅ Maintainability
- ✅ Team collaboration
