# QuantumMint

A Stacks blockchain protocol providing synthetic exposure to quantum computing breakthroughs through tokenized positions, staking mechanisms, and breakthrough event tracking.

## Overview

QuantumMint enables users to gain financial exposure to advancements in quantum computing technology without directly investing in quantum hardware or research companies. The protocol tracks quantum breakthroughs across multiple categories including qubit development, algorithm improvements, hardware innovations, software advances, and error correction techniques.

## Features

- **Fungible Token (QMINT)**: Native protocol token representing quantum computing exposure
- **Staking System**: Stake QMINT tokens to earn rewards correlated with quantum breakthrough events
- **Breakthrough Tracking**: Oracle-based system for recording and validating quantum computing milestones
- **Dynamic Quantum Index**: Real-time index that increases based on the impact of recorded breakthroughs
- **Metrics Dashboard**: Track key quantum computing metrics such as qubit count, coherence time, and gate fidelity
- **Reward Multipliers**: Enhanced rewards based on stake duration and breakthrough frequency
- **Oracle Authorization**: Secure system for validating quantum computing data through authorized oracles
- **Lock Period Protection**: Minimum staking period to ensure protocol stability

## Technical Specifications

### Blockchain Details
- **Blockchain**: Stacks
- **Language**: Clarity
- **Token Standard**: SIP-010 Compatible Fungible Token
- **Contract Version**: 1.0.0

### Token Economics
- **Token Name**: QuantumMint
- **Token Symbol**: QMINT
- **Decimals**: 6
- **Initial Supply**: 1,000,000 QMINT (1,000,000,000,000 base units)
- **Minimum Stake**: 1 QMINT (1,000,000 base units)
- **Stake Reward Rate**: 1% per period (100 basis points)
- **Lock Period**: 144 blocks (~24 hours, assuming 10-minute blocks)

### Breakthrough Categories
1. **Qubit Development** (Category 1): Advances in qubit technology and scalability
2. **Algorithm Improvements** (Category 2): Novel quantum algorithms and optimizations
3. **Hardware Innovation** (Category 3): Quantum processor and infrastructure advances
4. **Software Advancement** (Category 4): Quantum software frameworks and tools
5. **Error Correction** (Category 5): Quantum error correction and fault tolerance

