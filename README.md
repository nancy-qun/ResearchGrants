# ResearchGrants

A decentralized funding platform for environmental research projects built on the Stacks blockchain. This smart contract enables proposal submission, community-driven voting, and milestone-based fund release with comprehensive impact tracking.

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Technical Specifications](#technical-specifications)
- [Installation](#installation)
- [Usage Examples](#usage-examples)
- [Contract Functions Documentation](#contract-functions-documentation)
- [Deployment Guide](#deployment-guide)
- [Security Considerations](#security-considerations)
- [Error Codes](#error-codes)
- [Contributing](#contributing)
- [License](#license)

## Overview

ResearchGrants is a Clarity smart contract that facilitates transparent and democratic funding for environmental research initiatives. By leveraging blockchain technology, it ensures accountability through milestone-based funding and community governance through decentralized voting mechanisms.

### Key Benefits

- **Transparent Funding**: All proposals, votes, and fund distributions are recorded on-chain
- **Community Governance**: Democratic voting system with 60% approval threshold
- **Milestone-Based Release**: Funds are released incrementally as research progresses
- **Impact Accountability**: Researchers must provide completion proof and impact metrics
- **Decentralized**: No central authority controls funding decisions

## Features

### 1. Proposal Submission

Researchers can submit detailed funding proposals including:
- Project title (up to 100 characters)
- Comprehensive description (up to 500 characters)
- Funding goal in microSTX
- Automatic proposal ID generation
- Immutable timestamp tracking

### 2. Community Voting System

- **Voting Period**: 1440 blocks (approximately 10 days, assuming 10-minute block times)
- **One Vote Per Address**: Each principal can vote once per proposal
- **Binary Voting**: Support (for) or oppose (against)
- **Approval Threshold**: 60% of votes must be in favor
- **Transparent Results**: All votes are publicly verifiable on-chain

### 3. Decentralized Funding

- Community members contribute STX to approved proposals
- Individual contribution tracking per user
- Automatic status updates when funding goals are reached
- Secure fund custody in smart contract
- Transparent fund flow

### 4. Milestone-Based Fund Release

- Proposers define up to 10 milestones per project
- Each milestone includes:
  - Detailed description (up to 300 characters)
  - Specific funding amount
  - Completion status tracking
- Funds released only upon milestone completion
- Prevents misuse of research grants

### 5. Impact Tracking

- **Completion Proof**: Documentation of milestone achievement (200 characters)
- **Impact Metrics**: Quantifiable results and outcomes (200 characters)
- **Timestamp Recording**: Block height tracking for all significant events
- **Transparent Progress**: Public verification of research outcomes

## Technical Specifications

### Blockchain Platform
- **Network**: Stacks Blockchain
- **Language**: Clarity (version 1.0)
- **Contract Version**: 1.0.0

### Constants and Thresholds
- **Voting Period**: 1440 blocks (~10 days)
- **Approval Threshold**: 60%
- **Maximum Milestones per Proposal**: 10
- **String Limits**:
  - Title: 100 ASCII characters
  - Description: 500 ASCII characters
  - Milestone Description: 300 ASCII characters
  - Completion Proof: 200 ASCII characters
  - Impact Metrics: 200 ASCII characters

### Data Structures

#### Proposal Map
```clarity
{
  proposal-id: uint,
  proposer: principal,
  title: (string-ascii 100),
  description: (string-ascii 500),
  funding-goal: uint,
  funds-raised: uint,
  voting-end-height: uint,
  votes-for: uint,
  votes-against: uint,
  status: (string-ascii 20),
  created-at: uint
}
```

#### Milestone Map
```clarity
{
  milestone-id: uint,
  proposal-id: uint,
  description: (string-ascii 300),
  funding-amount: uint,
  is-completed: bool,
  completion-proof: (string-ascii 200),
  impact-metrics: (string-ascii 200),
  completed-at: uint
}
```

### Proposal Status States

- **active**: Proposal is in voting period
- **approved**: Voting passed, awaiting funding contributions
- **rejected**: Voting failed to meet approval threshold
- **funded**: Funding goal has been reached
- **completed**: All milestones completed (future enhancement)

## Installation

### Prerequisites

- [Node.js](https://nodejs.org/) (v18 or higher)
- [Clarinet](https://github.com/hirosystems/clarinet) (v2.0 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for mainnet/testnet deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ResearchGrants
```

2. Install dependencies:
```bash
cd ResearchGrants_contract
npm install
```

3. Verify installation:
```bash
clarinet --version
```

### Project Structure

```
ResearchGrants/
├── README.md
├── ResearchGrants_contract/
│   ├── contracts/
│   │   └── ResearchGrants.clar
│   ├── tests/
│   ├── settings/
│   ├── package.json
│   └── Clarinet.toml
```

## Usage Examples

### 1. Submit a Research Proposal

```clarity
(contract-call? .ResearchGrants submit-proposal
  "Ocean Plastic Microbiome Study"
  "Investigating microbial communities on ocean plastic debris to develop biodegradation solutions for marine pollution"
  u50000000000) ;; 50,000 STX in microSTX
```

**Response**: `(ok u1)` - Returns the proposal ID

### 2. Vote on a Proposal

Support a proposal:
```clarity
(contract-call? .ResearchGrants vote-on-proposal u1 true)
```

Oppose a proposal:
```clarity
(contract-call? .ResearchGrants vote-on-proposal u1 false)
```

**Response**: `(ok true)` on success

### 3. Finalize Voting

After the voting period ends (1440 blocks):
```clarity
(contract-call? .ResearchGrants finalize-voting u1)
```

**Response**: `(ok "approved")` or `(ok "rejected")`

### 4. Contribute to an Approved Proposal

```clarity
(contract-call? .ResearchGrants contribute-to-proposal u1 u10000000000)
;; Contributing 10,000 STX
```

**Response**: `(ok true)` - STX transferred to contract

### 5. Add a Milestone (Proposer Only)

```clarity
(contract-call? .ResearchGrants add-milestone
  u1
  "Complete field sample collection from 10 oceanic zones"
  u10000000000) ;; 10,000 STX for this milestone
```

**Response**: `(ok u1)` - Returns the milestone ID

### 6. Complete a Milestone (Proposer Only)

```clarity
(contract-call? .ResearchGrants complete-milestone
  u1
  "Collected 500 samples across Pacific, Atlantic zones. Data published at research.io/samples-2024"
  "500 samples analyzed, 12 novel bacterial strains identified, 3 plastic-degrading enzymes discovered")
```

**Response**: `(ok true)` - Funds released to proposer

### 7. Query Proposal Details

```clarity
(contract-call? .ResearchGrants get-proposal u1)
```

**Response**: Full proposal data structure

### 8. Check Voting Status

```clarity
(contract-call? .ResearchGrants get-vote u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

**Response**: `(some { vote: true })` or `none`

## Contract Functions Documentation

### Public Functions

#### submit-proposal
Creates a new research funding proposal.

**Parameters**:
- `title` (string-ascii 100): Proposal title
- `description` (string-ascii 500): Detailed project description
- `funding-goal` (uint): Target amount in microSTX

**Returns**: `(ok proposal-id)` or error

**Errors**:
- `err-invalid-amount` (u109): Funding goal must be greater than 0

**Access**: Public

---

#### vote-on-proposal
Cast a vote on an active proposal.

**Parameters**:
- `proposal-id` (uint): ID of the proposal to vote on
- `vote-for` (bool): true for support, false for opposition

**Returns**: `(ok true)` or error

**Errors**:
- `err-not-found` (u101): Proposal does not exist
- `err-already-voted` (u103): User has already voted
- `err-voting-closed` (u104): Voting period has ended

**Access**: Public (one vote per principal)

---

#### finalize-voting
Finalize voting and update proposal status based on results.

**Parameters**:
- `proposal-id` (uint): ID of the proposal to finalize

**Returns**: `(ok "approved")` or `(ok "rejected")`

**Errors**:
- `err-not-found` (u101): Proposal does not exist
- `err-voting-closed` (u104): Voting period has not ended yet

**Access**: Public

**Note**: Can only be called after voting period ends

---

#### contribute-to-proposal
Contribute STX to an approved proposal.

**Parameters**:
- `proposal-id` (uint): ID of the proposal to fund
- `amount` (uint): Amount in microSTX to contribute

**Returns**: `(ok true)` or error

**Errors**:
- `err-not-found` (u101): Proposal does not exist
- `err-proposal-not-approved` (u110): Proposal is not approved
- `err-invalid-amount` (u109): Funding goal already reached

**Access**: Public

**Note**: Automatically updates proposal status to "funded" when goal is reached

---

#### add-milestone
Add a new milestone to a proposal (proposer only).

**Parameters**:
- `proposal-id` (uint): ID of the proposal
- `description` (string-ascii 300): Milestone description
- `funding-amount` (uint): Amount to release upon completion

**Returns**: `(ok milestone-id)` or error

**Errors**:
- `err-not-found` (u101): Proposal does not exist
- `err-unauthorized` (u102): Caller is not the proposer
- `err-invalid-milestone` (u106): Maximum of 10 milestones reached

**Access**: Proposer only

---

#### complete-milestone
Mark a milestone as complete and release associated funds.

**Parameters**:
- `milestone-id` (uint): ID of the milestone to complete
- `completion-proof` (string-ascii 200): Evidence of completion
- `impact-metrics` (string-ascii 200): Measurable outcomes

**Returns**: `(ok true)` or error

**Errors**:
- `err-not-found` (u101): Milestone or proposal does not exist
- `err-unauthorized` (u102): Caller is not the proposer
- `err-already-exists` (u108): Milestone already completed
- `err-insufficient-funds` (u105): Proposal is not fully funded

**Access**: Proposer only

**Note**: Funds are automatically transferred to proposer upon completion

---

### Read-Only Functions

#### get-proposal
Retrieve complete proposal details.

**Parameters**: `proposal-id` (uint)

**Returns**: `(ok (some proposal-data))` or `(ok none)`

---

#### get-milestone
Retrieve complete milestone details.

**Parameters**: `milestone-id` (uint)

**Returns**: `(ok (some milestone-data))` or `(ok none)`

---

#### get-proposal-milestones
Get all milestone IDs for a proposal.

**Parameters**: `proposal-id` (uint)

**Returns**: `(ok (some { milestone-ids: (list uint) }))` or `(ok none)`

---

#### get-vote
Check how a specific user voted on a proposal.

**Parameters**:
- `proposal-id` (uint)
- `voter` (principal)

**Returns**: `(ok (some { vote: bool }))` or `(ok none)`

---

#### get-contribution
Get contribution amount from a specific user to a proposal.

**Parameters**:
- `proposal-id` (uint)
- `contributor` (principal)

**Returns**: `(ok (some { amount: uint }))` or `(ok none)`

---

#### get-proposal-count
Get the total number of proposals submitted.

**Returns**: `(ok uint)` - Current proposal nonce

---

#### get-milestone-count
Get the total number of milestones created.

**Returns**: `(ok uint)` - Current milestone nonce

---

#### is-proposal-approved
Check if a proposal has been approved.

**Parameters**: `proposal-id` (uint)

**Returns**: `(ok true)` if approved/funded/completed, `(ok false)` otherwise

---

## Deployment Guide

### Testing Locally

1. Run unit tests:
```bash
cd ResearchGrants_contract
npm test
```

2. Run tests with coverage:
```bash
npm run test:report
```

3. Watch mode for development:
```bash
npm run test:watch
```

### Deploy to Testnet

1. Configure your Clarinet.toml for testnet:
```toml
[network]
name = "testnet"
```

2. Check contract syntax:
```bash
clarinet check
```

3. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p <deployment-plan>
```

4. Verify deployment:
```bash
clarinet deployments check -p <deployment-plan>
```

### Deploy to Mainnet

1. Audit the contract thoroughly (recommended: professional security audit)

2. Generate mainnet deployment plan:
```bash
clarinet deployments generate --mainnet
```

3. Review the deployment plan carefully

4. Deploy to mainnet:
```bash
clarinet deployments apply -p <deployment-plan> --mainnet
```

5. Verify contract on Stacks Explorer:
```
https://explorer.stacks.co/txid/<transaction-id>
```

### Post-Deployment Verification

1. Verify contract deployment:
```clarity
(contract-call? .ResearchGrants get-proposal-count)
```

2. Test proposal submission with minimal amount

3. Monitor contract activity using Stacks Explorer

## Security Considerations

### Access Controls

- **Proposer Privileges**: Only the original proposer can add milestones and mark them complete
- **One Vote Limit**: Each address can vote only once per proposal to prevent vote manipulation
- **Status Gating**: Functions check proposal status before allowing state transitions

### Validation Checks

- **Amount Validation**: Funding goals and contributions must be greater than zero
- **Time-Based Controls**: Voting period is enforced through block height checks
- **Double-Spending Prevention**: STX transfers are validated before updating state
- **Milestone Limits**: Maximum 10 milestones per proposal prevents unbounded lists

### Known Limitations

1. **No Refund Mechanism**: Contributors cannot retrieve funds if a project fails
2. **Proposer Trust**: System relies on proposer honesty for milestone completion
3. **No Dispute Resolution**: No on-chain mechanism for resolving disagreements
4. **Fixed Voting Period**: 10-day period cannot be customized per proposal
5. **No Vote Delegation**: Users must vote directly, cannot delegate voting power

### Best Practices for Users

**For Researchers/Proposers**:
- Provide detailed, accurate project descriptions
- Set realistic funding goals and milestones
- Submit verifiable completion proof and metrics
- Plan milestone funding amounts to cover incremental work

**For Contributors**:
- Thoroughly review proposals before voting or contributing
- Verify proposer reputation and past projects when possible
- Contribute amounts you're comfortable potentially losing
- Monitor milestone progress after funding

**For Voters**:
- Vote within the 1440-block voting period
- Consider project feasibility and proposer credibility
- Review funding goals relative to project scope

### Recommended Improvements for Production

1. Implement refund mechanism for failed or abandoned projects
2. Add multi-signature approval for large milestone releases
3. Include dispute resolution or arbitration system
4. Enable proposal amendments before voting
5. Add time-lock for fund withdrawals
6. Implement reputation system for proposers
7. Add emergency pause functionality for contract owner

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation restricted to contract owner |
| u101 | err-not-found | Requested proposal or milestone does not exist |
| u102 | err-unauthorized | Caller lacks permission for this operation |
| u103 | err-already-voted | User has already voted on this proposal |
| u104 | err-voting-closed | Voting period has ended or not yet ended |
| u105 | err-insufficient-funds | Proposal is not fully funded |
| u106 | err-invalid-milestone | Milestone limit reached or invalid milestone |
| u107 | err-milestone-not-completed | Milestone is not marked as complete |
| u108 | err-already-exists | Resource already exists (e.g., completed milestone) |
| u109 | err-invalid-amount | Amount must be greater than zero or goal exceeded |
| u110 | err-proposal-not-approved | Proposal has not been approved by voting |

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/your-feature`
3. Write tests for new functionality
4. Ensure all tests pass: `npm test`
5. Check contract compiles: `clarinet check`
6. Commit changes: `git commit -am 'Add new feature'`
7. Push to branch: `git push origin feature/your-feature`
8. Submit a pull request

### Development Standards

- Follow Clarity best practices and style guide
- Include comprehensive unit tests for all functions
- Document all public functions and complex logic
- Update README.md for any API changes

## License

ISC License - See LICENSE file for details

---

**Built with Clarity on Stacks Blockchain**

For questions, issues, or suggestions, please open an issue on the project repository.
