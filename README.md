# artTrace

A blockchain-based certificate of authenticity system for physical art on the Stacks blockchain. artTrace creates non-fungible certificates that track immutable ownership history and link to synthetic insurance derivatives, providing a complete provenance solution for physical artworks.

## Overview

artTrace is a Clarity smart contract that implements the SIP-009 NFT standard to create digital certificates of authenticity for physical artworks. Each certificate captures comprehensive metadata about the artwork, maintains an immutable ownership history, and supports linking to insurance policies for comprehensive asset protection.

## Features

### Core Functionality

- **NFT Certificates**: Creates non-fungible tokens representing certificates of authenticity for physical artworks
- **Comprehensive Metadata**: Stores detailed information including artist, title, creation date, physical ID, and metadata URI
- **Immutable Ownership History**: Maintains a complete, tamper-proof record of all ownership transfers
- **Authorized Certifiers**: Restricts minting to contract owner and authorized certifiers (museums, galleries, experts)
- **SIP-009 Compliance**: Fully implements the Stacks NFT standard for interoperability

### Advanced Features

- **Insurance Derivatives**: Links certificates to synthetic insurance policies with coverage details
- **Insurance Management**: Tracks policy ID, insurer, coverage amount, premium, and expiry
- **Provenance Notes**: Allows owners to add historical context and documentation to certificates
- **Transfer Tracking**: Automatically records timestamp and block height for each transfer
- **Authorization System**: Contract owner can authorize/deauthorize certifiers

## Technical Specifications

### Blockchain Details

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3.0
- **Standard**: SIP-009 NFT Trait
- **Token Type**: Non-fungible token (NFT)

### Data Structures

#### Art Metadata
```clarity
{
    artist: (string-ascii 100),
    title: (string-ascii 200),
    creation-date: uint,
    description: (string-utf8 500),
    physical-id: (string-ascii 100),
    metadata-uri: (string-ascii 256),
    certification-date: uint,
    certifier: principal
}
```

#### Ownership History
```clarity
{
    from: principal,
    to: principal,
    timestamp: uint,
    block-height: uint
}
```

#### Insurance Derivatives
```clarity
{
    policy-id: (string-ascii 100),
    insurer: principal,
    coverage-amount: uint,
    premium: uint,
    expiry-block: uint,
    active: bool
}
```

#### Provenance Notes
```clarity
{
    note: (string-utf8 500),
    author: principal,
    timestamp: uint
}
```

### Error Codes