### Quantum Index
- **Starting Value**: 1.0 (1,000,000 base units with 6 decimals)
- **Impact Multiplier**: 10x on breakthrough impact scores
- **Dynamic Updates**: Index increases with each recorded breakthrough

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime for development and testing
- [Stacks CLI](https://docs.stacks.co/docs/cli) - Command-line interface for Stacks blockchain
- Node.js 16+ (for development tooling)

### Setup

1. Clone the repository:
```bash
git clone https://github.com/yourusername/QuantumMint.git
cd QuantumMint
```

2. Install Clarinet (if not already installed):
```bash
# macOS
brew install clarinet

# Linux/WSL
curl -L https://github.com/hirosystems/clarinet/releases/download/latest/clarinet-linux-x64.tar.gz | tar xz
```

3. Verify installation:
```bash
clarinet --version
```

4. Check the project:
```bash
clarinet check
```

## Usage Examples

### For Token Holders

#### Check Token Balance
```clarity
(contract-call? .QuantumMint get-balance 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

#### Transfer Tokens
```clarity
(contract-call? .QuantumMint transfer u1000000 tx-sender 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 none)
```

### For Stakers

#### Stake Tokens
```clarity
(contract-call? .QuantumMint stake u5000000)  ;; Stake 5 QMINT
```

#### Check Stake Information
```clarity
(contract-call? .QuantumMint get-stake tx-sender)
```

#### Calculate Pending Rewards
```clarity
(contract-call? .QuantumMint calculate-rewards tx-sender)
```

#### Claim Rewards
```clarity
(contract-call? .QuantumMint claim-rewards)
```

#### Unstake Tokens
```clarity
(contract-call? .QuantumMint unstake)
```

### For Contract Owner

#### Initialize Contract
```clarity
(contract-call? .QuantumMint initialize)
```

#### Mint New Tokens
```clarity
(contract-call? .QuantumMint mint u1000000 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

#### Add Oracle
```clarity
(contract-call? .QuantumMint add-oracle 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

#### Toggle Protocol Status
```clarity
(contract-call? .QuantumMint set-protocol-enabled true)
```

### For Authorized Oracles

#### Record Breakthrough
```clarity
(contract-call? .QuantumMint record-breakthrough
    u1  ;; Category: Qubit Development
    u500  ;; Impact score
    "New 100-qubit processor announced"
    (some 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7))
```

#### Update Quantum Metric
```clarity
(contract-call? .QuantumMint update-quantum-metric "qubit-count" u100)
```

#### Retrieve Breakthrough Data
```clarity
(contract-call? .QuantumMint get-breakthrough u1)
```

## Contract Functions Documentation

### Public Functions

#### Token Management

**initialize()**
- Initializes the contract and mints initial supply to contract owner
- Restricted to: Contract owner only
- Returns: `(ok true)` on success

**mint(amount, recipient)**
- Mints new QMINT tokens to specified recipient
- Parameters:
  - `amount` (uint): Number of tokens to mint (base units)
  - `recipient` (principal): Address to receive minted tokens
- Restricted to: Contract owner only
- Returns: `(ok true)` on success

**transfer(amount, sender, recipient, memo)**
- Transfers QMINT tokens between addresses
- Parameters:
  - `amount` (uint): Number of tokens to transfer
  - `sender` (principal): Sending address (must be tx-sender)
  - `recipient` (principal): Receiving address
  - `memo` (optional buff): Optional transfer memo
- Returns: `(ok true)` on success

#### Staking Functions

**stake(amount)**
- Stakes QMINT tokens to earn rewards
- Parameters:
  - `amount` (uint): Number of tokens to stake (minimum 1,000,000 base units)
- Requirements:
  - Protocol must be enabled
  - Amount must meet minimum threshold
  - User must not have existing stake
- Returns: `(ok true)` on success

**unstake()**
- Unstakes tokens and claims all accumulated rewards
- Requirements:
  - User must have active stake
  - Lock period must have elapsed (144 blocks)
- Returns: `(ok {unstaked: uint, rewards: uint})`

**claim-rewards()**
- Claims accumulated rewards without unstaking
- Requirements:
  - User must have active stake
  - Rewards must be greater than zero
- Returns: `(ok uint)` - Amount of rewards claimed

#### Oracle Functions

**record-breakthrough(category, impact-score, description, researcher)**
- Records a quantum computing breakthrough event
- Parameters:
  - `category` (uint): Breakthrough category (1-5)
  - `impact-score` (uint): Impact assessment score
  - `description` (string-ascii 256): Event description
  - `researcher` (optional principal): Associated researcher address
- Restricted to: Authorized oracles only
- Returns: `(ok uint)` - Breakthrough ID

**update-quantum-metric(metric-name, value)**
- Updates a quantum computing metric
- Parameters:
  - `metric-name` (string-ascii 64): Name of metric
  - `value` (uint): New metric value
- Restricted to: Authorized oracles only
- Returns: `(ok true)` on success

#### Administrative Functions

**add-oracle(oracle)**
- Authorizes an address as an oracle
- Parameters:
  - `oracle` (principal): Address to authorize
- Restricted to: Contract owner only
- Returns: `(ok true)` on success

**remove-oracle(oracle)**
- Removes oracle authorization from an address
- Parameters:
  - `oracle` (principal): Address to deauthorize
- Restricted to: Contract owner only
- Returns: `(ok true)` on success

**set-protocol-enabled(enabled)**
- Enables or disables protocol staking functionality
- Parameters:
  - `enabled` (bool): New protocol state
- Restricted to: Contract owner only
- Returns: `(ok true)` on success

### Read-Only Functions

**get-balance(account)**
- Returns token balance for an account
- Parameters:
  - `account` (principal): Address to query
- Returns: `(ok uint)` - Token balance

**get-total-supply()**
- Returns total token supply
- Returns: `(ok uint)` - Total supply

**get-name()**
- Returns token name
- Returns: `(ok "QuantumMint")`

**get-symbol()**
- Returns token symbol
- Returns: `(ok "QMINT")`

**get-decimals()**
- Returns token decimals
- Returns: `(ok u6)`

**get-stake(user)**
- Returns stake information for a user
- Parameters:
  - `user` (principal): User address
- Returns: `(optional {amount: uint, staked-at: uint, rewards-accumulated: uint})`

**get-total-staked()**
- Returns total tokens staked across protocol
- Returns: `(ok uint)` - Total staked amount

**get-breakthrough(breakthrough-id)**
- Returns breakthrough event details
- Parameters:
  - `breakthrough-id` (uint): Breakthrough identifier
- Returns: `(optional {category: uint, impact-score: uint, timestamp: uint, description: string, researcher: optional principal})`

**get-breakthrough-count()**
- Returns total number of recorded breakthroughs
- Returns: `(ok uint)` - Breakthrough count

**get-quantum-metric(metric-name)**
- Returns quantum metric details
- Parameters:
  - `metric-name` (string-ascii 64): Metric identifier
- Returns: `(optional {value: uint, last-updated: uint, validator: principal})`

**is-authorized-oracle(oracle)**
- Checks if an address is an authorized oracle
- Parameters:
  - `oracle` (principal): Address to check
- Returns: `bool` - Authorization status

**get-quantum-index()**
- Returns current quantum index value
- Returns: `(ok uint)` - Current index

**get-protocol-enabled()**
- Returns protocol enabled status
- Returns: `(ok bool)` - Protocol status

**calculate-rewards(staker)**
- Calculates pending rewards for a staker
- Parameters:
  - `staker` (principal): Staker address
- Returns: `uint` - Calculated rewards amount

**get-contract-owner()**
- Returns contract owner address
- Returns: `(ok principal)` - Owner address

## Deployment Guide

### Local Development (Clarinet)

1. Create a new Clarinet project or use existing:
```bash
clarinet new my-quantum-project
cd my-quantum-project
```

2. Copy the QuantumMint contract to the contracts directory:
```bash
cp /path/to/QuantumMint.clar contracts/
```

3. Test the contract:
```bash
clarinet test
```

4. Start a local devnet:
```bash
clarinet integrate
```

### Testnet Deployment

1. Configure your Stacks wallet with testnet STX tokens from the [faucet](https://explorer.stacks.co/sandbox/faucet?chain=testnet)

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

3. Verify deployment:
```bash
clarinet deployments check --testnet
```

### Mainnet Deployment

1. Ensure you have sufficient STX for deployment fees

2. Update deployment configuration:
```bash
clarinet deployments generate --mainnet
```

3. Review the deployment plan carefully

4. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

5. Initialize the contract:
```bash
stacks-cli contract-call <contract-address> QuantumMint initialize
```

### Post-Deployment Steps

1. **Initialize Contract**: Call the `initialize()` function to mint initial supply
2. **Add Oracles**: Authorize trusted addresses as oracles using `add-oracle()`
3. **Configure Protocol**: Set protocol parameters as needed
4. **Verify Functionality**: Test key functions on testnet before mainnet usage
5. **Monitor Events**: Set up monitoring for breakthrough recordings and staking activity

## Security Notes

### Access Control
- **Contract Owner**: Has exclusive rights to mint tokens, manage oracles, and control protocol settings
- **Authorized Oracles**: Only authorized addresses can record breakthroughs and update quantum metrics
- **Stakers**: Can only manage their own stakes; cannot access others' funds

### Staking Security
- **Lock Period**: 144-block minimum lock prevents rapid stake/unstake manipulation
- **Stake Isolation**: Each user's stake is isolated and cannot be accessed by other users
- **Balance Checks**: All transfers validate sufficient balance before execution

### Oracle Trust Model
- Breakthrough recordings and metric updates depend on authorized oracles
- Oracle authorization is centrally managed by contract owner
- Consider implementing multi-signature oracle validation for production use
- Monitor oracle behavior and implement dispute resolution mechanisms

### Known Considerations

1. **Oracle Centralization**: The contract relies on authorized oracles for breakthrough data. Consider decentralizing oracle management through governance mechanisms.

2. **Reward Calculation**: Rewards are calculated based on blocks staked and quantum index. Large index increases can result in significant reward payouts.

3. **Token Supply**: The contract owner can mint unlimited tokens. Consider implementing supply caps or governance-based minting for production deployments.

4. **Lock Period**: The 144-block lock period is fixed. Users cannot access staked funds until this period expires, even in emergencies.

5. **Gas Costs**: Complex calculations in reward functions may result in higher transaction costs on-chain.

6. **Breakthrough Validation**: There is no on-chain mechanism to dispute or validate breakthrough recordings. Implement off-chain verification processes.

### Recommended Security Practices

- Conduct a professional smart contract audit before mainnet deployment
- Implement multi-signature controls for owner functions
- Set up monitoring and alerting for unusual contract activity
- Create an emergency pause mechanism for critical issues
- Establish clear governance processes for oracle management
- Consider implementing time-locks for critical administrative functions
- Document and test all upgrade procedures thoroughly
- Maintain secure key management practices for owner and oracle accounts

### Emergency Procedures

In case of critical issues:
1. Contract owner can disable protocol using `set-protocol-enabled(false)`
2. This prevents new stakes but allows existing stakers to unstake after lock period
3. Token transfers remain functional even when protocol is disabled
4. Develop and test incident response procedures before deployment

## Testing

Run the test suite:
```bash
clarinet test
```

Run specific test:
```bash
clarinet test tests/QuantumMint_test.ts
```

Check contract syntax:
```bash
clarinet check
```

## Development Roadmap

Future enhancements under consideration:
- Governance token for protocol parameter management
- Multi-signature oracle validation system
- Breakthrough dispute resolution mechanism
- Integration with real-world quantum computing data feeds
- Advanced reward distribution algorithms
- Cross-chain bridge for QMINT token
- NFT-based quantum research certificates
- Staking derivative tokens (stQMINT)

## Contributing

Contributions are welcome. Please follow these guidelines:
1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with clear description

## License

This project is provided as-is for educational and development purposes. Review and modify according to your needs before production deployment.

## Support

For questions, issues, or discussions:
- Open an issue in the GitHub repository
- Review the Clarity documentation: https://docs.stacks.co/clarity
- Join the Stacks community: https://discord.gg/stacks

## Disclaimer

This smart contract provides synthetic exposure to quantum computing breakthroughs and does not represent ownership in any quantum computing company, research project, or physical quantum hardware. Token values may be volatile and dependent on oracle data accuracy. Conduct thorough due diligence before interacting with this protocol.
