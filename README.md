# WRX Platform Smart Contracts

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Network: Polygon](https://img.shields.io/badge/Network-Polygon-8247E5)](https://polygon.technology/)
[![Solidity: ^0.8.0](https://img.shields.io/badge/Solidity-%5E0.8.0-363636)](https://soliditylang.org/)

## 🌟 Overview

WRX Platform is a revolutionary smart investment platform built on the Polygon network, offering decentralized property investment opportunities and tokenized asset management. This repository contains the core smart contracts that power the [WRX Platform](https://www.wrx-platform.com).

### 🎯 Key Features

- **Tokenized Property Investment**: Invest in real estate through blockchain technology
- **WRX Token**: Native utility token for the platform
- **Pre-Sale Mechanism**: Fair token distribution system
- **Polygon Integration**: Fast, low-cost transactions
- **Smart Contract Security**: Audited and battle-tested contracts

## 📋 Contract Overview

### WRXToken.sol
The native utility token of the WRX Platform with the following features:
- ERC-20 compliant token
- Fixed supply mechanism
- Governance capabilities
- Staking rewards integration

### WRXPropertyInvestment.sol
Core contract for property investment functionality:
- Tokenized property ownership
- Investment pool management
- Yield distribution
- Governance voting for property decisions

### WRXPreSale.sol
Token pre-sale contract with:
- Whitelist functionality
- Tiered pricing structure
- Vesting schedules
- Anti-whale mechanisms

## 🚀 Getting Started

### Prerequisites

- Node.js v14 or higher
- npm or yarn
- Git
- MetaMask or compatible wallet

### Installation

1. Clone the repository:
```bash
git clone https://github.com/your-username/wrx-smart-contracts.git
cd wrx-smart-contracts
```

2. Install dependencies:
```bash
npm install
```

3. Set up environment variables:
```bash
cp .env.example .env
# Edit .env with your configuration
```

4. Compile contracts:
```bash
npx hardhat compile
```

5. Run tests:
```bash
npx hardhat test
```

## 🔧 Deployment

### Polygon Mainnet

```bash
npx hardhat run scripts/deploy.js --network polygon
```

### Polygon Mumbai Testnet

```bash
npx hardhat run scripts/deploy.js --network mumbai
```

## 📊 Contract Addresses

### Polygon Mainnet
- **WRXToken**: `0x...` (To be deployed)
- **WRXPropertyInvestment**: `0x...` (To be deployed)
- **WRXPreSale**: `0x...` (To be deployed)

### Mumbai Testnet
- **WRXToken**: `0x...` (Test deployment)
- **WRXPropertyInvestment**: `0x...` (Test deployment)
- **WRXPreSale**: `0x...` (Test deployment)

## 🔐 Security

- All contracts have been thoroughly tested
- External security audit pending
- Bug bounty program available
- Multi-signature wallet integration

## 📚 Documentation

Detailed documentation is available in the `/docs` folder:

- [Architecture Overview](./docs/architecture.md)
- [Token Economics](./docs/tokenomics.md)
- [Investment Guide](./docs/investment-guide.md)
- [API Reference](./docs/api-reference.md)

## 🤝 Contributing

We welcome contributions! Please see our [Contributing Guide](./CONTRIBUTING.md) for details.

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Submit a pull request

## 🔗 Links

- **Website**: [www.wrx-platform.com](https://www.wrx-platform.com)
- **Documentation**: [docs.wrx-platform.com](https://docs.wrx-platform.com)
- **Discord**: [Join our community](https://discord.gg/wrx-platform)
- **Twitter**: [@WRXPlatform](https://twitter.com/WRXPlatform)
- **Telegram**: [WRX Official](https://t.me/wrxplatform)

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## ⚠️ Disclaimer

This software is provided "as is", without warranty of any kind. Please conduct your own research and due diligence before making any investment decisions.

## 🆘 Support

For support and questions:
- Create an issue in this repository
- Join our [Discord community](https://discord.gg/wrx-platform)
- Email: support@wrx-platform.com

---

**Made with ❤️ by the WRX Platform Team**
