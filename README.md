# UltraAllocation

A next-generation DAO governance platform built on Stacks blockchain that revolutionizes budget allocation through dynamic consensus mechanisms and real-time stakeholder engagement.

## Overview

UltraAllocation implements a sophisticated multi-tier allocation engine that goes beyond traditional token-weighted voting. The platform combines reputation-based governance, quadratic-like voting weights, and time-locked commitment scoring to ensure optimal resource distribution while preventing whale dominance.

## Key Features

### 🗳️ Weighted Voting System
- **Quadratic-like vote weighting** based on member reputation
- Prevents plutocracy by limiting influence of large token holders
- Time-locked voting periods with clear start and end blocks

### 👥 Reputation-Based Governance
- Members build reputation through successful proposals
- Higher reputation grants increased voting weight (capped for fairness)
- Minimum reputation threshold required to create proposals

### 💰 Transparent Fund Allocation
- Proposals specify exact amounts and recipients
- Democratic approval process with clear vote tallies
- Automatic status tracking (active, passed, rejected)

### 🔒 Secure & Immutable
- Built with Clarity smart contracts on Stacks blockchain
- Immutable fund custody records
- Protection against double voting and manipulation

## Smart Contract Architecture

### Core Data Structures

**Proposals**
- Unique proposal ID tracking
- Title, amount, and recipient information
- Vote tallies (for/against with weights)
- Status and time-based restrictions

**Member Reputation**
- Per-member reputation scores
- Dynamic vote weight calculation
- Minimum reputation requirements for proposals

**Vote Records**
- Individual vote tracking per proposal
- Weight calculations based on reputation
- Double-vote prevention mechanism

### Main Functions

#### `create-proposal`
```clarity
(create-proposal 
  (title (string-ascii 100))
  (amount uint)
  (recipient principal)
  (duration uint))
```
Submit a new funding proposal. Requires minimum reputation threshold.

#### `vote`
```clarity
(vote (proposal-id uint) (vote-for bool))
```
Cast a weighted vote on an active proposal. Vote weight calculated from your reputation.

#### `finalize-proposal`
```clarity
(finalize-proposal (proposal-id uint))
```
Close voting period and determine outcome. Awards reputation to proposer if passed.

#### `add-reputation`
```clarity
(add-reputation (member principal) (amount uint))
```
Increase a member's reputation score (affects their voting weight).

#### `initialize-member`
```clarity
(initialize-member (member principal))
```
Register a new member with base reputation level.

### Read-Only Functions

- `get-proposal` - Retrieve proposal details
- `get-reputation` - Check member's reputation score
- `has-voted` - Verify if member voted on proposal
- `get-proposal-count` - Get total number of proposals
- `calculate-vote-weight` - Preview voting power for an address

## Vote Weight Calculation

The platform implements a quadratic-like weighting system:

| Reputation | Vote Weight |
|------------|-------------|
| 1          | 1           |
| 2-4        | 2           |
| 5-9        | 3           |
| 10-16      | 4           |
| 17+        | 5           |

This ensures that while reputation matters, no single member can dominate governance.

## Getting Started

### Prerequisites
- Stacks wallet (Leather, Xverse, etc.)
- STX tokens for transaction fees
- Clarity CLI for local testing (optional)

### Deployment

1. **Deploy the contract** to Stacks blockchain:
   ```bash
   clarinet deploy
   ```

2. **Initialize members**:
   ```clarity
   (contract-call? .ultra-allocation initialize-member 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
   ```

3. **Create your first proposal**:
   ```clarity
   (contract-call? .ultra-allocation create-proposal 
     "Fund new marketing campaign" 
     u1000000 
     'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG
     u144) ;; ~1 day at 10min blocks
   ```

### Example Workflow

1. **Member Registration**: New members call `initialize-member` to join
2. **Proposal Creation**: Members with sufficient reputation submit proposals
3. **Community Voting**: All members vote with weighted influence
4. **Proposal Finalization**: After voting period, anyone can finalize
5. **Reputation Updates**: Successful proposers gain reputation

## Security Features

- **Double-vote prevention**: Members can only vote once per proposal
- **Time-based restrictions**: Proposals have defined voting windows
- **Reputation requirements**: Minimum thresholds prevent spam
- **Immutable records**: All votes and proposals permanently recorded
- **Owner-only admin functions**: Critical parameters protected

## Error Codes

| Code | Error | Description |
|------|-------|-------------|
| u100 | err-owner-only | Caller is not contract owner |
| u101 | err-not-found | Proposal does not exist |
| u102 | err-already-voted | Member already voted on this proposal |
| u103 | err-proposal-closed | Voting period has ended |
| u104 | err-insufficient-reputation | Not enough reputation to propose |
| u105 | err-invalid-amount | Proposal amount must be greater than 0 |

## Future Enhancements

- Integration with decentralized identity (DID) systems
- Zero-knowledge proof verification for privacy
- Multi-signature fund release mechanisms
- Milestone-based payment schedules
- Emergency allocation procedures
- On-chain treasury integration
- Automated reporting dashboards

## Contributing

We welcome contributions! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Submit a pull request with clear description
