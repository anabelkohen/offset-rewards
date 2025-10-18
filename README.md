# Offset Rewards

A Clarity smart contract for the Stacks blockchain that distributes token rewards to users based on their carbon offset contributions. The contract enables transparent tracking of carbon offset activities and provides automated reward distribution to incentivize environmental sustainability.

## Overview

Offset Rewards creates a transparent and automated system for rewarding carbon offset contributions. Users can register their carbon offset activities (measured in kilograms of CO2), and the contract automatically calculates and tracks token rewards based on a configurable reward rate. Contract administrators can verify offset records to ensure authenticity.

## Features

- **Carbon Offset Registration**: Users can register carbon offset contributions measured in kg of CO2
- **Automated Reward Calculation**: Rewards are automatically calculated based on offset amounts and a configurable reward rate
- **Reward Claiming**: Users can claim their accumulated rewards at any time
- **Offset Verification**: Contract owner can verify individual offset records for authenticity
- **Comprehensive Tracking**: Maintains detailed records of all offsets, rewards, and claims
- **Configurable Reward Rate**: Contract owner can adjust the reward rate as needed
- **Transparent Statistics**: Public read-only functions provide visibility into total offsets and rewards

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 3
- **Contract Version**: 1.0.0
- **Default Reward Rate**: 10 tokens per kg of CO2 offset

### Data Structures

**Data Variables:**
- `reward-rate`: Configurable rate of tokens awarded per kg of CO2 (default: 10)
- `total-offsets`: Cumulative kg of CO2 offset across all users
- `total-rewards-distributed`: Total rewards claimed by all users

**Data Maps:**
- `user-offsets`: Total carbon offset contributions per user (in kg)
- `user-rewards`: Total rewards earned by each user
- `claimed-rewards`: Total rewards claimed by each user
- `offset-records`: Individual offset records with amount, timestamp, and verification status
- `user-offset-count`: Number of offset records per user

### Error Codes

- `u100`: Owner-only operation
- `u101`: Record not found
- `u102`: Already claimed
- `u103`: Insufficient balance
- `u104`: Invalid amount
- `u105`: Zero amount not allowed

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- Node.js (v14 or higher) - For running tests and scripts
- Stacks CLI (optional) - For deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd offset-rewards
```

2. Navigate to the contract directory:
```bash
cd offset-rewards_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify installation:
```bash
clarinet check
```

## Usage Examples

### For Users

#### Register a Carbon Offset

Register a carbon offset contribution (e.g., 100 kg of CO2):

```clarity
(contract-call? .offset-rewards register-offset u100)
```

Response:
```clarity
(ok { offset-id: u0, rewards-earned: u1000 })
```

#### Check Available Rewards

Query your available rewards to claim:

```clarity
(contract-call? .offset-rewards get-available-rewards tx-sender)
```

#### Claim Rewards

Claim your accumulated rewards:

```clarity
(contract-call? .offset-rewards claim-rewards)
```

Response:
```clarity
(ok u1000) ;; Amount of rewards claimed
```

#### View Your Offset History

Check your total offsets:

```clarity
(contract-call? .offset-rewards get-user-offsets tx-sender)
```

Check number of offset records:

```clarity
(contract-call? .offset-rewards get-user-offset-count tx-sender)
```

View a specific offset record:

```clarity
(contract-call? .offset-rewards get-offset-record tx-sender u0)
```

### For Contract Owner

#### Verify an Offset Record

Verify a user's offset record:

```clarity
(contract-call? .offset-rewards verify-offset 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u0)
```

#### Update Reward Rate

Change the reward rate to 15 tokens per kg:

```clarity
(contract-call? .offset-rewards set-reward-rate u15)
```

### Read-Only Queries

#### System Statistics

Get total offsets in the system:

```clarity
(contract-call? .offset-rewards get-total-offsets)
```

Get total rewards distributed:

```clarity
(contract-call? .offset-rewards get-total-rewards-distributed)
```

Get current reward rate:

```clarity
(contract-call? .offset-rewards get-reward-rate)
```

## Contract Functions Documentation

### Public Functions

#### `register-offset`

Registers a new carbon offset contribution and calculates rewards.

**Parameters:**
- `amount` (uint): Amount of CO2 offset in kilograms

**Returns:**
- Success: `(ok { offset-id: uint, rewards-earned: uint })`
- Error: `err-zero-amount` if amount is 0

**Effects:**
- Creates a new offset record
- Updates user's total offsets
- Calculates and adds rewards to user's balance
- Increments total system offsets

#### `claim-rewards`

Allows users to claim their accumulated unclaimed rewards.

**Parameters:** None

**Returns:**
- Success: `(ok uint)` - Amount of rewards claimed
- Error: `err-insufficient-balance` if no rewards available

**Effects:**
- Updates claimed rewards for the user
- Increments total rewards distributed

#### `verify-offset`

