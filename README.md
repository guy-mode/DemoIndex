# DemoIndex

A Clarity smart contract for tracking on-chain demographic indices that reflect generational shifts, aging market dynamics, and wealth transfers across generations.

## Overview

DemoIndex provides a decentralized, transparent mechanism for recording and analyzing demographic data on the Stacks blockchain. The contract tracks population distributions, wealth concentrations, and intergenerational wealth transfers across six generational cohorts: Silent Generation, Baby Boomers, Generation X, Millennials, Generation Z, and Generation Alpha.

## Features

- **Generational Cohort Tracking**: Monitor demographic and economic metrics for six distinct generations
- **Wealth Transfer Recording**: Track and verify wealth transfer events between generations with immutable on-chain records
- **Demographic Snapshots**: Capture point-in-time population statistics including total population, median age, and dependency ratios
- **Index Value Management**: Maintain a base index value reflecting overall demographic economic conditions
- **Authorized Updater System**: Role-based access control for data updates while maintaining transparency
- **Weighted Index Calculation**: Compute demographic-weighted indices based on generational wealth distributions
- **Comprehensive Query Interface**: Read-only functions for accessing all stored demographic data

## Technical Specifications

**Blockchain**: Stacks
**Language**: Clarity
**Version**: 1.0.0
**Clarity Version**: 2
**Epoch**: 2.5

### Generational Cohorts

The contract defines six generational identifiers:

- `GENERATION-SILENT` (1): Silent Generation
- `GENERATION-BOOMER` (2): Baby Boomers
- `GENERATION-X` (3): Generation X
- `GENERATION-MILLENNIAL` (4): Millennials
- `GENERATION-Z` (5): Generation Z
- `GENERATION-ALPHA` (6): Generation Alpha

### Data Structures

#### Generation Metrics Map
Stores demographic and economic metrics for each generation:
- `population-percentage`: Population share in basis points (10000 = 100%)
- `wealth-percentage`: Wealth share in basis points
- `median-age`: Median age of the cohort
- `wealth-transfer-rate`: Annual transfer rate in basis points
- `last-updated`: Block height of last update

#### Wealth Transfers Map
Records intergenerational wealth transfer events:
- `from-generation`: Source generation ID
- `to-generation`: Destination generation ID
- `amount`: Transfer amount
- `timestamp`: Block height when recorded
- `recorded-by`: Principal that recorded the transfer

#### Demographic Snapshots Map
Stores overall demographic data points:
- `total-population`: Total population tracked
- `median-age-overall`: Overall median age
- `dependency-ratio`: Ratio of dependents to working age (basis points)
- `timestamp`: Block height when recorded
- `block-height`: Duplicate block height reference

### Error Codes

- `u100`: Owner-only operation
- `u101`: Invalid generation ID
- `u102`: Invalid value provided
- `u103`: Resource not found
- `u104`: Unauthorized access

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd DemoIndex
```

2. Navigate to the contract directory:
```bash
cd DemoIndex_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the installation:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Initialize a Generation

Initialize demographic metrics for a specific generation (contract owner only):

```clarity
(contract-call? .DemoIndex initialize-generation
    u2          ;; GENERATION-BOOMER
    u2500       ;; 25% of population
    u5300       ;; 53% of wealth
    u65         ;; median age 65
)
```

### Update Generation Metrics

Update existing metrics for a generation (authorized updaters only):

```clarity
(contract-call? .DemoIndex update-generation-metrics
    u4          ;; GENERATION-MILLENNIAL
    u2700       ;; 27% of population
    u1500       ;; 15% of wealth
    u35         ;; median age 35
    u150        ;; 1.5% annual wealth transfer rate
)
```

### Record Wealth Transfer

Log a wealth transfer event between generations:

```clarity
(contract-call? .DemoIndex record-wealth-transfer
    u2          ;; from GENERATION-BOOMER
    u4          ;; to GENERATION-MILLENNIAL
    u1000000    ;; transfer amount
)
```

