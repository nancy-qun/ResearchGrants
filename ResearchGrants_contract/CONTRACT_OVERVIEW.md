# ResearchGrants Smart Contract

## Overview
A decentralized funding platform for environmental research projects built on the Stacks blockchain using Clarity smart contract language.

## Features

### 1. Proposal Submission
- Researchers can submit funding proposals with title, description, and funding goal
- Each proposal has a unique ID and tracks the proposer's address

### 2. Community Voting
- 10-day voting period (~1440 blocks)
- One vote per address per proposal
- Vote for or against proposals
- 60% approval threshold required
- Voting can be finalized after the voting period ends

### 3. Milestone-Based Fund Release
- Proposers can add up to 10 milestones per proposal
- Each milestone has a description, funding amount, and completion tracking
- Funds are released when milestones are marked complete
- Milestone completion requires proof and impact metrics

### 4. Impact Tracking
- Completion proof (200 character limit)
- Impact metrics (200 character limit)
- Timestamp tracking for proposal creation and milestone completion

### 5. Contribution System
- Community members can contribute STX to approved proposals
- Tracks individual contributions per user per proposal
- Automatically marks proposals as "funded" when goal is reached

## Contract States

### Proposal States
- **active**: During voting period
- **approved**: Voting passed, awaiting funding
- **rejected**: Voting failed
- **funded**: Funding goal reached
- **completed**: All milestones completed

## Key Functions

### Public Functions
- `submit-proposal` - Create a new research proposal
- `vote-on-proposal` - Cast a vote on an active proposal
- `finalize-voting` - Finalize voting and determine approval status
- `contribute-to-proposal` - Contribute STX to an approved proposal
- `add-milestone` - Add a milestone to a proposal (proposer only)
- `complete-milestone` - Mark milestone complete and release funds (proposer only)

### Read-Only Functions
- `get-proposal` - Get proposal details
- `get-milestone` - Get milestone details
- `get-proposal-milestones` - Get all milestones for a proposal
- `get-vote` - Check how a user voted
- `get-contribution` - Get contribution amount
- `get-proposal-count` - Total number of proposals
- `get-milestone-count` - Total number of milestones
- `is-proposal-approved` - Check if proposal is approved

## Error Codes
- `u100` - Owner only
- `u101` - Not found
- `u102` - Unauthorized
- `u103` - Already voted
- `u104` - Voting closed
- `u105` - Insufficient funds
- `u106` - Invalid milestone
- `u107` - Milestone not completed
- `u108` - Already exists
- `u109` - Invalid amount
- `u110` - Proposal not approved

## Security Features
- Access control (only proposers can manage their proposals)
- One vote per address limitation
- Voting period enforcement
- Funding goal validation
- Status-based state transitions

## Compilation Status
✅ Contract compiles successfully with Clarinet
⚠️ 15 warnings (unchecked data - expected for user inputs)

## Next Steps
1. Write comprehensive unit tests
2. Deploy to testnet for testing
3. Conduct security audit
4. Deploy to mainnet
