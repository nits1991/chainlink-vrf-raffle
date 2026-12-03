// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Script} from "forge-std/Script.sol";
//Mock VRF Coordinator
import {VRFCoordinatorV2_5Mock} from "@chainlink/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2_5Mock.sol";
import {LinkToken} from "../test/mocks/LinkToken.sol";

abstract contract CodeConstants {
    uint256 public constant SEPOLIA_CHAIN_ID = 11155111;
    address public constant SEPOLIA_DEPLOYER_ACCOUNT_ADDRESS = 0x353cf49bADd07Ae24ddDff73902C46051CEd7fD4;
    uint256 public constant LOCAL_CHAIN_ID = 31337;
    address public constant SEPOLIA_VRF_COORDINATOR = 0x9DdfaCa8183c41ad55329BdeeD9F6A8d53168B1B;
    bytes32 public constant SEPOLIA_GAS_LANE = 0x787d74caea10b2b357790d5b5247c2f63d1d91572a9846f780606e4d953677ae;
    uint256 public constant SEPOLIA_CHAINLINK_SUBSCRIPTION_ID =
        56766844992369659489335708975408931521980825712707430136937460665390158211970;
    address public constant SEPOLIA_CHAINLINK_LINK_TOKEN_ADDRESS = 0x779877A7B0D9E8603169DdbD7836e478b4624789;

    /*
    VRF MOCK Values
    */
    uint96 public constant MOCK_BASE_FEE = 0.25 ether;
    uint96 public constant MOCK_GAS_PRICE_LINK = 1e9;
    //LINK-ETH Price
    int256 public constant MOCK_LINK_WEI_ETH_PRICE = 4e15;
}

contract HelperConfig is Script, CodeConstants {
    error HelperConfig__InvalidChainId(uint256 chainId);

    struct NetworkConfig {
        uint256 entranceFee;
        uint256 interval;
        address vrfCoordinator;
        bytes32 gasLane;
        uint256 subsriptionId;
        uint32 callbackGasLimit;
        address linkToken;
        address deployingAccount;
    }
    NetworkConfig public localNetworkConfig;
    mapping(uint256 chainId => NetworkConfig) public networkConfigs;

    constructor() {
        networkConfigs[SEPOLIA_CHAIN_ID] = getSepoliaEthConfig();
        //networkConfigs[LOCAL_CHAIN_ID] = getorCreateAnvilEthConfig();
    }

    // function getConfigByChainId(uint256 chainId) public view returns (NetworkConfig memory) {
    //     // check for invalid chain id and revert
    //     if (networkConfigs[chainId].entranceFee == 0) {
    //         // check if chain id is valid
    //         revert HelperConfig__InvalidChainId(chainId);
    //         // } else if (chainId == LOCAL_CHAIN_ID) {
    //         //     // check if chain id is local
    //         //     return getorCreateAnvilEthConfig();
    //     } else {
    //         // return network config for other chain ids
    //         return networkConfigs[chainId];
    //     }
    // }

    function getConfigByChainId(uint256 chainId) public returns (NetworkConfig memory) {
        if (networkConfigs[chainId].vrfCoordinator != address(0)) {
            return networkConfigs[chainId];
        } else if (chainId == LOCAL_CHAIN_ID) {
            return getorCreateAnvilEthConfig();
        } else {
            revert HelperConfig__InvalidChainId(chainId);
        }
    }

    function getConfig() public returns (NetworkConfig memory) {
        return getConfigByChainId(block.chainid);
    }

    function getSepoliaEthConfig() public pure returns (NetworkConfig memory) {
        return NetworkConfig({
            entranceFee: 0.01 ether,
            interval: 30, // 30 seconds
            vrfCoordinator: SEPOLIA_VRF_COORDINATOR, // VRF cordinator contract address
            gasLane: SEPOLIA_GAS_LANE, // gasLane ID
            subsriptionId: SEPOLIA_CHAINLINK_SUBSCRIPTION_ID,
            callbackGasLimit: 500000,
            linkToken: SEPOLIA_CHAINLINK_LINK_TOKEN_ADDRESS,
            deployingAccount: SEPOLIA_DEPLOYER_ACCOUNT_ADDRESS
        });
    }

    function getorCreateAnvilEthConfig() public returns (NetworkConfig memory) {
        // check if config already created
        if (localNetworkConfig.vrfCoordinator != address(0)) {
            return localNetworkConfig;
        }

        // Deploy Mock contract for anvil.
        vm.startBroadcast();
        VRFCoordinatorV2_5Mock vrfCoordinatorMock =
            new VRFCoordinatorV2_5Mock(MOCK_BASE_FEE, MOCK_GAS_PRICE_LINK, MOCK_LINK_WEI_ETH_PRICE);
        LinkToken linkToken = new LinkToken();
        vm.stopBroadcast();

        localNetworkConfig = NetworkConfig({
            entranceFee: 0.001 ether,
            interval: 30, // 30 seconds
            vrfCoordinator: address(vrfCoordinatorMock), // VRF cordinator contract address
            gasLane: SEPOLIA_GAS_LANE, // gasLane ID doesn't matter for local so can remain the same as sepolia
            subsriptionId: 0, // TBD:fix
            callbackGasLimit: 500000,
            linkToken: address(linkToken),
            deployingAccount: address(uint160(uint256(keccak256("foundry default caller"))))
        });
        return localNetworkConfig;
    }
}