### Record Demographic Snapshot

Capture a demographic snapshot at the current block:

```clarity
(contract-call? .DemoIndex record-demographic-snapshot
    u330000000  ;; total population (330 million)
    u38         ;; overall median age
    u6500       ;; dependency ratio (65%)
)
```

### Query Index Value

Retrieve the current index value:

```clarity
(contract-call? .DemoIndex get-index-value)
;; Returns: (ok u10000)  ;; 100.00%
```

### Query Generation Metrics

Get metrics for a specific generation:

```clarity
(contract-call? .DemoIndex get-generation-metrics u4)
;; Returns generation metrics for Millennials
```

### Calculate Weighted Index

Compute the weighted index based on generational wealth:

```clarity
(contract-call? .DemoIndex calculate-weighted-index)
;; Returns sum of wealth percentages for initialized generations
```

## Contract Functions Documentation

### Public Functions

#### initialize-generation
```clarity
(define-public (initialize-generation
    (generation-id uint)
    (pop-pct uint)
    (wealth-pct uint)
    (median-age uint)))
```
**Access**: Contract owner only
**Purpose**: Initialize demographic metrics for a generation cohort
**Parameters**:
- `generation-id`: Generation identifier (1-6)
- `pop-pct`: Population percentage in basis points (0-10000)
- `wealth-pct`: Wealth percentage in basis points (0-10000)
- `median-age`: Median age of the cohort

**Returns**: `(ok true)` on success

---

#### update-generation-metrics
```clarity
(define-public (update-generation-metrics
    (generation-id uint)
    (pop-pct uint)
    (wealth-pct uint)
    (median-age uint)
    (transfer-rate uint)))
```
**Access**: Authorized updaters only
**Purpose**: Update existing generation metrics
**Parameters**:
- `generation-id`: Generation identifier (1-6)
- `pop-pct`: Population percentage in basis points
- `wealth-pct`: Wealth percentage in basis points
- `median-age`: Median age of the cohort
- `transfer-rate`: Annual wealth transfer rate in basis points

**Returns**: `(ok true)` on success

---

#### record-wealth-transfer
```clarity
(define-public (record-wealth-transfer
    (from-gen uint)
    (to-gen uint)
    (amount uint)))
```
**Access**: Authorized updaters only
**Purpose**: Record an intergenerational wealth transfer event
**Parameters**:
- `from-gen`: Source generation ID (1-6)
- `to-gen`: Destination generation ID (1-6)
- `amount`: Transfer amount (must be > 0)

**Returns**: `(ok transfer-id)` - the ID of the recorded transfer

---

#### record-demographic-snapshot
```clarity
(define-public (record-demographic-snapshot
    (total-pop uint)
    (median-age uint)
    (dependency-ratio uint)))
```
**Access**: Authorized updaters only
**Purpose**: Record a point-in-time demographic snapshot
**Parameters**:
- `total-pop`: Total population (must be > 0)
- `median-age`: Overall median age
- `dependency-ratio`: Dependency ratio in basis points

**Returns**: `(ok snapshot-id)` - the ID of the recorded snapshot

---

#### update-index-value
```clarity
(define-public (update-index-value (new-value uint)))
```
**Access**: Authorized updaters only
**Purpose**: Update the base index value
**Parameters**:
- `new-value`: New index value (must be > 0)

**Returns**: `(ok new-value)` on success

---

#### add-authorized-updater
```clarity
(define-public (add-authorized-updater (updater principal)))
```
**Access**: Contract owner only
**Purpose**: Add a new authorized updater (max 10)
**Parameters**:
- `updater`: Principal address to authorize

**Returns**: `(ok true)` on success

---

### Read-Only Functions

#### get-index-value
```clarity
(define-read-only (get-index-value))
```
**Returns**: Current index value

---

#### get-generation-metrics
```clarity
(define-read-only (get-generation-metrics (generation-id uint)))
```
**Parameters**: `generation-id` - Generation to query
**Returns**: Generation metrics or `none` if not initialized

