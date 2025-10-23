# BallotChain

A decentralized voting system smart contract framework for public referendum execution on the Stacks blockchain. BallotChain enables transparent, immutable, and secure voting mechanisms for creating referendums, casting votes, and tracking results on-chain.

## Features

- **Decentralized Referendum Creation**: Any user can create a public referendum with custom options and voting duration
- **Transparent Voting**: All votes are recorded on the blockchain, ensuring transparency and immutability
- **One Vote Per User**: Built-in safeguards prevent double voting
- **Time-Bound Voting Periods**: Referendums have defined start and end blocks for controlled voting windows
- **Multiple Voting Options**: Support for up to 10 different options per referendum
- **Creator Controls**: Referendum creators can manually close their referendums
- **Real-Time Results**: Query results and voting statistics at any time
- **Vote Verification**: Check if specific users have voted and retrieve their vote details

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Contract Version**: 1.0.0
- **Clarity Version**: 3
- **Maximum Options Per Referendum**: 10
- **Title Length**: Up to 256 UTF-8 characters
- **Description Length**: Up to 1024 UTF-8 characters
- **Option Text Length**: Up to 256 UTF-8 characters

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime packaged as a CLI tool
- Node.js (for testing and deployment scripts)
- Stacks wallet for testnet/mainnet deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd BallotChain
```

2. Navigate to the contract directory:
```bash
cd BallotChain_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Creating a Referendum

Create a new referendum with a title, description, voting duration, and options:

```clarity
(contract-call? .BallotChain create-referendum
    u"Should we implement feature X?"
    u"This referendum will determine if we should proceed with implementing feature X in our platform."
    u144  ;; Duration in blocks (approximately 1 day)
    (list u"Yes" u"No" u"Abstain")
)
```

### Casting a Vote

Vote on an existing referendum by specifying the referendum ID and option ID:

```clarity
(contract-call? .BallotChain cast-vote
    u1        ;; referendum-id
    u0        ;; option-id (e.g., 0 = "Yes")
)
```

### Checking Referendum Status

Get complete referendum details:

```clarity
(contract-call? .BallotChain get-referendum u1)
```

### Viewing Results

Get a summary of referendum results:

```clarity
(contract-call? .BallotChain get-results u1)
```

### Checking Vote Status

Verify if a specific user has voted:

```clarity
(contract-call? .BallotChain has-user-voted u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Closing a Referendum

Creators can manually close their referendum:

```clarity
(contract-call? .BallotChain close-referendum u1)
```

## Contract Functions Documentation

### Public Functions

#### `create-referendum`
Creates a new referendum.

**Parameters:**
- `title` (string-utf8 256): The referendum title
- `description` (string-utf8 1024): Detailed description
- `duration-blocks` (uint): Number of blocks the referendum will remain open
- `option-texts` (list 10 (string-utf8 256)): List of voting options

**Returns:** `(response uint uint)` - The new referendum ID on success

**Errors:**
- None (any user can create a referendum)

#### `cast-vote`
Cast a vote on an active referendum.

**Parameters:**
- `referendum-id` (uint): The referendum identifier
- `option-id` (uint): The selected option (0-indexed)

**Returns:** `(response bool uint)` - True on success

**Errors:**
- `err-not-found (u101)`: Referendum does not exist
- `err-already-voted (u102)`: User has already voted
- `err-referendum-closed (u103)`: Referendum is closed or outside voting period
- `err-invalid-option (u105)`: Selected option does not exist

#### `close-referendum`
Manually close a referendum (creator only).

**Parameters:**
- `referendum-id` (uint): The referendum to close

**Returns:** `(response bool uint)` - True on success

**Errors:**
- `err-not-found (u101)`: Referendum does not exist
- `err-unauthorized (u106)`: Caller is not the referendum creator
- `err-referendum-closed (u103)`: Referendum is already closed

### Read-Only Functions

#### `get-referendum`
Retrieve complete referendum details.

**Parameters:**
- `referendum-id` (uint): The referendum identifier

**Returns:** `(response (optional referendum-data) uint)`

#### `get-option`
Get details of a specific voting option.

**Parameters:**
- `referendum-id` (uint): The referendum identifier
- `option-id` (uint): The option identifier

**Returns:** `(response (optional option-data) uint)`

#### `has-user-voted`
Check if a user has voted in a referendum.

**Parameters:**
- `referendum-id` (uint): The referendum identifier
- `voter` (principal): The user's principal

**Returns:** `(response bool uint)`

#### `get-user-vote`
Retrieve a user's vote details.

**Parameters:**
- `referendum-id` (uint): The referendum identifier
- `voter` (principal): The user's principal

**Returns:** `(response (optional vote-record) uint)`

#### `get-referendum-count`
Get the total number of referendums created.

**Returns:** `(response uint uint)`

#### `is-referendum-open`
Check if a referendum is currently open for voting.

**Parameters:**
- `referendum-id` (uint): The referendum identifier

**Returns:** `(response bool uint)`

#### `get-results`
Get a summary of referendum results.

**Parameters:**
- `referendum-id` (uint): The referendum identifier

**Returns:** `(response result-summary uint)`

## Deployment Guide

### Testnet Deployment

1. Configure your Clarinet.toml with testnet settings
2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Ensure thorough testing on testnet
2. Update network configuration for mainnet
3. Deploy with Clarinet:
```bash
clarinet deploy --mainnet
```

### Manual Deployment

You can also deploy manually using the Stacks CLI or through the Stacks Explorer interface:

1. Build the contract:
```bash
clarinet check
```

2. Deploy via Stacks CLI:
```bash
stx deploy_contract BallotChain ./contracts/BallotChain.clar \
  --network testnet \
  --fee 5000
