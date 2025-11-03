# Hybrid Badge

A decentralized badge service enabling permissionless access and programmable workflows on the Stacks blockchain. Issue, manage, and verify digital badges with full on-chain transparency.

## Overview

Hybrid Badge provides a flexible, decentralized infrastructure for creating and managing digital badges. The system supports various use cases including achievements, credentials, memberships, and access tokens, all managed through smart contracts.

## Features

- **Permissionless Badge Creation**: Anyone can create badge types with custom parameters
- **Programmable Workflows**: Automated badge issuance and revocation logic
- **Role-Based Access Control**: Flexible permission system for badge management
- **Upgradeable Architecture**: Controller pattern for future enhancements
- **On-Chain Verification**: Transparent badge validation without intermediaries
- **Metadata Support**: Rich badge information stored on-chain

## Smart Contracts

### badge-controller

The core controller contract that handles:
- Badge type creation and configuration
- Badge issuance and revocation
- Permission and role management
- Upgrade logic for system evolution
- Badge verification and querying

## Architecture

The system operates through:
1. **Badge Types**: Define categories with specific rules and metadata
2. **Badge Instances**: Individual badges issued to users
3. **Controllers**: Admin roles that can manage badge lifecycle
4. **Verifiers**: Check badge validity and ownership
5. **Upgrade System**: Allow for protocol improvements over time

## Use Cases

- **Achievement Systems**: Gaming, education, professional development
- **Access Tokens**: Event tickets, membership cards, gated content
- **Credentials**: Certifications, qualifications, licenses
- **Reputation Systems**: Community contributions, trustworthiness
- **Identity Verification**: KYC/AML compliance, proof of attributes

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for testnet/mainnet deployment

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd hybrid-badge

# Run syntax check
clarinet check

# Run tests
npm test
```

### Development

```bash
# Add new contract
clarinet contract new <contract-name>

# Check contracts
clarinet check

# Run Clarinet console
clarinet console
```

## Testing

Tests are written using Vitest and can be run with:

```bash
npm test
```

## Deployment

Contracts can be deployed to:
- **Devnet**: Local development network
- **Testnet**: Stacks testnet for testing
- **Mainnet**: Production deployment

Configuration files are located in the `settings/` directory.

## Usage Examples

### Creating a Badge Type

```clarity
(contract-call? .badge-controller create-badge-type 
  "Achievement Badge"
  "For completing challenges"
  u100)
```

### Issuing a Badge

```clarity
(contract-call? .badge-controller issue-badge 
  u1 
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Verifying a Badge

```clarity
(contract-call? .badge-controller verify-badge 
  u1 
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## Security Considerations

- Permission checks enforced for all administrative functions
- Badge revocation capability for policy enforcement
- Upgrade mechanisms protected by governance
- All state changes are auditable on-chain

## Contributing

Contributions are welcome! Please ensure:
- Code follows Clarity best practices
- All tests pass before submitting PR
- Documentation is updated for new features

## License

MIT License

## Contact

For questions or support, please open an issue in the repository.
