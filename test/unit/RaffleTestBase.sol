// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Test, console} from "forge-std/Test.sol";
import {Vm} from "forge-std/Vm.sol";
import {Raffle} from "../../src/Raffle.sol";
import {VRFCoordinatorV2_5Mock} from "@chainlink/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2_5Mock.sol";

contract RaffleTestBase is Test {
    Raffle public raffle;
    VRFCoordinatorV2_5Mock public vrfCoordinatorMock;
    
    uint256 public entranceFee;
    uint256 public interval;
    address public vrfCoordinator;
    bytes32 public gasLane;
    uint256 public subsriptionId;
    uint32 public callbackGasLimit;
    
    address public player1 = makeAddr("player1");
    address public player2 = makeAddr("player2");
    address public player3 = makeAddr("player3");
    uint256 public constant PLAYER_BALANCE = 10 ether;
    
    
    event RaffleEntered(address indexed player);
    event RaffleWinnerPicked(address indexed winner);
    event RequestedRandomWords(uint256 requestId);
    
    function setUp() public virtual {
        // Tests always deploy a fresh mock coordinator and raffle. This works
        // on Anvil and on a Sepolia fork without touching the live VRF system.
        vrfCoordinatorMock = new VRFCoordinatorV2_5Mock(0.25 ether, 1e9, 4e15);
        uint256 subscriptionId = vrfCoordinatorMock.createSubscription();
        vrfCoordinatorMock.fundSubscription(subscriptionId, 10_000 ether);

        entranceFee = 0.001 ether;
        interval = 30;
        vrfCoordinator = address(vrfCoordinatorMock);
        gasLane = bytes32(uint256(1));
        subsriptionId = subscriptionId;
        callbackGasLimit = 500_000;

        raffle = new Raffle(
            entranceFee,
            interval,
            vrfCoordinator,
            gasLane,
            subsriptionId,
            callbackGasLimit
        );
        vrfCoordinatorMock.addConsumer(subscriptionId, address(raffle));
        _fundPlayers();
    }
    
    function _fundPlayers() internal {
        vm.deal(player1, PLAYER_BALANCE);
        vm.deal(player2, PLAYER_BALANCE);
        vm.deal(player3, PLAYER_BALANCE);
    }
    
    // ===== Helpers =====
    
    function enterRaffleAs(address player, uint256 value) internal {
        vm.prank(player);
        raffle.enterRaffle{value: value}();
    }
    
    function fastForwardInterval() internal {
        vm.warp(block.timestamp + interval + 1);
        vm.roll(block.number + 1);
    }
    
    function performUpkeepAndGetRequestId() internal returns (uint256) {
        vm.recordLogs();
        raffle.performUpkeep("");
        Vm.Log[] memory logs = vm.getRecordedLogs();
        return abi.decode(logs[1].data, (uint256));
    }
    
    function fulfillWithRandomWord(uint256 requestId, uint256 randomWord) internal {
        uint256[] memory randomWords = new uint256[](1);
        randomWords[0] = randomWord;
        vrfCoordinatorMock.fulfillRandomWordsWithOverride(requestId, address(raffle), randomWords);
    }
}
