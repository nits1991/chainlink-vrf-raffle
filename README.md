# Chainlink VRF Raffle

A smart-contract raffle built with Solidity and Foundry. Participants enter by paying an ETH fee. When the configured interval has passed, an Automation-compatible upkeep check allows a draw to start. Chainlink VRF v2.5 provides verifiable randomness to select the winner.

> **Project status:** Educational portfolio project. The test suite uses a local VRF coordinator mock. Sepolia deployment requires your own RPC endpoint, funded VRF subscription, and deployment account.

## Raffle lifecycle

1. **Enter:** A participant calls `enterRaffle` and pays at least the configured entrance fee.
2. **Check:** `checkUpKeep` reports whether enough time has passed, the raffle is open, and it has players and a balance.
3. **Request randomness:** `performUpkeep` changes the raffle state to `CALCULATING` and requests a random word from Chainlink VRF.
4. **Select and pay:** The VRF callback selects a winner, transfers the prize, clears the player list, and starts the next round.

The raffle has two states: `OPEN` and `CALCULATING`. Entries are accepted only while the raffle is open.

## Technology

- Solidity `0.8.19`
- [Foundry](https://book.getfoundry.sh/)
- Chainlink VRF v2.5
- Chainlink Automation-compatible upkeep checks
- Unit, edge-case, fuzz, invariant, and integration tests

## Repository structure

```text
src/                  Raffle contract
script/               Deployment, network config, and VRF subscription scripts
test/unit/            Unit and edge-case tests
test/fuzz/            Fuzz and invariant tests
test/integration/     Integration tests
test/mocks/           Test-only mocks
lib/                  Solidity dependencies
foundry.toml          Compiler settings and dependency remappings
Makefile              Build, test, and deployment shortcuts
```

## Prerequisites

Install:

- [Git](https://git-scm.com/)
- [Foundry](https://book.getfoundry.sh/getting-started/installation)
- `make` (optional, for Makefile shortcuts)

Confirm the tools are available:

```bash
git --version
forge --version
cast --version
anvil --version
make --version
```

## Clone and install dependencies

```bash
git clone https://github.com/nits1991/chainlink-vrf-raffle.git
cd chainlink-vrf-raffle

make install
```

The Makefile installs the pinned Forge Standard Library, Chainlink, OpenZeppelin, and Foundry DevOps dependencies. Install Solmate v6 separately:

```bash
git clone --depth 1 --branch v6 https://github.com/transmissions11/solmate lib/solmate
```

The `@solmate/` remapping is configured in `foundry.toml`.

## Build and test

Compile the contracts:

```bash
forge build
```

Run the full test suite:

```bash
forge test -vv
```

Run a specific test by name:

```bash
forge test --match-test testName -vvvv
```

Useful additional checks:

```bash
forge fmt --check
forge coverage
forge snapshot
```

Tests deploy a local VRF coordinator mock, so building and running the test suite do not require a live RPC endpoint, a real wallet, or a funded live VRF subscription.

The test suite includes:

- Unit tests for raffle entry, upkeep, state changes, and winner selection
- Edge cases such as insufficient entry fees, invalid upkeep, and failed ETH transfers
- Fuzz tests for different player counts, timing, and random values
- Invariant tests for valid raffle state and balance properties
- Integration tests for multi-step raffle behavior

## Local Anvil workflow

Start a local Anvil node in one terminal:

```bash
make anvil
```

In another terminal:

```bash
make build
make test
```

Local deployment and interaction targets require the Anvil account, sender, RPC URL, chain ID, contract name, and script paths referenced in the Makefile to be configured in `.env`.

```bash
make deploy-anvil
make interact
```

Use `make help` to list the Makefile targets.

## Optional: Sepolia deployment

Sepolia deployment is optional. It requires:

- A Sepolia RPC endpoint
- A Foundry keystore account and matching sender address
- An Etherscan API key for verification
- A funded Chainlink VRF v2.5 subscription with the raffle configured as a consumer

The Sepolia coordinator, gas lane, LINK token, deployer address, and subscription ID are configured in `script/HelperConfig.s.sol`. Verify that these values correspond to your intended account and subscription before broadcasting.

The Makefile expects its Sepolia settings (including RPC URL, account, sender, chain ID, Etherscan key, and gas multiplier) in `.env`. Review the target arguments before running:

```bash
make deploy-sepolia-dryRun
make deploy-sepolia
```

Never store private keys or keystore passwords in `.env`, source files, or shell history. Use a Foundry keystore and a dedicated testnet account. Do not commit real environment files or RPC URLs containing API keys.

## Continuous integration

GitHub Actions checks formatting, builds the project, and runs the Foundry test suite on pushes and pull requests.

## License

This project is intended to be open source and reusable. It is released under the MIT License, allowing anyone to use, modify, and distribute it, subject to the license terms. See the [`LICENSE`](LICENSE) file.
