# Foundry Smart Contract Lottery

> First commit: Project setup only. Lottery logic coming soon.
> This README covers how to set up the project, use the Makefile, and manage `.env`.

## Prerequisites

You need these installed before you start:

- [git](https://git-scm.com/) — check with `git --version`
- [Foundry](https://book.getfoundry.sh/getting-started/installation) — check with `forge --version`, `cast --version`, `anvil --version`
- [make](https://www.gnu.org/software/make/) — check with `make --version`
  - macOS: already installed with Xcode tools
  - Linux: `sudo apt install make`

## Quickstart - New Project Setup

### 1. Create the project

```bash
forge init
# If folder is not empty:
forge init --force
```

### 2. Set up `foundry.toml`

`foundry.toml` is already in this repo. It locks:

- `src = "src"`, `out = "out"`, `libs = ["lib"]`
- `solc = "0.8.19"` — locked compiler, never floating
- `optimizer = true`, `optimizer_runs = 200`
- `fs_permissions` for reading `broadcast/`
- `[rpc_endpoints]` for `sepolia` and `mainnet` from `.env`

Do not change it after Day 1 — changing `solc` or `optimizer_runs` changes bytecode and gas snapshots.

### 3. Set up `.env` and `.env.example`

```bash
cp .env.example .env
# Now open .env and fill in your real values
```

| File           | What it is                                                      | On GitHub?     |
| :------------- | :-------------------------------------------------------------- | :------------- |
| `.env`         | Your real secrets — RPC URL with API key, your sender address   | No, ignored    |
| `.env.example` | Template with fake placeholders — shows what variables you need | Yes, committed |

`.gitignore` has:

```gitignore
.env
!.env.example
```

`!` means exception — ignore `.env`, but do NOT ignore `.env.example`.

### 4. Set up keystores (no raw private keys)

```bash
# Anvil (local, test only)
cast wallet import anvilDefaultKey0 --interactive

# Sepolia (testnet)
cast wallet import my-sepolia --interactive

# Mainnet (real funds, separate key)
cast wallet import my-mainnet --interactive
```

Check what you have:

```bash
cast wallet list
```

We never use `--private-key` in commands or files. We use `--account <keystore-name>` + `--sender <address>`. Foundry will prompt for your keystore password.

### 5. Install dependencies

```bash
make install
# or
forge install foundry-rs/forge-std@v1.9.2 --no-commit
forge install smartcontractkit/chainlink-evm@contracts-v2.0.0 --no-commit
```

All dependencies are pinned to a version/tag. Never install `latest`.

## What does the Makefile do?

The Makefile is a shortcut for long `forge` commands. You write the long flags once in the Makefile, then type a short command.

**Zero hardcode rule:** The Makefile has no values in it. Everything comes from `.env` — contract name, deploy script, RPC URLs, chain IDs, accounts, gas multiplier. To reuse this Makefile in another project, you only change `.env`, never the Makefile.

### Most used commands

```bash
make help           # List all commands
make anvil          # Start local Anvil node (terminal 1)
make build          # Compile: forge build
make test           # Run tests: forge test -vv
make test-fork      # Run tests on Sepolia fork
make deploy-anvil   # Deploy to Anvil (safe, default)
make deploy-sepolia # Deploy to Sepolia (with --verify --slow)
make interact       # Run Interactions script on Anvil
make interact-sepolia # Run Interactions script on Sepolia
make coverage       # Test coverage
make snapshot       # Gas snapshot
make format         # Format code: forge fmt
```

### Daily workflow

```bash
# Terminal 1
make anvil

# Terminal 2
make build
make test
make deploy-anvil
make interact
```

For Sepolia:

```bash
make deploy-sepolia
make interact-sepolia
```

`make deploy` defaults to Anvil, so you can't accidentally deploy to Sepolia.

## Project Structure

```
src/              # Contracts, e.g. Raffle.sol
script/           # Deploy + Interactions + HelperConfig
test/             # Unit + Integration tests
lib/              # Dependencies (forge-std, chainlink-evm)
foundry.toml      # Compiler + optimizer + RPC endpoints
Makefile          # Shortcuts, zero hardcode
.env              # Your real config (ignored, never commit)
.env.example      # Template config (committed)
```

## Security Checklist

- Never `--private-key 0x...` in command or file
- Never `--unlocked` on Sepolia / Mainnet
- Never put password in command, let Foundry prompt
- Never reuse Anvil key on Sepolia / Mainnet
- Always `--chain`, always `--account`, always `--sender`
- Always check `.gitignore` has `.env` before first `git add .`

## About This Project (TODO)

Lottery / Raffle contract using Chainlink VRF for randomness and Chainlink Automation for time-based draws. Details to be added after `Raffle.sol` is implemented.

```

```

## Tests

1. Write Deploy Scripts, so we can reuse
2. Write Tests, local chain, local forked anvil, local forked testnet, local forked mainnet
