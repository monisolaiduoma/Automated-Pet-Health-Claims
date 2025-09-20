# 🐾 Automated Pet Health Claims

> A decentralized pet insurance system built on Stacks blockchain that automates vet bill claims through oracle verification and BTC payouts.

## 🎯 Overview

This smart contract revolutionizes pet insurance by providing:
- 📋 **Automated Claims Processing**: Submit vet receipts and get verified payouts
- 🔍 **Oracle Verification**: Trusted third-party verification of medical claims  
- 💰 **Direct BTC Payouts**: Instant payments to your wallet once verified
- 🐕 **Pet Policy Management**: Register and manage multiple pets with individual coverage limits

## ✨ Key Features

- 🏥 **Submit Claims**: Upload vet receipt hashes for reimbursement
- ⚡ **Oracle Integration**: Automated verification process
- 💸 **Instant Payouts**: Receive funds directly to your wallet
- 🐱 **Multi-Pet Support**: Manage policies for multiple pets
- 📊 **Transparent Tracking**: View claim status and history
- 🔒 **Secure**: Built on Stacks blockchain with proper access controls

## 🚀 Getting Started

### Prerequisites

- Clarinet installed
- Stacks wallet
- Basic understanding of Clarity smart contracts

### Installation

1. Clone the repository:
```bash
git clone https://github.com/your-username/Automated-Pet-Health-Claims.git
cd Automated-Pet-Health-Claims
```

2. Install dependencies:
```bash
clarinet check
```

3. Run tests:
```bash
clarinet test
```

## 📖 Usage Guide

### 1. 🐾 Register Your Pet

First, register your pet with their policy details:

```clarity
(contract-call? .pet-health-claims register-pet 
  "fluffy-001" 
  "Fluffy" 
  "Golden Retriever" 
  u3 
  u50000)
```

Parameters:
- `pet-id`: Unique identifier for your pet
- `name`: Pet's name
- `breed`: Pet's breed
- `age`: Pet's age in years
- `max-claim-amount`: Maximum claimable amount per incident

### 2. 💰 Fund the Contract

The contract needs funding to pay out claims:

```clarity
(contract-call? .pet-health-claims fund-contract u1000000)
```

### 3. 📋 Submit a Claim

Submit your vet receipt for processing:

```clarity
(contract-call? .pet-health-claims submit-claim 
  "fluffy-001" 
  0x1234567890abcdef... 
  u25000)
```

Parameters:
- `pet-id`: Your pet's registered ID
- `vet-receipt-hash`: SHA256 hash of the vet receipt
- `claim-amount`: Amount you're claiming in microSTX

### 4. 🔍 Oracle Verification

The oracle will verify your claim and update its status:

```clarity
(contract-call? .pet-health-claims oracle-verify-claim u1 true)
```

### 5. 💸 Process Payout

Once verified, the oracle processes the payout:

```clarity
(contract-call? .pet-health-claims process-claim-payout u1)
```

### 6. 💳 Withdraw Funds

Withdraw your approved claim amount:

```clarity
(contract-call? .pet-health-claims withdraw-funds u25000)
```

## 🔧 Contract Functions

### Public Functions

| Function | Description | Access |
|----------|-------------|---------|
| `register-pet` | Register a new pet policy | Pet Owner |
| `submit-claim` | Submit a new insurance claim | Pet Owner |
| `oracle-verify-claim` | Verify submitted claims | Oracle Only |
| `process-claim-payout` | Process approved payouts | Oracle Only |
| `withdraw-funds` | Withdraw available balance | Any User |
| `fund-contract` | Add funds to contract | Any User |
| `set-oracle` | Change oracle address | Contract Owner |
| `deactivate-pet-policy` | Deactivate pet insurance | Pet Owner |

### Read-Only Functions

| Function | Description |
|----------|-------------|
| `get-claim` | Retrieve claim information |
| `get-pet` | Retrieve pet policy details |
| `get-user-balance` | Check user's available balance |
| `get-contract-balance` | Check total contract funds |
| `get-oracle-address` | Get current oracle address |
| `is-claim-expired` | Check if claim has expired |

## 📊 Claim Status Flow

```
📤 Submit → ⏳ Pending → 🔍 Oracle Review → ✅ Verified/❌ Rejected → 💰 Paid
```

## 🛡️ Security Features

- ✅ **Access Control**: Function-level permissions
- ✅ **Input Validation**: Comprehensive parameter checking
- ✅ **Reentrancy Protection**: Safe fund transfers
- ✅ **Oracle Security**: Trusted verification system
- ✅ **Balance Tracking**: Accurate fund management

## 🐛 Error Codes

| Code | Error | Description |
|------|-------|-------------|
| `u100` | ERR_NOT_AUTHORIZED | Unauthorized access attempt |
| `u101` | ERR_CLAIM_NOT_FOUND | Claim ID doesn't exist |
| `u102` | ERR_CLAIM_ALREADY_PROCESSED | Claim already handled |
| `u103` | ERR_INSUFFICIENT_BALANCE | Not enough funds |
| `u104` | ERR_INVALID_AMOUNT | Invalid claim amount |
| `u105` | ERR_INVALID_ORACLE | Oracle address invalid |
| `u106` | ERR_CLAIM_EXPIRED | Claim submission expired |
| `u107` | ERR_INVALID_PET_ID | Pet ID not found/invalid |

## 🧪 Testing

Run the test suite:

```bash
clarinet test
```

Deploy to testnet:

```bash
clarinet deployments apply --devnet
```



## 📋 Roadmap

- [ ] 🔄 Automated recurring premium payments
- [ ] 📱 Mobile app integration
- [ ] 🏥 Direct vet clinic integration
- [ ] 🤖 AI-powered fraud detection
- [ ] 📈 Premium calculation based on pet health data

## ⚖️ License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🆘 Support

Need help? Reach out:

- 📧 Email: support@pethealthclaims.com
- 💬 Discord: [Join our community](https://discord.gg/pethealthclaims)
- 🐛 Issues: [GitHub Issues](https://github.com/your-username/Automated-Pet-Health-Claims/issues)

---

Made with 💖 for pet owners everywhere 🐾
