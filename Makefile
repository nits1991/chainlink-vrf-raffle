# ============================================================
# Foundry Project Template Makefile - ZERO HARDCODE VERSION
# Everything comes from .env. Copy this file + .env.example
# to ANY new project, change only .env, never this file.
# ============================================================
-include .env
export

.PHONY: all help clean remove install update build test test-fork coverage snapshot format format-check anvil deploy deploy-anvil deploy-sepolia interact interact-sepolia

# ============================================================
# NO HARDCODED VALUES BELOW - all from .env
# ============================================================
# From .env:
# CONTRACT_NAME, DEPLOY_SCRIPT, INTERACT_SCRIPT
# ANVIL_ACCOUNT, ANVIL_SENDER, ANVIL_RPC_URL, ANVIL_CHAIN_ID
# SEPOLIA_ACCOUNT, SEPOLIA_SENDER, SEPOLIA_RPC_URL, SEPOLIA_CHAIN_ID
# GAS_ESTIMATE_MULTIPLIER

# --- NETWORK ARGS ---
ANVIL_ARGS := --rpc-url $(ANVIL_RPC_URL) \
	--chain $(ANVIL_CHAIN_ID) \
	--account $(ANVIL_ACCOUNT) \
	--sender $(ANVIL_SENDER) \
	--broadcast

SEPOLIA_ARGS := --rpc-url $(SEPOLIA_RPC_URL) \
	--chain $(SEPOLIA_CHAIN_ID) \
	--account $(SEPOLIA_ACCOUNT) \
	--sender $(SEPOLIA_SENDER) \
	--broadcast \
	--verify \
	--etherscan-api-key $(ETHERSCAN_API_KEY) \
	--slow \
	--gas-estimate-multiplier $(GAS_ESTIMATE_MULTIPLIER) \
	-vvvvv

SEPOLIA_ARGS_DRY_RUN := --rpc-url $(SEPOLIA_RPC_URL) \
	--chain $(SEPOLIA_CHAIN_ID) \
	--account $(SEPOLIA_ACCOUNT) \
	--sender $(SEPOLIA_SENDER) \
	-vvvvv

# ============================================================
# HELP
# ============================================================
help:
	@echo "Project: $(CONTRACT_NAME)"
	@echo "Usage:"
	@echo "  make anvil            - Start local Anvil node"
	@echo "  make build            - Compile contracts"
	@echo "  make test             - Run tests"
	@echo "  make test-fork        - Run tests on Sepolia fork"
	@echo "  make deploy-anvil    - Deploy to Anvil"
	@echo "  make deploy-sepolia  - Deploy to Sepolia"
	@echo "  make interact         - Run Interactions script on Anvil"
	@echo "  make coverage         - Test coverage"
	@echo "  make snapshot         - Gas snapshot"
	@echo "  make format           - Format code"

# ============================================================
# SETUP
# ============================================================
all: clean remove install update build

clean:; forge clean



install:; forge install foundry-rs/forge-std@v1.9.2 --no-commit --no-git && forge install smartcontractkit/chainlink-evm@contracts-v2.0.0 --no-commit --no-git && forge install OpenZeppelin/openzeppelin-contracts@v4.9.6 --no-commit --no-git && forge install Cyfrin/foundry-devops@0.4.0 --no-commit --no-git


update:; forge update

build:; forge build

# ============================================================
# TEST
# ============================================================
test:; forge test -vv

test-fork:; forge test --fork-url $(SEPOLIA_RPC_URL) -vv

coverage:; forge coverage

snapshot:; forge snapshot

format:; forge fmt

format-check:; forge fmt --check

# ============================================================
# LOCAL NODE
# ============================================================
anvil:; anvil -m 'test test test test test test test test test test test junk' --steps-tracing --block-time 1

# ============================================================
# DEPLOY
# ============================================================
deploy: deploy-anvil

deploy-anvil:
	@forge script $(DEPLOY_SCRIPT) $(ANVIL_ARGS)

deploy-sepolia:
	@forge script $(DEPLOY_SCRIPT) $(SEPOLIA_ARGS)

deploy-sepolia-dryRun:
	@forge script $(DEPLOY_SCRIPT) $(SEPOLIA_ARGS_DRY_RUN)
# ============================================================
# INTERACT
# ============================================================
interact:
	@forge script $(INTERACT_SCRIPT) $(ANVIL_ARGS)

interact-sepolia:
	@forge script $(INTERACT_SCRIPT) $(SEPOLIA_ARGS)