```

## Security Notes

### Implemented Security Features

1. **Vote Immutability**: Once cast, votes cannot be changed or deleted
2. **Double-Voting Prevention**: The contract enforces one vote per user per referendum
3. **Access Control**: Only referendum creators can close their own referendums
4. **Time-Based Validation**: Votes can only be cast within the defined voting period
5. **Option Validation**: The contract validates that selected options exist before recording votes

### Security Considerations

1. **Sybil Resistance**: This contract does not implement Sybil attack protection. Consider integrating with identity verification systems for high-stakes votes.

2. **Vote Privacy**: All votes are public and linked to wallet addresses. This is transparent but not anonymous.

3. **Creator Responsibility**: Referendum creators can close votes early. Consider whether this is appropriate for your use case.

4. **Block Height Dependencies**: The contract uses block height for timing. Be aware that block times can vary.

5. **Gas Fees**: Users must pay transaction fees to vote. Consider this in participation rate expectations.

### Best Practices

- Test thoroughly on testnet before mainnet deployment
- Clearly communicate voting periods to participants
- Consider implementing additional access controls for sensitive referendums
- Monitor referendum activity and results regularly
- Document the governance process around referendum creation
- Consider implementing a minimum voting threshold for valid results
- Ensure adequate duration for voting periods to allow participation

## Data Structures

### Referendum Data
```clarity
{
    title: (string-utf8 256),
    description: (string-utf8 1024),
    creator: principal,
    start-block: uint,
    end-block: uint,
    is-active: bool,
    total-votes: uint,
    option-count: uint
}
```

### Option Data
```clarity
{
    option-text: (string-utf8 256),
    vote-count: uint
}
```

### Voter Record
```clarity
{
    option-id: uint,
    voted-at-block: uint
}
```

## Error Codes

- `u100`: Owner-only operation (reserved for future use)
- `u101`: Referendum not found
- `u102`: User has already voted in this referendum
- `u103`: Referendum is closed or outside voting period
- `u104`: Referendum is active (reserved for future use)
- `u105`: Invalid option selected
- `u106`: Unauthorized operation

## Contributing

Contributions are welcome! Please ensure:

1. All tests pass
2. Code follows Clarity best practices
3. Security implications are documented
4. Changes are backwards compatible or properly versioned

## License

Please refer to the LICENSE file in the repository for licensing information.

## Support

For issues, questions, or contributions, please open an issue in the repository or contact the maintainers.
