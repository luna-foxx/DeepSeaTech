# DeepSeaTech

**A Synthetic Assets Platform for Deep Ocean Exploration and Marine Technology**

DeepSeaTech is a Clarity-based smart contract that enables investment exposure to the deep sea technology industry through synthetic assets. The platform allows users to create, trade, and manage synthetic assets representing different marine technology sectors, ocean exploration ventures, and underwater research projects.

## 🌊 Features

- **Multi-Category Asset Support**: Five distinct marine technology categories
  - Underwater Robotics
  - Deep-Sea Mining
  - Marine Biotechnology
  - Ocean Energy
  - Subsea Infrastructure

- **Asset Management**:
  - Create synthetic assets with custom parameters
  - Real-time price updates by authorized operators
  - Performance tracking and analytics
  - Portfolio value calculation

- **Trading System**:
  - Purchase and sell synthetic asset shares
  - Automatic fee collection (1% platform fee)
  - STX-based settlements
  - Balance tracking per user

- **Security & Governance**:
  - Owner-controlled authorization system
  - Contract pause functionality
  - Operator permission management
  - Asset activation controls

## 🔧 Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity v2
- **Epoch**: 2.5
- **Token Standard**: Fungible tokens (SIP-010 compatible)
- **Fee Structure**: 1% platform fee on sales (100 basis points)

## 📋 Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks smart contract development tool
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Stacks CLI](https://docs.stacks.co/docs/write-smart-contracts/cli-wallet-quickstart)

## 🚀 Installation

1. **Clone the repository:**
   ```bash
   git clone <repository-url>
   cd DeepSeaTech
   ```

2. **Install dependencies:**
   ```bash
   cd DeepSeaTech_contract
   npm install
   ```

3. **Initialize Clarinet project:**
   ```bash
   clarinet check
   ```

## 💡 Usage Examples

### Creating a Synthetic Asset

```clarity
;; Create an underwater robotics asset
(contract-call? .DeepSeaTech create-synthetic-asset
  "AquaTech ROV Series"
  u1  ;; UNDERWATER-ROBOTICS category
  u1000000  ;; 1M initial supply
  u500000)  ;; 0.5 STX initial price
```

### Purchasing Asset Shares

```clarity
;; Purchase 100 shares of asset ID 1
(contract-call? .DeepSeaTech purchase-asset u1 u100)
```

### Selling Asset Shares

```clarity
;; Sell 50 shares of asset ID 1
(contract-call? .DeepSeaTech sell-asset u1 u50)
```

### Checking Asset Information

```clarity
;; Get detailed asset information
(contract-call? .DeepSeaTech get-asset-info u1)

;; Check user balance for specific asset
(contract-call? .DeepSeaTech get-user-asset-balance 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 u1)

;; Get asset performance metrics
(contract-call? .DeepSeaTech get-asset-performance u1)
```

## 📖 Contract Functions

### Public Functions

| Function | Description | Parameters |
|----------|-------------|------------|
| `initialize` | Initialize contract state | None |
| `create-synthetic-asset` | Create a new synthetic asset | `name`, `category`, `initial-supply`, `initial-price` |
| `purchase-asset` | Buy synthetic asset shares | `asset-id`, `amount` |
| `sell-asset` | Sell synthetic asset shares | `asset-id`, `amount` |
| `update-asset-price` | Update asset price (operators only) | `asset-id`, `new-price` |
| `set-operator-authorization` | Authorize/deauthorize operators | `operator`, `authorized` |
| `set-contract-paused` | Pause/unpause contract | `paused` |

### Read-Only Functions

| Function | Description | Returns |
|----------|-------------|---------|
| `get-asset-info` | Get asset details | Asset information object |
| `get-user-asset-balance` | Get user's asset balance | Balance amount |
| `get-asset-performance` | Get performance metrics | Performance data |
| `get-total-assets-created` | Get total assets count | Number |
| `is-contract-paused` | Check if contract is paused | Boolean |
| `get-platform-fee-rate` | Get current fee rate | Rate in basis points |
| `is-authorized-operator` | Check operator authorization | Boolean |
| `get-category-name` | Get category display name | Category string |
| `get-user-portfolio-value` | Calculate user's total portfolio value | Total value |

### Asset Categories

| ID | Category | Description |
|----|----------|-------------|
| 1 | Underwater Robotics | ROVs, AUVs, submersibles |
| 2 | Deep-Sea Mining | Mineral extraction technologies |
| 3 | Marine Biotechnology | Ocean-based biotech research |
| 4 | Ocean Energy | Wave, tidal, and thermal energy |
| 5 | Subsea Infrastructure | Underwater installations and systems |

## 🚀 Deployment Guide

### Local Development

1. **Start Clarinet console:**
   ```bash
   clarinet console
   ```

2. **Deploy contract:**
   ```clarity
   ::deploy_contract contracts/DeepSeaTech.clar
   ```

3. **Initialize contract:**
   ```clarity
   (contract-call? .DeepSeaTech initialize)
   ```

### Testnet Deployment

1. **Configure network settings:**
   ```bash
   # Edit settings/Testnet.toml with your configuration
   ```

2. **Deploy to testnet:**
   ```bash
   clarinet deployments generate --testnet
   clarinet deployments apply --testnet
   ```

### Mainnet Deployment

1. **Configure mainnet settings:**
   ```bash
   # Edit settings/Mainnet.toml with production configuration
   ```

2. **Deploy to mainnet:**
   ```bash
   clarinet deployments generate --mainnet
   clarinet deployments apply --mainnet
   ```

## 🔒 Security Considerations

### Access Controls
- **Contract Owner**: Has exclusive rights to authorize operators and pause/unpause the contract
- **Authorized Operators**: Can update asset prices and manage asset states
- **Regular Users**: Can create assets, trade shares, and view information

### Security Features
- **Pause Mechanism**: Emergency stop functionality for the entire contract
- **Input Validation**: All functions validate inputs and check preconditions
- **Balance Verification**: Ensures users have sufficient balance before transactions
- **Fee Protection**: Platform fees are automatically calculated and collected

### Important Notes
- Always verify asset legitimacy before investing
- Price updates are controlled by authorized operators
- Platform fees are deducted from sale proceeds
- Contract can be paused by the owner in emergency situations

### Error Codes
- `u401`: Not authorized
- `u402`: Insufficient balance
- `u403`: Invalid amount
- `u404`: Asset not found
- `u405`: Already exists
- `u406`: Contract paused

## 🧪 Testing

Run the test suite:

```bash
clarinet test
```

Check contract syntax:

```bash
clarinet check
```

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## 📞 Support

For questions, issues, or contributions, please open an issue on the GitHub repository.

---

**Disclaimer**: This smart contract is for educational and experimental purposes. Synthetic assets carry inherent risks. Please conduct thorough due diligence before using in production environments.