- `u100` - Owner only operation
- `u101` - Not token owner
- `u102` - Token already exists
- `u103` - Token not found
- `u104` - Invalid metadata
- `u105` - Unauthorized operation
- `u106` - Invalid insurance

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Git](https://git-scm.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd artTrace
```

2. Install Clarinet if not already installed:
```bash
# macOS/Linux
brew install clarinet

# Windows
scoop install clarinet
```

3. Navigate to the contract directory:
```bash
cd artTrace_contract
```

4. Check the contract:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Minting a Certificate

Only the contract owner or authorized certifiers can mint new certificates:

```clarity
(contract-call? .artTrace mint-certificate
    "Leonardo da Vinci"                    ;; artist
    "Mona Lisa"                            ;; title
    u1503                                  ;; creation-date (year)
    u"Oil painting on poplar panel"       ;; description
    "LOUVRE-INV-779"                       ;; physical-id
    "ipfs://QmXx...metadata"               ;; metadata-uri
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; recipient
)
;; Returns: (ok u1) - token ID
```

### Transferring a Certificate

```clarity
(contract-call? .artTrace transfer
    u1                                     ;; token-id
    tx-sender                             ;; sender (must be current owner)
    'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG  ;; recipient
)
;; Returns: (ok true)
```

### Adding Insurance

Only the current token owner can add insurance:

```clarity
(contract-call? .artTrace add-insurance
    u1                                     ;; token-id
    "POL-2024-001"                        ;; policy-id
    'ST3PF13W7Z0RRM42A8VZRVFQ75SV1K26RXEP8YGKJ  ;; insurer
    u1000000000                           ;; coverage-amount (in micro-STX)
    u50000                                ;; premium
    u100000                               ;; expiry-block
)
;; Returns: (ok true)
```

### Adding Provenance Notes

```clarity
(contract-call? .artTrace add-provenance-note
    u1                                     ;; token-id
    u"Exhibited at Museum of Modern Art, NYC, 2024"
)
;; Returns: (ok u0) - note index
```

### Authorizing a Certifier

Only the contract owner can authorize certifiers:

```clarity
(contract-call? .artTrace set-certifier-authorization
    'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG  ;; certifier address
    true                                   ;; authorized
)
;; Returns: (ok true)
```

### Reading Certificate Metadata

```clarity
(contract-call? .artTrace get-art-metadata u1)
;; Returns: (ok (some { artist: "Leonardo da Vinci", title: "Mona Lisa", ... }))
```

### Checking Ownership History

```clarity
;; Get specific transfer record
(contract-call? .artTrace get-ownership-record u1 u0)
;; Returns: (ok (some { from: principal, to: principal, timestamp: uint, ... }))

;; Get transfer count
(contract-call? .artTrace get-transfer-count u1)
;; Returns: (ok u2)

;; Get full ownership summary
(contract-call? .artTrace get-full-ownership-history u1)
;; Returns: (ok { total-transfers: u2, current-owner: (some principal) })
```

### Checking Insurance Status

```clarity
;; Get insurance details
(contract-call? .artTrace get-insurance u1)
;; Returns: (ok (some { policy-id: "POL-2024-001", ... }))

;; Check if insurance is valid
(contract-call? .artTrace is-insurance-valid u1)
;; Returns: (ok true) if active and not expired
```

### Reading Provenance Notes

```clarity
;; Get note count
(contract-call? .artTrace get-provenance-note-count u1)
;; Returns: (ok u3)

;; Get specific note
(contract-call? .artTrace get-provenance-note u1 u0)
;; Returns: (ok (some { note: "...", author: principal, timestamp: uint }))
```

## Contract Functions Documentation

### Public Functions

#### NFT Standard Functions

**`transfer`**
```clarity
(transfer (token-id uint) (sender principal) (recipient principal))
```
Transfers ownership of a certificate to a new principal. Automatically records the transfer in the ownership history.

**`get-last-token-id`**
```clarity
(get-last-token-id)
```
Returns the ID of the most recently minted certificate.

**`get-token-uri`**
```clarity
(get-token-uri (token-id uint))
```
Returns the metadata URI for a given token.

**`get-owner`**
```clarity
(get-owner (token-id uint))
```
Returns the current owner of a given token.

#### Certificate Management

**`mint-certificate`**
```clarity
(mint-certificate
    (artist (string-ascii 100))
    (title (string-ascii 200))
    (creation-date uint)
    (description (string-utf8 500))
    (physical-id (string-ascii 100))
    (metadata-uri (string-ascii 256))
    (recipient principal)
)
```
Mints a new certificate of authenticity. Restricted to contract owner and authorized certifiers.

**`add-insurance`**
```clarity
(add-insurance
    (token-id uint)
    (policy-id (string-ascii 100))
    (insurer principal)
    (coverage-amount uint)
    (premium uint)
    (expiry-block uint)
)
```
Links an insurance policy to a certificate. Only callable by token owner.

**`update-insurance-status`**
```clarity
(update-insurance-status (token-id uint) (active bool))
```
Updates the active status of an insurance policy. Callable by token owner or insurer.

**`add-provenance-note`**
```clarity
(add-provenance-note (token-id uint) (note (string-utf8 500)))
```
Adds a provenance note to a certificate's history. Only callable by token owner.

**`set-certifier-authorization`**
```clarity
(set-certifier-authorization (certifier principal) (authorized bool))
```
Authorizes or deauthorizes an address to mint certificates. Only callable by contract owner.

### Read-Only Functions

**`get-art-metadata`**
```clarity
(get-art-metadata (token-id uint))
```
Returns complete metadata for a certificate.

**`get-ownership-record`**
```clarity
(get-ownership-record (token-id uint) (transfer-index uint))
```
Returns a specific ownership transfer record.

**`get-transfer-count`**
```clarity
(get-transfer-count (token-id uint))
```
Returns the total number of transfers for a token.

**`get-insurance`**
```clarity
(get-insurance (token-id uint))
```
Returns insurance policy details for a certificate.

**`is-insurance-valid`**
```clarity
(is-insurance-valid (token-id uint))
```
Checks if insurance is active and not expired.

**`get-provenance-note`**
```clarity
(get-provenance-note (token-id uint) (note-index uint))
```
Returns a specific provenance note.

**`get-provenance-note-count`**
```clarity
(get-provenance-note-count (token-id uint))
```
Returns the total number of provenance notes for a token.

**`is-authorized-certifier`**
```clarity
(is-authorized-certifier (certifier principal))
```
Checks if an address is authorized to mint certificates.

**`get-full-ownership-history`**
```clarity
(get-full-ownership-history (token-id uint))
```
Returns a summary of ownership history including total transfers and current owner.

## Deployment Guide

### Using Clarinet

1. **Configure deployment settings** in `Clarinet.toml`:
```toml
[contracts.artTrace]
path = 'contracts/artTrace.clar'
clarity_version = 3
epoch = 'latest'
```

2. **Deploy to devnet** for testing:
```bash
clarinet integrate
```

3. **Deploy to testnet**:
```bash
clarinet deployment generate --testnet
clarinet deployment apply -p <deployment-plan>
```

4. **Deploy to mainnet**:
```bash
clarinet deployment generate --mainnet
clarinet deployment apply -p <deployment-plan>
```

### Manual Deployment

1. Compile the contract:
```bash
clarinet check
```

2. Use the Stacks CLI or web interface to deploy:
```bash
stx deploy_contract artTrace contracts/artTrace.clar --testnet
```

### Post-Deployment Steps

1. **Verify contract deployment** on a block explorer
2. **Authorize initial certifiers** using `set-certifier-authorization`
3. **Test minting** a certificate on testnet
4. **Document contract address** for frontend integration

## Security Notes

### Access Control

- **Minting**: Restricted to contract owner and authorized certifiers
- **Transfer**: Only current owner can initiate transfers
- **Insurance**: Only owner can add; owner or insurer can update status
- **Provenance**: Only owner can add notes
- **Authorization**: Only contract owner can authorize certifiers

### Immutability

- **Ownership History**: Once recorded, transfer history cannot be modified
- **Metadata**: Certificate metadata is set at minting and cannot be changed
- **Provenance Notes**: Notes are append-only and cannot be deleted or modified

### Best Practices

1. **Certifier Authorization**: Carefully vet addresses before authorizing as certifiers
2. **Physical ID**: Use unique, verifiable identifiers for physical artworks
3. **Metadata URI**: Store metadata on decentralized storage (IPFS, Arweave)
4. **Insurance Verification**: Verify insurer addresses before adding policies
5. **Expiry Monitoring**: Check insurance expiry blocks regularly
6. **Transfer Verification**: Always verify ownership before initiating transfers

### Known Limitations

- No mechanism to revoke or burn certificates once minted
- Metadata cannot be updated after minting (ensure accuracy before minting)
- Insurance policies are informational only; enforcement requires off-chain coordination
- Physical ID uniqueness is not enforced on-chain

### Audit Status

This contract has not undergone a formal security audit. Use in production environments at your own risk. Consider engaging a professional audit firm before mainnet deployment.

## Integration

### Frontend Integration

Use [@stacks/connect](https://github.com/hirosystems/connect) for wallet integration:

```javascript
import { openContractCall } from '@stacks/connect';
import { uintCV, stringAsciiCV, stringUtf8CV, principalCV } from '@stacks/transactions';

// Mint certificate
await openContractCall({
  contractAddress: 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM',
  contractName: 'artTrace',
  functionName: 'mint-certificate',
  functionArgs: [
    stringAsciiCV('Artist Name'),
    stringAsciiCV('Artwork Title'),
    uintCV(2024),
    stringUtf8CV('Description'),
    stringAsciiCV('PHYSICAL-ID-001'),
    stringAsciiCV('ipfs://...'),
    principalCV('ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG')
  ],
  onFinish: (data) => console.log(data)
});
```

### Backend Integration

Use [@stacks/transactions](https://github.com/hirosystems/stacks.js) for server-side operations:

```javascript
import { makeContractCall, broadcastTransaction } from '@stacks/transactions';

const txOptions = {
  contractAddress: 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM',
  contractName: 'artTrace',
  functionName: 'get-art-metadata',
  functionArgs: [uintCV(1)],
  network: new StacksTestnet(),
  senderKey: privateKey
};

const transaction = await makeContractCall(txOptions);
const response = await broadcastTransaction(transaction, network);
```

## Use Cases

### Art Galleries

- Issue certificates for artworks at point of sale
- Track provenance as pieces move between collectors
- Link to insurance policies for high-value works
- Add exhibition history via provenance notes

### Museums

- Certify authenticity of permanent collection items
- Document loans and exhibitions in ownership history
- Maintain institutional insurance records on-chain
- Add scholarly research and restoration notes

### Private Collectors

- Verify authenticity when purchasing art
- Maintain complete ownership chain for resale
- Track insurance coverage and renewals
- Document condition reports and appraisals

### Insurance Providers

- Link policies directly to certified artworks
- Verify coverage status on-chain
- Manage policy activation/deactivation
- Access complete ownership and provenance history

## License

This project is provided as-is without warranty. Review and modify as needed for your use case.

## Contributing

Contributions are welcome. Please ensure all changes pass Clarinet checks and include appropriate tests.

## Support

For questions, issues, or feature requests, please open an issue on the project repository.
