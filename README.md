# Form Validation Library Evaluation Fatigue

A Clarity smart contract project exploring the complexity paradox in modern form validation libraries. This project implements two complementary contracts that demonstrate validation schema patterns and form state management on the Stacks blockchain.

## Overview

This project examines the philosophical tension between over-engineered validation solutions and simple state management, implemented as decentralized smart contracts. The system consists of two primary contracts that handle validation complexity metrics and form state management challenges.

## Contracts

### 1. validation-schema-overkill-coefficient

**Purpose**: Measures and tracks the complexity coefficient of validation schemas (Zod/Yup) when applied to simple forms like email + message field validation.

**Key Features**:
- Schema complexity scoring system
- Field validation rule tracking
- Overkill coefficient calculation
- Validation pattern analysis
- Historical complexity metrics

**Use Cases**:
- Evaluating validation library overhead
- Comparing schema complexity across implementations
- Tracking validation bloat over time
- Measuring developer cognitive load

### 2. form-state-management-existential-crisis

**Purpose**: Captures the realization moment when developers discover that controlled inputs with basic useState would have been sufficient instead of complex form libraries.

**Key Features**:
- Form state complexity tracking
- Library comparison metrics
- Crisis event logging
- State management pattern analysis
- Simplicity score calculation

**Use Cases**:
- Documenting form library selection decisions
- Tracking state management complexity
- Recording existential development moments
- Analyzing architecture decision outcomes

## Architecture

The system uses a dual-contract architecture:

```
Form-Validation-Library-Evaluation-Fatigue/
├── contracts/
│   ├── validation-schema-overkill-coefficient.clar
│   └── form-state-management-existential-crisis.clar
├── tests/
├── settings/
└── Clarinet.toml
```

## Technical Stack

- **Language**: Clarity (Smart Contract Language for Stacks)
- **Development Framework**: Clarinet
- **Blockchain**: Stacks
- **Testing**: Clarinet testing framework

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Basic understanding of Clarity smart contracts
- Node.js (for testing utilities)

### Installation

```bash
git clone <repository-url>
cd Form-Validation-Library-Evaluation-Fatigue
```

### Running Tests

```bash
clarinet test
```

### Contract Validation

```bash
clarinet check
```

## Smart Contract Design Principles

1. **No Cross-Contract Calls**: Each contract operates independently
2. **No Trait Usage**: Simplified implementation without trait abstractions
3. **Clean Clarity Syntax**: Following best practices for readability
4. **Comprehensive Logic**: 150+ lines per contract with complete feature sets

## Development Workflow

1. Main branch contains initialization files and documentation
2. Development branch contains all contract implementations
3. Pull requests move changes from development to main

## Project Philosophy

This project explores the irony of modern web development where simple problems (validating an email and message field) often receive complex solutions (heavyweight validation libraries). By implementing this concept as smart contracts, we create an immutable ledger of the ongoing battle between simplicity and over-engineering.

## Contributing

Contributions are welcome! Please ensure all contracts pass `clarinet check` before submitting pull requests.

## License

MIT License

## Contact

For questions or feedback, please open an issue in the repository.

---

*"Sometimes the real validation was the friends we made along the way."*
