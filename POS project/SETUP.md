# Setup Guide

This guide will help you set up the Crypto POS project on your local machine.

## Prerequisites

Before you begin, ensure you have the following installed:

### Required Software

1. **Flutter SDK** (3.0 or higher)
   - Download from: https://flutter.dev/docs/get-started/install
   - Add Flutter to your PATH
   - Verify installation: `flutter doctor`

2. **Dart SDK** (comes with Flutter)
   - Verify: `dart --version`

3. **Android Studio** (for Android development)
   - Download from: https://developer.android.com/studio
   - Install Android SDK
   - Install Android Emulator

4. **Xcode** (for iOS development - macOS only)
   - Download from App Store
   - Install Command Line Tools

5. **Node.js and npm** (for smart contract tools)
   - Download from: https://nodejs.org/
   - Verify: `node --version` and `npm --version`

6. **Git**
   - Download from: https://git-scm.com/
   - Verify: `git --version`

### Optional Tools

- **VS Code** with Flutter extension
- **Chrome** for web development
- **Truffle** for smart contract development: `npm install -g truffle`

## Step-by-Step Setup

### 1. Clone the Repository

```bash
git clone https://github.com/yourusername/crypto-pos.git
cd crypto-pos
```

### 2. Install Flutter Dependencies

```bash
flutter pub get
```

If you encounter any errors, run:
```bash
flutter clean
flutter pub get
```

### 3. Set Up Firebase

#### 3.1 Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Click "Add Project"
3. Follow the setup wizard
4. Enable Google Analytics (optional)

#### 3.2 Add Android App

1. In Firebase Console, click "Add app" → Android
2. Register app with package name: `com.cryptopos.app` (or your package)
3. Download `google-services.json`
4. Place it in `android/app/`

#### 3.3 Add iOS App (if developing for iOS)

1. In Firebase Console, click "Add app" → iOS
2. Register app with bundle ID
3. Download `GoogleService-Info.plist`
4. Place it in `ios/Runner/`

#### 3.4 Configure Firebase

Install FlutterFire CLI:
```bash
dart pub global activate flutterfire_cli
```

Configure Firebase for your project:
```bash
flutterfire configure
```

Follow the prompts to select your Firebase project.

#### 3.5 Enable Authentication

1. In Firebase Console, go to Authentication
2. Click "Get Started"
3. Enable "Email/Password" sign-in method

#### 3.6 Set Up Firestore

1. In Firebase Console, go to Firestore Database
2. Click "Create Database"
3. Start in test mode (for development)
4. Choose a location

### 4. Configure Blockchain

#### 4.1 Get Infura API Key

1. Go to [Infura](https://infura.io/)
2. Sign up / Log in
3. Create new project
4. Copy the Project ID (API Key)

#### 4.2 Create Environment File

Create a `.env` file in the root directory:

```env
# Blockchain Configuration
INFURA_API_KEY=your_infura_project_id
ETHEREUM_NETWORK=sepolia
CONTRACT_ADDRESS=0x...

# Firebase Configuration (if needed)
FIREBASE_API_KEY=your_firebase_api_key
```

**Important**: Add `.env` to `.gitignore` (already done)

#### 4.3 Update Blockchain Service

Edit `lib/services/blockchain_service.dart`:

```dart
BlockchainService({String? rpcUrl})
    : _rpcUrl = rpcUrl ?? 'https://sepolia.infura.io/v3/YOUR_INFURA_KEY' {
  _client = Web3Client(_rpcUrl, Client());
}
```

Replace `YOUR_INFURA_KEY` with your actual Infura API key.

### 5. Deploy Smart Contracts (Optional)

If you want to deploy your own smart contracts:

#### 5.1 Install Truffle

```bash
npm install -g truffle
```

#### 5.2 Install Dependencies

```bash
cd contracts
npm init -y
npm install @openzeppelin/contracts
```

#### 5.3 Configure Truffle

Create `truffle-config.js`:

```javascript
const HDWalletProvider = require('@truffle/hdwallet-provider');
require('dotenv').config();

module.exports = {
  networks: {
    sepolia: {
      provider: () => new HDWalletProvider(
        process.env.PRIVATE_KEY,
        `https://sepolia.infura.io/v3/${process.env.INFURA_API_KEY}`
      ),
      network_id: 11155111,
      gas: 5500000,
    }
  },
  compilers: {
    solc: {
      version: "0.8.19"
    }
  }
};
```

#### 5.4 Deploy Contracts

```bash
truffle compile
truffle migrate --network sepolia
```

After deployment, update the contract addresses in your Flutter app.

### 6. Run the Application

#### Android
```bash
flutter run
```

#### iOS (macOS only)
```bash
flutter run -d ios
```

#### Web
```bash
flutter run -d chrome
```

## Verification Steps

Run Flutter doctor to check setup:
```bash
flutter doctor -v
```

Ensure all checkmarks are green for your target platform.

## Common Issues and Solutions

### Issue: Flutter doctor shows issues

**Solution**: Follow the specific instructions provided by `flutter doctor`

### Issue: Firebase not initializing

**Solution**: 
- Verify `google-services.json` / `GoogleService-Info.plist` are in correct locations
- Run `flutterfire configure` again
- Check Firebase Console settings

### Issue: Web3dart connection errors

**Solution**:
- Verify Infura API key is correct
- Check network connectivity
- Ensure RPC URL is correct

### Issue: Build errors on Android

**Solution**:
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

### Issue: CocoaPods issues on iOS

**Solution**:
```bash
cd ios
pod deintegrate
pod install
cd ..
flutter run
```

### Issue: Package conflicts

**Solution**:
```bash
flutter clean
rm pubspec.lock
flutter pub get
```

## Testing the Setup

### 1. Test Authentication

1. Run the app
2. Create a test account
3. Verify you can log in

### 2. Test Wallet Generation

1. Navigate to Wallets tab
2. Generate a new wallet
3. Verify wallet appears in list

### 3. Test Database

1. Create some test transactions
2. Close and reopen app
3. Verify data persists

## Next Steps

After successful setup:

1. **Read the Documentation**: Check `README.md` for features and usage
2. **Explore the Code**: Familiarize yourself with the project structure
3. **Run Tests**: Execute `flutter test` to ensure everything works
4. **Customize**: Modify the app to fit your needs

## Getting Help

If you encounter issues:

1. Check the [README.md](README.md) for documentation
2. Search existing [GitHub Issues](https://github.com/yourusername/crypto-pos/issues)
3. Create a new issue with:
   - Error messages
   - Steps to reproduce
   - Your environment details (`flutter doctor -v`)

## Security Reminders

⚠️ **Important Security Notes**:

1. **Never commit**:
   - `.env` file
   - Private keys
   - API keys
   - `google-services.json` (in production)

2. **For Production**:
   - Use environment variables
   - Enable Firebase security rules
   - Use secure storage for keys
   - Enable 2FA for all services

3. **Smart Contracts**:
   - Audit before mainnet deployment
   - Test thoroughly on testnets
   - Use multi-signature wallets for admin functions

## Development Workflow

Recommended workflow:

1. Create a feature branch
2. Make changes
3. Test locally
4. Run tests: `flutter test`
5. Check for errors: `flutter analyze`
6. Format code: `flutter format .`
7. Commit and push
8. Create pull request

## Additional Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Firebase Documentation](https://firebase.google.com/docs)
- [Web3dart Documentation](https://pub.dev/packages/web3dart)
- [Solidity Documentation](https://docs.soliditylang.org)
- [Truffle Documentation](https://trufflesuite.com/docs)

---

**Setup Complete! Happy Coding! 🚀**