Admin function to verify an offset record as authentic.

**Parameters:**
- `user` (principal): The user whose offset is being verified
- `offset-id` (uint): The ID of the offset record

**Returns:**
- Success: `(ok true)`
- Error: `err-owner-only`, `err-not-found`

**Access:** Contract owner only

**Effects:**
- Sets the verified flag to true for the specified offset record

#### `set-reward-rate`

Admin function to update the reward rate.

**Parameters:**
- `new-rate` (uint): New reward rate (tokens per kg of CO2)

**Returns:**
- Success: `(ok uint)` - New reward rate
- Error: `err-owner-only`, `err-zero-amount`

**Access:** Contract owner only

**Effects:**
- Updates the reward rate for future offset registrations

### Read-Only Functions

#### `get-user-offsets`

Returns the total carbon offset contributions for a user.

**Parameters:**
- `user` (principal): User address

**Returns:** `(ok uint)` - Total offsets in kg

#### `get-user-rewards`

Returns the total rewards earned by a user.

**Parameters:**
- `user` (principal): User address

**Returns:** `(ok uint)` - Total rewards earned

#### `get-claimed-rewards`

Returns the total rewards already claimed by a user.

**Parameters:**
- `user` (principal): User address

**Returns:** `(ok uint)` - Total rewards claimed

#### `get-available-rewards`

Returns the unclaimed rewards available for a user.

**Parameters:**
- `user` (principal): User address

**Returns:** `(ok uint)` - Available rewards to claim

#### `get-offset-record`

Returns a specific offset record.

**Parameters:**
- `user` (principal): User address
- `offset-id` (uint): Offset record ID

**Returns:** `(ok (optional { amount: uint, timestamp: uint, verified: bool }))`

#### `get-user-offset-count`

Returns the number of offset records for a user.

**Parameters:**
- `user` (principal): User address

**Returns:** `(ok uint)` - Number of offset records

#### `get-reward-rate`

Returns the current reward rate.

**Parameters:** None

**Returns:** `(ok uint)` - Current reward rate

#### `get-total-offsets`

Returns the total carbon offsets registered in the system.

**Parameters:** None

**Returns:** `(ok uint)` - Total offsets in kg

#### `get-total-rewards-distributed`

Returns the total rewards distributed to all users.

**Parameters:** None

**Returns:** `(ok uint)` - Total rewards distributed

#### `get-contract-owner`

Returns the contract owner address.

**Parameters:** None

**Returns:** `(ok principal)` - Contract owner address

## Deployment Guide

### Development Network (Devnet)

1. Start a local Clarinet console:
```bash
cd offset-rewards_contract
clarinet console
```

2. Deploy the contract (automatically deployed in console)

3. Test contract functions:
```clarity
(contract-call? .offset-rewards register-offset u100)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

3. Verify deployment on [Stacks Explorer (Testnet)](https://explorer.hiro.so/?chain=testnet)

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Review and audit the contract thoroughly

3. Deploy using Clarinet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

4. Verify deployment on [Stacks Explorer](https://explorer.hiro.so/)

**Important:** Ensure you have sufficient STX in your deployer wallet to cover transaction fees.

## Testing

Run the test suite:

```bash
cd offset-rewards_contract
clarinet test
```

Run contract checks:

```bash
clarinet check
```

## Security Notes

### Access Control

- Only the contract owner (deployer) can verify offset records
- Only the contract owner can modify the reward rate
- Users can only register offsets and claim rewards for themselves

### Important Considerations

1. **Reward Rate Changes**: Changes to the reward rate only affect future offset registrations, not existing unclaimed rewards

2. **Timestamp Recording**: Offset records use `stacks-block-height` for timestamps rather than absolute time

3. **No Token Integration**: This contract tracks reward balances internally but does not integrate with a specific fungible token. Integration with SIP-010 tokens should be implemented for production use

4. **Verification System**: The verification flag is informational and does not affect reward calculations. Consider implementing stricter verification requirements in production

5. **No Withdrawal Protection**: Once rewards are calculated, they remain in the contract. Ensure adequate funding mechanism for reward payouts

6. **Immutable Owner**: The contract owner is set at deployment and cannot be changed. Use a multi-sig wallet or DAO for production deployments

### Recommended Enhancements for Production

- Integrate with a SIP-010 fungible token for actual reward distribution
- Implement time-locks or vesting schedules for rewards
- Add multi-signature support for admin functions
- Implement offset record expiration or challenge mechanisms
- Add events/logging for better off-chain tracking
- Consider implementing a treasury or funding mechanism
- Add pause functionality for emergency situations

## License

This project is provided as-is for educational and development purposes.

## Contributing

Contributions are welcome. Please ensure all tests pass and follow the existing code style.

## Support

For issues, questions, or contributions, please open an issue in the repository.

---

Built with Clarity on Stacks blockchain.
