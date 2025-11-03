## Description

This PR introduces the badge-controller contract, providing a decentralized badge management system with programmable workflows and flexible permission controls on the Stacks blockchain.

## Changes

### New Contract: `badge-controller`

A comprehensive controller system for managing digital badges with role-based access control and upgradeable architecture.

**Key Features:**

- **Badge Type Management**: Create and configure different types of badges with custom attributes
- **Permission System**: Granular role-based access control for badge operations
- **Badge Lifecycle**: Full support for issuance, revocation, and transfer operations
- **Upgradeable Design**: Built-in upgrade mechanisms for protocol evolution
- **Verification System**: On-chain badge verification and validation
- **Holder Statistics**: Track badge ownership and status for each user

**Core Functionality:**

1. **Badge Type Creation**
   - Define badge categories with unique properties
   - Set revocability and transferability flags
   - Track total issuance per type
   - Activate/deactivate badge types

2. **Permission Management**
   - Add and remove controllers with specific capabilities
   - Grant type-specific permissions to controllers
   - Admin controls for system-wide operations
   - Pause functionality for emergency situations

3. **Badge Operations**
   - Issue badges to users with optional metadata
   - Revoke badges when permitted
   - Transfer badges between holders
   - Prevent duplicate badge issuance per type

4. **Verification & Querying**
   - Verify badge ownership and validity
   - Check active badge status
   - Query holder statistics
   - Retrieve badge and badge type information

## Technical Details

- **Contract Size**: 431 lines of Clarity code
- **Data Structures**: 6 maps for efficient data organization
- **Error Handling**: 9 distinct error codes
- **Access Control**: Multi-level permission system
- **State Management**: Comprehensive tracking of badges and holders

## Security Features

- Admin-only functions for critical operations
- Permission checks on all badge operations
- Revocability controls at badge type level
- Transfer restrictions for non-transferable badges
- Pause mechanism for emergency response

## Testing

Contract passes all syntax checks with `clarinet check`.

## Default Configuration

- Contract paused: false
- Upgrade enabled: true
- All permissions require explicit grants
