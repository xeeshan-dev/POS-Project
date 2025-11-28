# Smart Contracts

This directory contains the Solidity smart contracts for the Crypto POS system.

## Contracts

### POSPayment.sol
Main payment processing contract that handles:
- Processing cryptocurrency payments
- Refunding transactions
- Merchant balance management
- Payment verification
- Withdrawal of funds

### MerchantRegistry.sol
Merchant management contract that handles:
- Merchant registration
- Merchant verification
- Account activation/deactivation
- Merchant details storage

## Deployment

### Prerequisites
```bash
npm install -g truffle
npm install @openzeppelin/contracts
```

### Compile Contracts
```bash
truffle compile
```

### Deploy to Testnet (Sepolia)
```bash
truffle migrate --network sepolia
```

### Verify Contracts
```bash
truffle run verify POSPayment --network sepolia
truffle run verify MerchantRegistry --network sepolia
```

## Testing
```bash
truffle test
```

## Network Configuration

Update `truffle-config.js` with your network settings:
- Infura API Key
- Private Key (use environment variables)
- Gas settings

## Security Considerations

1. **Never commit private keys** to version control
2. **Use environment variables** for sensitive data
3. **Audit contracts** before mainnet deployment
4. **Test thoroughly** on testnet
5. **Implement access controls** for admin functions
6. **Add re-entrancy guards** for fund transfers

## Contract Addresses

After deployment, update these addresses in your Flutter app:
- POSPayment: `<address>`
- MerchantRegistry: `<address>`

## ABI Files

After compilation, ABI files will be in `build/contracts/`:
- `POSPayment.json`
- `MerchantRegistry.json`

Copy the ABI to your Flutter app for contract interaction.
