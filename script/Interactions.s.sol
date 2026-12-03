// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Script, console} from "forge-std/Script.sol";
import {HelperConfig, CodeConstants} from "script/HelperConfig.s.sol";
import {VRFCoordinatorV2_5Mock} from "@chainlink/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2_5Mock.sol";
import {LinkToken} from "../test/mocks/LinkToken.sol";
import {DevOpsTools} from "@foundry-devops/DevOpsTools.sol";

contract CreateSubscription is Script {
    function createSubscriptionUsingConfig() public returns (uint256, address) {
        HelperConfig helperConfig = new HelperConfig();
        address vrfCoordinator = helperConfig.getConfig().vrfCoordinator;
        address deployingAccount = helperConfig.getConfig().deployingAccount;
        (uint256 subId,) = createSubscription(vrfCoordinator, deployingAccount);
        return (subId, vrfCoordinator);
    }

    function createSubscription(address vrfCoordinator, address deployingAddress) public returns (uint256, address) {
        console.log("Creating subscription on chain ID coordinator", block.chainid);
        console.log("VRF Coordinator", vrfCoordinator);
        vm.startBroadcast(deployingAddress);
        uint256 subId = VRFCoordinatorV2_5Mock(vrfCoordinator).createSubscription();
        vm.stopBroadcast();
        console.log("Subscription ID", subId);

        return (subId, vrfCoordinator);
    }

    function run() public {
        createSubscriptionUsingConfig();
    }
}

contract FundSubscription is Script, CodeConstants {
    uint256 public constant FUND_AMOUNT = 3 ether; // 3 LINK

    function fundSubscriptionUsingCOnfig() public {
        HelperConfig helperConfig = new HelperConfig();
        address vrfCoordinator = helperConfig.getConfig().vrfCoordinator;
        uint256 subId = helperConfig.getConfig().subsriptionId;
        address linkToken = helperConfig.getConfig().linkToken;
        address deployingAccount = helperConfig.getConfig().deployingAccount;
        fundSubscription(vrfCoordinator, subId, linkToken, deployingAccount);
    }

    function fundSubscription(address vrfCoordinator, uint256 subId, address linkToken, address deployingAccount)
        public
    {
        console.log("Funding subscription", subId);
        console.log("VRF Coordinator", vrfCoordinator);
        console.log("Chain ID", block.chainid);
        console.log("Link Token", linkToken);
        if (block.chainid == LOCAL_CHAIN_ID) {
            vm.startBroadcast();
            VRFCoordinatorV2_5Mock(vrfCoordinator).fundSubscription(subId, FUND_AMOUNT * 100);
            vm.stopBroadcast();
        } else {
            vm.startBroadcast(deployingAccount);
            LinkToken(linkToken).transferAndCall(vrfCoordinator, FUND_AMOUNT, abi.encode(subId));
            vm.stopBroadcast();
        }
    }

    function run() public {
        fundSubscriptionUsingCOnfig();
    }
}

contract AddConsumer is Script {
    function addConsumerUsingConfig(address _mostRecentDeployed) public {
        HelperConfig helperConfig = new HelperConfig();
        address vrfCoordinator = helperConfig.getConfig().vrfCoordinator;
        uint256 subId = helperConfig.getConfig().subsriptionId;
        address deployingAccount = helperConfig.getConfig().deployingAccount;
        addConsumer(_mostRecentDeployed, vrfCoordinator, subId, deployingAccount);
    }

    function addConsumer(address contractToAddToVrf, address vrfCoordinator, uint256 subId, address deployingAccount)
        public
    {
        console.log("Adding consumer:", contractToAddToVrf, "To VRF Coordinator:", vrfCoordinator);
        console.log("With Subscription ID:", subId, "On Chain ID:", block.chainid);
        vm.startBroadcast(deployingAccount);
        VRFCoordinatorV2_5Mock(vrfCoordinator).addConsumer(subId, contractToAddToVrf);
        vm.stopBroadcast();
    }

    function run() external {
        address mostRecentDeployed = DevOpsTools.get_most_recent_deployment("Raffle", block.chainid);
        addConsumerUsingConfig(mostRecentDeployed);
    }
}
