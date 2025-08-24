# ContentMod

A decentralized voting system smart contract built on the Stacks blockchain for community-driven content moderation decisions. ContentMod enables communities to democratically vote on content removal proposals through a transparent and secure voting mechanism.

## 🌟 Features

- **Decentralized Governance**: Community-driven content moderation without centralized control
- **Moderator Management**: Role-based system where only designated moderators can create proposals
- **Time-bound Voting**: Proposals have a fixed voting period (~7 days) to ensure timely decisions
- **Anti-Double Voting**: Prevents users from voting multiple times on the same proposal
- **Transparent Results**: All votes and results are publicly visible on the blockchain
- **Content Hash Tracking**: Links proposals to specific content using cryptographic hashes
- **Execution Tracking**: Tracks whether proposal results have been implemented

## 🏗️ Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 2
- **Epoch**: 2.5
- **Voting Duration**: 1,008 blocks (~7 days at 10 minutes per block)
- **Maximum Content Hash Length**: 64 ASCII characters
- **Maximum Description Length**: 256 UTF-8 characters

## 📦 Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) for local development
- [Node.js](https://nodejs.org/) (v16 or higher) for running tests
- [Stacks Wallet](https://wallet.hiro.so/) for mainnet interactions

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ContentMod
```

2. Navigate to the contract directory:
```bash
cd ContentMod_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
npm test
```

## 🚀 Usage Examples

### Deploying the Contract

1. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

2. Initialize the contract (must be called by contract deployer):
```clarity
(contract-call? .ContentMod initialize)
```

### Managing Moderators

Add a new moderator (owner only):
```clarity
(contract-call? .ContentMod add-moderator 'SP1EXAMPLE...)
```

Remove a moderator (owner only):
```clarity
(contract-call? .ContentMod remove-moderator 'SP1EXAMPLE...)
```

Check if a user is a moderator:
```clarity
(contract-call? .ContentMod is-moderator 'SP1EXAMPLE...)
```

### Creating Proposals

Moderators can create content moderation proposals:
```clarity
(contract-call? .ContentMod create-proposal 
  "abc123def456..." ;; Content hash
  u"This content violates community guidelines for spam") ;; Description
```

### Voting on Proposals

Any user can vote on active proposals:
```clarity
;; Vote FOR removal (true)
(contract-call? .ContentMod vote u0 true)

;; Vote AGAINST removal (false)  
(contract-call? .ContentMod vote u0 false)
```

### Checking Results

Get proposal details:
```clarity
(contract-call? .ContentMod get-proposal u0)
```

Get vote summary:
```clarity
(contract-call? .ContentMod get-proposal-summary u0)
```

Check if proposal passed:
```clarity
(contract-call? .ContentMod has-proposal-passed u0)
```

Execute a proposal after voting ends:
```clarity
(contract-call? .ContentMod execute-proposal u0)
```

## 📋 Contract Functions

### Public Functions

| Function | Parameters | Description |
|----------|------------|-------------|
| `initialize` | None | Initialize contract and set deployer as first moderator |
| `add-moderator` | `user: principal` | Add a new moderator (owner only) |
| `remove-moderator` | `user: principal` | Remove a moderator (owner only) |
| `create-proposal` | `content-hash: string-ascii 64`<br/>`description: string-utf8 256` | Create a new moderation proposal (moderators only) |
| `vote` | `proposal-id: uint`<br/>`support: bool` | Vote on a proposal (true = for removal) |
| `execute-proposal` | `proposal-id: uint` | Execute a proposal after voting ends |

### Read-Only Functions

| Function | Parameters | Return Type | Description |
|----------|------------|-------------|-------------|
| `get-proposal` | `proposal-id: uint` | `(optional proposal)` | Get proposal details |
| `get-vote` | `proposal-id: uint`<br/>`voter: principal` | `(optional vote)` | Get specific vote details |
| `is-moderator` | `user: principal` | `bool` | Check if user is a moderator |
| `get-next-proposal-id` | None | `uint` | Get current proposal counter |
| `has-proposal-passed` | `proposal-id: uint` | `(optional bool)` | Check if proposal passed (after voting ends) |
| `get-proposal-summary` | `proposal-id: uint` | `(optional summary)` | Get proposal vote summary |

### Data Structures

**Proposal Structure:**
```clarity
{
  content-hash: (string-ascii 64),
  description: (string-utf8 256), 
  proposer: principal,
  created-at: uint,
  ends-at: uint,
  votes-for: uint,
  votes-against: uint,
  executed: bool
}
```

**Vote Structure:**
```clarity
{
  vote: bool,
  voted-at: uint
}
```

## 🚀 Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`
2. Ensure you have sufficient STX for deployment fees
3. Deploy using Clarinet:
```bash
clarinet deploy --mainnet
```

### Post-Deployment Setup

1. Call `initialize()` to set up the contract owner as the first moderator
2. Add additional moderators using `add-moderator()`
3. Begin creating proposals for content moderation

## 🔒 Security Notes

### Access Control
- **Owner Privileges**: Only the contract deployer can add/remove moderators
- **Moderator Privileges**: Only moderators can create proposals
- **Public Voting**: Any user can vote on proposals
- **One Vote Per User**: The contract prevents double voting on the same proposal

### Voting Integrity
- Votes are immutable once cast
- Voting period is fixed and cannot be extended
- Proposal execution is separate from voting to allow verification

### Best Practices
1. **Content Hash Verification**: Always verify content hashes before voting
2. **Proposal Review**: Carefully review proposal descriptions and evidence
3. **Timely Participation**: Vote within the 7-day voting period
4. **Moderator Trust**: Only grant moderator privileges to trusted community members

### Known Limitations
- No vote delegation mechanism
- Fixed voting duration cannot be customized per proposal
- No minimum participation threshold for proposal validity
- Content removal execution must be handled off-chain

## 🧪 Testing

Run the test suite to verify contract functionality:

```bash
# Run all tests
npm test

# Run tests with coverage
npm run test:report

# Watch mode for development
npm run test:watch
```

## 📄 License

This project is licensed under the ISC License.

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📞 Support

For questions, issues, or contributions, please open an issue on the project repository.

---

*ContentMod - Empowering communities with decentralized content moderation*