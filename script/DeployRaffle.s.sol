// SPDX-License-Identifier: MIT

pragma solidity 0.8.19;

import {Script, console} from "forge-std/Script.sol";
import {Raffle} from "../src/Raffle.sol";
import {HelperConfig} from "script/HelperConfig.s.sol";
import {CreateSubscription, FundSubscription, AddConsumer} from "script/Interactions.s.sol";

contract DeployRaffle is Script {
    function run() external returns (Raffle, HelperConfig) {
        (Raffle raffle, HelperConfig helperConfig) = deployContract();
        console.log("Raffle deployed at:", address(raffle));
        console.log("HelperConfig deployed at:", address(helperConfig));
        return (raffle, helperConfig);
    }

    function deployContract() public returns (Raffle, HelperConfig) {
        HelperConfig helperConfig = new HelperConfig();
        // --> chain Id , local --> getAnvilEthConfig --> Deploy Mocks
        // --> chain Id , sepolia --> getSepoliaEthConfig --> Actual VRF Coordinator contracts
        HelperConfig.NetworkConfig memory config = helperConfig.getConfig();
        // Create Subscription
        if (config.subsriptionId == 0) {
            // Create a new chainlink VRF subscription
            CreateSubscription createSubscription = new CreateSubscription();
            (uint256 subId, address vrfCoordinator) =
                createSubscription.createSubscription(config.vrfCoordinator, config.deployingAccount);
            config.subsriptionId = subId;
            config.vrfCoordinator = vrfCoordinator;

            // Fund IT
            FundSubscription fundSubscription = new FundSubscription();
            fundSubscription.fundSubscription(config.vrfCoordinator, subId, config.linkToken, config.deployingAccount);
        }

        // Fund Subscription

        // Deploy Raffle
        vm.startBroadcast(config.deployingAccount);
        Raffle raffle = new Raffle(
            config.entranceFee,
            config.interval,
            config.vrfCoordinator,
            config.gasLane,
            config.subsriptionId,
            config.callbackGasLimit
        );
        vm.stopBroadcast();

        // Add Consumer
        AddConsumer addConsumer = new AddConsumer();
        addConsumer.addConsumer(address(raffle), config.vrfCoordinator, config.subsriptionId, config.deployingAccount);
        return (raffle, helperConfig);
    }
}