---

#### get-wealth-transfer
```clarity
(define-read-only (get-wealth-transfer (transfer-id uint)))
```
**Parameters**: `transfer-id` - Transfer event ID
**Returns**: Transfer details or `none` if not found

---

#### get-demographic-snapshot
```clarity
(define-read-only (get-demographic-snapshot (snapshot-id uint)))
```
**Parameters**: `snapshot-id` - Snapshot ID
**Returns**: Snapshot data or `none` if not found

---

#### get-total-wealth-tracked
```clarity
(define-read-only (get-total-wealth-tracked))
```
**Returns**: Cumulative wealth transfer amount tracked

---

#### get-last-update-block
```clarity
(define-read-only (get-last-update-block))
```
**Returns**: Block height of last index update

---

#### get-transfer-count
```clarity
(define-read-only (get-transfer-count))
```
**Returns**: Total number of wealth transfers recorded

---

#### get-snapshot-count
```clarity
(define-read-only (get-snapshot-count))
```
**Returns**: Total number of demographic snapshots recorded

---

#### calculate-weighted-index
```clarity
(define-read-only (calculate-weighted-index))
```
**Returns**: Sum of wealth percentages for Boomers, Gen X, Millennials, and Gen Z
**Note**: Returns `u0` if generations are not initialized

---

## Deployment Guide

### Local Development Network (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .DemoIndex get-index-value)
```

### Testnet Deployment

1. Configure your Testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

3. Verify deployment on [Stacks Explorer](https://explorer.stacks.co/?chain=testnet)

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml`

2. Ensure sufficient STX for deployment fees

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Initialize generations with real-world demographic data

5. Add authorized updaters for ongoing data maintenance:
```clarity
(contract-call? .DemoIndex add-authorized-updater 'SP...)
```

### Post-Deployment Steps

1. Initialize all six generation cohorts with current demographic data
2. Configure authorized updaters for regular metric updates
3. Set up automated processes for periodic snapshot recording
4. Establish data sources for wealth transfer event tracking
5. Document the contract address and share with stakeholders

## Security Notes

### Access Control

- **Contract Owner**: The deploying address has exclusive rights to:
  - Initialize generation cohorts
  - Add authorized updaters

- **Authorized Updaters**: Up to 10 principals can:
  - Update generation metrics
  - Record wealth transfers
  - Create demographic snapshots
  - Update index values

### Best Practices

1. **Owner Key Security**: Store the contract owner's private key in a hardware wallet or secure multi-signature setup

2. **Updater Management**:
   - Only authorize trusted data providers
   - Regularly audit the authorized updaters list
   - Maximum of 10 updaters enforced by contract

3. **Data Validation**:
   - All percentage values are capped at 10000 (100%)
   - Generation IDs must be between 1-6
   - Transfer amounts must be positive
   - Population values must be positive

4. **Immutability Considerations**:
   - Wealth transfer records cannot be modified once created
   - Demographic snapshots are permanent
   - Generation metrics can be updated but history is not preserved

5. **Testing**: Thoroughly test on testnet before mainnet deployment, especially:
   - Permission boundaries
   - Edge cases for percentage calculations
   - Large transfer amounts
   - Weighted index calculations

### Known Limitations

- Maximum 10 authorized updaters
- No built-in historical tracking for generation metrics (only current state)
- Weighted index calculation only includes 4 of 6 generations
- No mechanism to remove authorized updaters once added
- Transfer and snapshot counters increment indefinitely (no reset mechanism)

### Audit Recommendations

Before production use, consider:
- Independent security audit of the contract code
- Verification of demographic data sources
- Governance framework for authorized updater management
- Emergency pause mechanism (not currently implemented)
- Historical data preservation strategy

## License

This project is licensed under the terms specified in the project repository.

## Contributing

Contributions are welcome. Please submit issues and pull requests through the project repository.

## Support

For questions, issues, or support requests, please open an issue in the project repository.
