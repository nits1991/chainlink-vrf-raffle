// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Test} from "forge-std/Test.sol";
import {Vm} from "forge-std/Vm.sol";
import {Raffle} from "../../src/Raffle.sol";
import {VRFCoordinatorV2_5Mock} from "@chainlink/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2_5Mock.sol";

contract RaffleInvariantHandler is Test {
    Raffle public immutable raffle;
    VRFCoordinatorV2_5Mock public immutable coordinator;
    uint256 public immutable entranceFee;
    uint256 public immutable interval;
    uint256 public lastRequestId;

    constructor(Raffle raffle_, VRFCoordinatorV2_5Mock coordinator_, uint256 fee_, uint256 interval_) {
        raffle = raffle_;
        coordinator = coordinator_;
        entranceFee = fee_;
        interval = interval_;
        vm.deal(address(this), 1_000 ether);
    }

    function enterRaffle() external {
        if (raffle.getRaffleState() == Raffle.RaffleState.OPEN) {
            raffle.enterRaffle{value: entranceFee}();
        }
    }

    function advanceTime() external {
        vm.warp(block.timestamp + interval + 1);
        vm.roll(block.number + 1);
    }

    function performUpkeepIfNeeded() external {
        (bool needed,) = raffle.checkUpKeep("");
        if (needed) {
            vm.recordLogs();
            raffle.performUpkeep("");
            Vm.Log[] memory logs = vm.getRecordedLogs();
            for (uint256 i = 0; i < logs.length; i++) {
                if (
                    logs[i].emitter == address(raffle)
                        && logs[i].topics[0] == keccak256("RequestedRandomWords(uint256)")
                ) {
                    lastRequestId = abi.decode(logs[i].data, (uint256));
                }
            }
        }
    }

    function fulfillIfRequested(uint256 randomWord) external {
        if (lastRequestId != 0 && raffle.getRaffleState() == Raffle.RaffleState.CALCULATING) {
            uint256[] memory words = new uint256[](1);
            words[0] = randomWord;
            coordinator.fulfillRandomWordsWithOverride(lastRequestId, address(raffle), words);
            lastRequestId = 0;
        }
    }
}

contract RaffleInvariantTest is Test {
    Raffle public raffle;
    VRFCoordinatorV2_5Mock public coordinator;
    RaffleInvariantHandler public handler;
    uint256 public entranceFee;

    function setUp() public {
        coordinator = new VRFCoordinatorV2_5Mock(0.25 ether, 1e9, 4e15);
        uint256 subId = coordinator.createSubscription();
        coordinator.fundSubscription(subId, 100 ether);
        entranceFee = 0.001 ether;

        raffle = new Raffle(entranceFee, 30, address(coordinator), bytes32(uint256(1)), subId, 500_000);
        coordinator.addConsumer(subId, address(raffle));
        handler = new RaffleInvariantHandler(raffle, coordinator, entranceFee, 30);
        targetContract(address(handler));
    }

    function invariant_RaffleStateIsValid() public view {
        Raffle.RaffleState state = raffle.getRaffleState();
        assertTrue(state == Raffle.RaffleState.OPEN || state == Raffle.RaffleState.CALCULATING);
    }

    function invariant_BalanceIsMultipleOfEntranceFee() public view {
        assertEq(address(raffle).balance % entranceFee, 0);
    }
}
