# WRX Platform Architecture

## 🏗️ System Overview

The WRX Platform consists of three main smart contracts deployed on the Polygon network:

```
┌─────────────────┐    ┌──────────────────────┐    ┌─────────────────────┐
│   WRXToken      │    │  WRXPropertyInvest   │    │   WRXPreSale        │
│                 │    │                      │    │                     │
│ - ERC20 Token   │◄───┤ - Property Invest    │    │ - Token Pre-sale    │
│ - Governance    │    │ - Yield Distribution │    │ - Whitelist         │
│ - Staking       │    │ - Share Management   │    │ - Vesting           │
└─────────────────┘    └──────────────────────┘    └─────────────────────┘
```

## 📋 Contract Details

### WRXToken.sol

**Purpose**: Native utility token for the WRX Platform

**Key Features**:
- ERC20 compliant with additional functionality
- Fixed supply of 1 billion tokens
- Pausable transfers for emergency situations
- Minter role management
- Token recovery mechanism

**Token Distribution**:
- Team: 15% (150M tokens)
- Advisors: 5% (50M tokens)
- Marketing: 10% (100M tokens)
- Treasury: 20% (200M tokens)
- Pre-sale: 30% (300M tokens)
- Public Sale: 20% (200M tokens)

### WRXPropertyInvestment.sol

**Purpose**: Core contract for tokenized property investments

**Key Features**:
- Property listing and management
- Fractional ownership through shares
- Automated yield distribution
- Platform fee collection
- Investment tracking and analytics

**Investment Flow**:
1. Property manager lists property
2. Investors purchase shares with WRX tokens
3. Platform collects fee from investment
4. Property generates rental income
5. Yield distributed proportionally to shareholders

### WRXPreSale.sol

**Purpose**: Token pre-sale with whitelist and vesting

**Key Features**:
- Whitelist-based participation
- Configurable rate and caps
- Linear vesting with cliff period
- Anti-whale protection
- Emergency controls

**Pre-sale Flow**:
1. Users get whitelisted
2. Pre-sale opens for specific period
3. Whitelisted users buy tokens with MATIC
4. Tokens vest linearly over 6 months with 1-month cliff
5. Users claim vested tokens periodically

## 🔐 Security Architecture

### Access Control

```
Owner (Multi-sig)
├── Contract Upgrades
├── Emergency Pause
├── Fee Updates
└── Parameter Changes

Property Managers
├── List Properties
├── Update Property Status
└── Distribute Yields

Minters (Authorized Contracts)
├── WRXPreSale
└── Future Contracts
```

### Safety Mechanisms

1. **Reentrancy Protection**: All external calls protected
2. **Pausable**: Emergency pause functionality
3. **Rate Limiting**: Maximum investment limits
4. **Whitelist**: Controlled access to pre-sale
5. **Timelock**: Critical operations have delays

## 🌐 Network Architecture

### Polygon Integration

**Why Polygon?**
- Low transaction costs (~$0.01)
- Fast confirmation times (2-3 seconds)
- Ethereum compatibility
- Strong DeFi ecosystem
- Environmental sustainability

**Network Details**:
- Chain ID: 137 (Mainnet), 80001 (Mumbai Testnet)
- Native Token: MATIC
- Block Time: ~2 seconds
- Gas Limit: 20M per block

## 📊 Data Flow

### Investment Process

```mermaid
sequenceDiagram
    participant U as User
    participant W as WRXToken
    participant P as PropertyInvestment
    participant M as PropertyManager
    
    U->>W: approve(PropertyInvestment, amount)
    U->>P: invest(propertyId, shares)
    P->>W: transferFrom(user, contract, amount)
    P->>W: transfer(feeCollector, platformFee)
    P->>P: updateInvestmentRecords()
    
    M->>W: approve(PropertyInvestment, yieldAmount)
    M->>P: distributeYield(propertyId, yieldAmount)
    P->>W: transferFrom(manager, contract, yieldAmount)
    P->>P: updateYieldPool()
    
    U->>P: claimYield(propertyId)
    P->>W: transfer(user, claimableAmount)
```

### Token Pre-sale Process

```mermaid
sequenceDiagram
    participant U as User
    participant P as PreSale
    participant W as WRXToken
    participant O as Owner
    
    O->>P: addToWhitelist(user)
    O->>P: setSaleTimes(start, end)
    U->>P: buyTokens() [payable]
    P->>P: updateContributions()
    
    O->>P: startVesting()
    U->>P: claimTokens()
    P->>W: transfer(user, vestedAmount)
```

## 🔄 Upgrade Strategy

### Proxy Patterns

Future versions may implement upgradeable contracts using:
- OpenZeppelin Upgrades
- Transparent Proxy Pattern
- Multi-signature governance

### Migration Plan

1. **Phase 1**: Deploy current contracts
2. **Phase 2**: Add governance features
3. **Phase 3**: Implement upgradeability
4. **Phase 4**: Community governance transition

## 📈 Scalability Considerations

### Gas Optimization

- Batch operations where possible
- Efficient storage patterns
- Minimal external calls
- Event-based indexing

### Layer 2 Benefits

- Polygon's PoS consensus
- Ethereum security inheritance
- Cross-chain bridge compatibility
- DeFi protocol integration

## 🔍 Monitoring & Analytics

### On-chain Metrics

- Total Value Locked (TVL)
- Number of active properties
- Investor participation rates
- Yield distribution efficiency

### Off-chain Integration

- The Graph Protocol for indexing
- Chainlink oracles for price feeds
- IPFS for metadata storage
- Moralis for real-time data

## 🛣️ Future Roadmap

### Version 2.0 Features

- Cross-chain compatibility
- Advanced yield strategies
- DAO governance implementation
- NFT property certificates
- Insurance mechanisms

### Ecosystem Expansion

- Mobile application
- Property marketplace
- DeFi integrations
- Institutional partnerships
