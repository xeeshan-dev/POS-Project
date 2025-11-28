# Crypto POS - Flutter-Based Point of Sale System

A comprehensive Flutter-based Point of Sale (POS) system with cryptocurrency payment integration, built with blockchain technology for secure, transparent transactions.

![Flutter](https://img.shields.io/badge/Flutter-3.0+-blue.svg)
![Dart](https://img.shields.io/badge/Dart-3.0+-blue.svg)
![Solidity](https://img.shields.io/badge/Solidity-0.8.19-orange.svg)
![License](https://img.shields.io/badge/License-MIT-green.svg)

## 📋 Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Architecture](#architecture)
- [Installation](#installation)
- [Configuration](#configuration)
- [Usage](#usage)
- [Smart Contracts](#smart-contracts)
- [Testing](#testing)
- [Team](#team)
- [License](#license)

## 🎯 Overview

Crypto POS is a modern Point of Sale solution that bridges traditional commerce with cryptocurrency payments. Built with Flutter for cross-platform compatibility and Solidity smart contracts for secure blockchain transactions.

### Vision
To create a secure, scalable, and user-friendly POS application that allows merchants to accept cryptocurrency payments alongside traditional methods.

### Problem Statement
Current POS systems rarely support blockchain transactions. Available crypto-based POS systems are often costly, complex, or region-restricted. Merchants need an easy-to-use, secure, and accessible POS solution.

## ✨ Features

### Core Features
- 🔐 **Secure Authentication** - Email/password with 2FA support
- 👤 **Biometric Authentication** - Fingerprint and Face ID
- 💳 **Multi-Wallet Support** - MetaMask, Trust Wallet, Coinbase, Custom wallets
- 🔗 **Blockchain Integration** - Ethereum and other EVM-compatible networks
- 💰 **Real-time Transactions** - Live blockchain transaction monitoring
- 📊 **Merchant Dashboard** - Revenue analytics and insights
- 💾 **Dual Storage** - Local SQLite + Cloud Firebase
- 🌐 **Multi-currency Support** - Crypto and fiat currencies
- 📱 **Cross-platform** - iOS and Android support

### Security Features
- End-to-end encryption
- Secure key storage
- Two-factor authentication (2FA)
- Biometric authentication
- Transaction verification

### Smart Contract Features
- Secure payment processing
- Automatic settlement
- Refund capabilities
- Transaction verification
- Merchant registry

## 🏗️ Architecture

### Frontend (Flutter)
```
lib/
├── main.dart                 # Application entry point
├── models/                   # Data models
│   ├── merchant.dart
│   ├── transaction.dart
│   ├── product.dart
│   └── wallet.dart
├── services/                 # Business logic services
│   ├── auth_service.dart
│   ├── blockchain_service.dart
│   ├── wallet_service.dart
│   ├── database_service.dart
│   └── smart_contract_service.dart
├── providers/                # State management
│   ├── auth_provider.dart
│   ├── transaction_provider.dart
│   └── wallet_provider.dart
└── screens/                  # UI screens
    ├── login_screen.dart
    ├── dashboard_screen.dart
    ├── transaction_screen.dart
    ├── wallet_screen.dart
    └── settings_screen.dart
```

### Backend (Smart Contracts)
```
contracts/
├── POSPayment.sol           # Main payment processing
└── MerchantRegistry.sol     # Merchant management
```

### Technology Stack

#### Frontend
- **Framework**: Flutter 3.0+
- **Language**: Dart 3.0+
- **State Management**: Provider
- **Database**: SQLite, Firebase
- **Authentication**: Firebase Auth
- **Blockchain**: Web3dart

#### Backend
- **Smart Contracts**: Solidity 0.8.19
- **Blockchain**: Ethereum (EVM-compatible)
- **Network**: Sepolia Testnet (development)

#### Tools
- **Version Control**: Git/GitHub
- **IDE**: VS Code, Android Studio
- **Testing**: Flutter Test, Truffle

## 📦 Installation

### Prerequisites

1. **Flutter SDK** (3.0 or higher)
   ```bash
   flutter --version
   ```

2. **Android Studio / Xcode** (for mobile development)

3. **Node.js** (for smart contract deployment)
   ```bash
   npm install -g truffle
   ```

### Setup Steps

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/crypto-pos.git
   cd crypto-pos
   ```

2. **Install Flutter dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase**
   - Create a Firebase project at [Firebase Console](https://console.firebase.google.com)
   - Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
   - Place them in their respective directories
   - Run:
     ```bash
     flutterfire configure
     ```

4. **Set up environment variables**
   Create a `.env` file in the root directory:
   ```env
   INFURA_API_KEY=your_infura_key
   CONTRACT_ADDRESS=your_contract_address
   FIREBASE_API_KEY=your_firebase_key
   ```

5. **Deploy Smart Contracts** (Optional - for development)
   ```bash
   cd contracts
   truffle compile
   truffle migrate --network sepolia
   ```

6. **Run the application**
   ```bash
   flutter run
   ```

## ⚙️ Configuration

### Blockchain Configuration

Update the RPC URL in `lib/services/blockchain_service.dart`:
```dart
BlockchainService({String? rpcUrl})
    : _rpcUrl = rpcUrl ?? 'https://sepolia.infura.io/v3/YOUR_INFURA_KEY'
```

### Network Selection

Supported networks:
- Ethereum Mainnet
- Ethereum Sepolia Testnet (default)
- Polygon
- Binance Smart Chain

### Firebase Configuration

1. Enable Email/Password authentication in Firebase Console
2. Set up Firestore database
3. Configure security rules

## 🚀 Usage

### For Merchants

1. **Registration**
   - Open the app
   - Click "Register"
   - Enter business details and wallet address
   - Complete registration

2. **Wallet Setup**
   - Navigate to Wallets tab
   - Generate new wallet or import existing
   - Your wallet will be ready to receive payments

3. **Accept Payments**
   - Go to Transactions tab
   - Click "New Transaction"
   - Enter amount and customer wallet
   - Transaction will be processed on blockchain

4. **Monitor Transactions**
   - View real-time transaction status
   - Check transaction history
   - Monitor wallet balance

5. **View Analytics**
   - Dashboard shows revenue charts
   - Track confirmed vs pending transactions
   - Monitor total balance

### For Developers

#### Adding New Features

1. **Create Model**
   ```dart
   // lib/models/your_model.dart
   class YourModel {
     final String id;
     final String name;
     // ... fields
   }
   ```

2. **Create Service**
   ```dart
   // lib/services/your_service.dart
   class YourService {
     Future<void> yourMethod() async {
       // Implementation
     }
   }
   ```

3. **Create Provider**
   ```dart
   // lib/providers/your_provider.dart
   class YourProvider with ChangeNotifier {
     // State management
   }
   ```

4. **Create Screen**
   ```dart
   // lib/screens/your_screen.dart
   class YourScreen extends StatelessWidget {
     // UI implementation
   }
   ```

## 📜 Smart Contracts

### POSPayment Contract

Main contract for payment processing:

```solidity
function processPayment(address merchantAddress, string memory orderId) 
    external payable
```

Features:
- Process payments
- Refund transactions
- Withdraw funds
- Verify payments

### MerchantRegistry Contract

Merchant management:

```solidity
function registerMerchant(string memory businessName, string memory email) 
    external
```

Features:
- Register merchants
- Verify merchants
- Manage merchant status

### Contract Deployment

1. **Compile**
   ```bash
   truffle compile
   ```

2. **Deploy to Testnet**
   ```bash
   truffle migrate --network sepolia
   ```

3. **Verify**
   ```bash
   truffle run verify POSPayment --network sepolia
   ```

## 🧪 Testing

### Unit Tests
```bash
flutter test
```

### Integration Tests
```bash
flutter test integration_test/
```

### Smart Contract Tests
```bash
cd contracts
truffle test
```

### Widget Tests
```bash
flutter test test/widget_test.dart
```

## 📱 Deployment

### Android

1. **Generate keystore**
   ```bash
   keytool -genkey -v -keystore crypto-pos.keystore -alias crypto-pos -keyalg RSA -keysize 2048 -validity 10000
   ```

2. **Build APK**
   ```bash
   flutter build apk --release
   ```

3. **Build App Bundle**
   ```bash
   flutter build appbundle
   ```

### iOS

1. **Configure signing**
   - Open `ios/Runner.xcworkspace` in Xcode
   - Set up signing certificates

2. **Build**
   ```bash
   flutter build ios --release
   ```

## 📊 Project Timeline

- **Week 1-2**: Requirement gathering & research ✅
- **Week 3-4**: Flutter application development ✅
- **Week 5-6**: System design & database integration ✅
- **Week 7**: Smart contract planning ✅
- **Week 8-9**: Smart contract development & wallet integration ✅
- **Week 10**: Testing & deployment 🚀

## 👥 Team

**Group Members:**
- **Zishan Sher** (2023-KIU-BS4190)
- **Faheem Ali** (2023-KIU-BS4135)
- **Saqlain Mushtaq** (2023-KIU-BS4169)
- **Sarir Karim** (2023-KIU-BS4615)
- **Alibaz Nabi** (2023-KIU-BS4597)

## 🔒 Security

### Best Practices

1. **Never commit private keys** to version control
2. **Use environment variables** for sensitive data
3. **Enable 2FA** for all accounts
4. **Regular security audits** of smart contracts
5. **Encrypt sensitive data** at rest and in transit

### Reporting Security Issues

Please report security vulnerabilities to: security@cryptopos.com

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🤝 Contributing

Contributions are welcome! Please read our [Contributing Guidelines](CONTRIBUTING.md) first.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📞 Support

For support and questions:
- Email: support@cryptopos.com
- Documentation: [docs.cryptopos.com](https://docs.cryptopos.com)
- Issues: [GitHub Issues](https://github.com/yourusername/crypto-pos/issues)

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Ethereum community for blockchain tools
- Firebase for backend services
- All contributors and supporters

## 📚 Additional Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Web3dart Documentation](https://pub.dev/packages/web3dart)
- [Solidity Documentation](https://docs.soliditylang.org)
- [Firebase Documentation](https://firebase.google.com/docs)

---

**Made with ❤️ by the Crypto POS Team**
