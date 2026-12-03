// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Test, console} from "forge-std/Test.sol";
import {DeployRaffle} from "../../script/DeployRaffle.s.sol";
import {Raffle} from "../../src/Raffle.sol";
import {HelperConfig, CodeConstants} from "../../script/HelperConfig.s.sol";
import {Vm} from "forge-std/Vm.sol";
import {VRFCoordinatorV2_5Mock} from "@chainlink/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2_5Mock.sol";

contract RaffleTest is Test, CodeConstants {
    Raffle public raffle; // will hold the contract addreess/abi
    HelperConfig public helperConfig;
    uint256 entranceFee;
    uint256 interval;
    address vrfCoordinator;
    bytes32 gasLane;
    uint256 subsriptionId;
    uint32 callbackGasLimit;

    address public player1 = makeAddr("player1"); // Mock players
    address public player2 = makeAddr("player2");
    uint256 public constant player1Balance = 10 ether; //
    uint256 public constant player2Balance = 10 ether;

    event RaffleEntered(address indexed player);
    event RaffleWinnerPicked(address indexed winner);

    modifier raffleEntered() {
        vm.prank(player1);
        raffle.enterRaffle{value: entranceFee}();
        vm.warp(block.timestamp + interval + 1);
        vm.roll(block.number + 1);
        _;
    }

    function setUp() external {
        DeployRaffle deployer = new DeployRaffle();
        (raffle, helperConfig) = deployer.run();
        // get all config variables in this contract storage
        HelperConfig.NetworkConfig memory config = helperConfig.getConfig();
        entranceFee = config.entranceFee;
        interval = config.interval;
        vrfCoordinator = config.vrfCoordinator;
        gasLane = config.gasLane;
        subsriptionId = config.subsriptionId;
        callbackGasLimit = config.callbackGasLimit;
        vm.deal(player1, player1Balance); // deal the player some money
        vm.deal(player2, player2Balance);
    }

    function testRaffleInitializesInOpenState() public view {
        assert(raffle.getRaffleState() == Raffle.RaffleState.OPEN);
    }

    /*//////////////////////////////////////////////////////////////
                             ENTER RAFFLE
    //////////////////////////////////////////////////////////////*/

    function testRevertWhenNotEnoughEntraceFeeWhenRaffleIsOpen() public {
        //check if revert when not enough entrance fee by player 1
        console.log("Actual Entrance Fee", entranceFee);
        console.log("Sent Entrance Fee", entranceFee - 1 wei);
        vm.startPrank(player1); // Next TX will be from player 1
        vm.expectRevert(
            abi.encodeWithSelector(Raffle.Raffle__NotEnoughETHSentToEnterRaffle.selector, entranceFee - 1 wei)
        );
        // This is a transaction that should revert
        raffle.enterRaffle{value: entranceFee - 1 wei}();
        vm.stopPrank();
    }

    function testRaffleUpdatesPlayersStorageOnEnterRaffle() public {
        //arrage
        vm.startPrank(player1);
        // act
        raffle.enterRaffle{value: entranceFee}();
        // assert
        assert(raffle.getPlayers(0) == player1);
        vm.stopPrank();
    }

    function testEnteringRaffleEmitsRaffleEnteredEvent() public {
        //arrage
        vm.startPrank(player1);
        // act
        vm.expectEmit(true, false, false, false, address(raffle));
        emit RaffleEntered(player1);
        // assert
        raffle.enterRaffle{value: entranceFee}();
        vm.stopPrank();
    }

    function testDontAllowPlayerToEnterWhileRaffleIsCalculating() public raffleEntered {
        //arrage

        raffle.performUpkeep("");
        // act
        vm.expectRevert(Raffle.Raffle__RaffleNotOpen.selector);
        raffle.enterRaffle{value: entranceFee}();
        // assert
    }

    /*//////////////////////////////////////////////////////////////
                      CHECK UPKEEP FUNCTIONALITY
    //////////////////////////////////////////////////////////////*/

    function testCheckUpKeepReturnFalseIfRaffleHasNoBalance() public {
        // arrage
        // Rafflr time has passed
        vm.warp(block.timestamp + interval + 1);
        vm.roll(block.number + 1);
        // act
        (bool upKeepNeeded,) = raffle.checkUpKeep("");
        // assert
        assert(!upKeepNeeded);
    }

    function testCheckUpKeepReturnFalseIfRaffleIsNotOpen() public raffleEntered {
        //arrage
        // vm.prank(player1);
        // raffle.enterRaffle{value: entranceFee}();
        // vm.warp(block.timestamp + interval + 1);
        // vm.roll(block.number + 1);
        raffle.performUpkeep("");
        //act
        (bool upKeepNeeded,) = raffle.checkUpKeep("");
        // assert
        assert(!upKeepNeeded);
    }

    /*//////////////////////////////////////////////////////////////
                   TEST PERFORMUPKEEP FUNCTIONALITY
    //////////////////////////////////////////////////////////////*/

    function testPerformUpkeepCanOnlyRunIfCheckUpKeepReturnsTrue() public raffleEntered {
        // arrange
        // vm.prank(player1);
        // raffle.enterRaffle{value: entranceFee}();
        // vm.warp(block.timestamp + interval + 1);
        // vm.roll(block.number + 1);
        //act
        raffle.performUpkeep("");
    }

    function testPerformUpKeepRevertsIfCheckUpKeepIsFalse() public {
        //arrange
        uint256 currentBalance = 0;
        uint256 numPlayers = 0;
        Raffle.RaffleState rState = raffle.getRaffleState();
        vm.prank(player1);
        raffle.enterRaffle{value: entranceFee}();
        currentBalance = address(raffle).balance;
        numPlayers = 1;

        // act
        vm.expectRevert(
            abi.encodeWithSelector(Raffle.Raffle__UpKeepNotNeeded.selector, currentBalance, numPlayers, rState)
        );
        raffle.performUpkeep("");
    }

    function testPerformUpKeepUpdatesRaffleStateAndEmitsRequestId() public raffleEntered {
        //arrange via modifier
        // vm.prank(player1);
        // raffle.enterRaffle{value: entranceFee}();
        // vm.warp(block.timestamp + interval + 1);
        // vm.roll(block.number + 1);
        //act
        // whatever logs are emitted , keep track
        vm.recordLogs();
        raffle.performUpkeep("");
        // stick the emitted logs in entries arrays
        Vm.Log[] memory entries = vm.getRecordedLogs();
        assertEq(entries.length, 2);
        assertEq(entries[1].topics[0], keccak256("RequestedRandomWords(uint256)"));
        //console.log("entries length", entries.length);
        ///console.logBytes32(entries[1].topics[0]);

        uint256 requestId = abi.decode(entries[1].data, (uint256));

        //assert
        Raffle.RaffleState raffleState = raffle.getRaffleState();
        assertGt(requestId, 0); // check if request Id is not zero.
        assert(uint256(raffleState) == 1); // check if raffle is calculating.
    }

    /*//////////////////////////////////////////////////////////////
                       TEST FULLFILLRANDOMWORDS
    //////////////////////////////////////////////////////////////*/

    modifier skipFork() {
        if (block.chainid != LOCAL_CHAIN_ID) {
            return;
        }
        _;
    }

    function testFullFilledRandomWordsCanOnlyBeCalledAfterPerformUpKeep(uint256 _randomRequestId)
        public
        raffleEntered
        skipFork
    {
        //arrange
        // act
        // assert
        // Ideally we should do fuzz testing to randomize requestId
        // Stateless Fuzz test
        vm.expectRevert(VRFCoordinatorV2_5Mock.InvalidRequest.selector);
        VRFCoordinatorV2_5Mock(vrfCoordinator).fulfillRandomWords(_randomRequestId, address(raffle));
    }

    // This is an End to End Test
    function testFullFillRandomWordsPicksWinnerAndResetsRaffleAndSendMoneyToWinner() public raffleEntered skipFork {
        //arrage
        // Play1 has already entered the raffle via modifiew
        uint256 additionalEntrants = 3; // total people in lottery is 4
        uint256 startingIndex = 1; // starting at 1 NOT 0
        address expectedWinner = address(1);
        for (uint256 i = startingIndex; i < startingIndex + additionalEntrants; i++) {
            address newPlayer = address(uint160(i)); // create a new address
            hoax(newPlayer, 1 ether); // Prank + Deal
            raffle.enterRaffle{value: entranceFee}();
        }
        uint256 startingTimeStamp = raffle.getLastTimeStamp();
        uint256 winnerStartingBalance = expectedWinner.balance;

        //act
        vm.recordLogs();
        raffle.performUpkeep("");
        Vm.Log[] memory entries = vm.getRecordedLogs();
        uint256 requestId = abi.decode(entries[1].data, (uint256));
        // Simulating getting back random words
        VRFCoordinatorV2_5Mock(vrfCoordinator).fulfillRandomWords(requestId, address(raffle));

        //assert
        address recentWinner = raffle.getRecentWinner();
        Raffle.RaffleState raffleState = raffle.getRaffleState();
        uint256 winnerBalance = recentWinner.balance;
        uint256 endingTimeStamp = raffle.getLastTimeStamp();
        uint256 prize = entranceFee * (additionalEntrants + 1);
        assert(recentWinner == expectedWinner);
        assert(winnerBalance == winnerStartingBalance + prize);
        assert(raffleState == Raffle.RaffleState.OPEN);
        assert(endingTimeStamp > startingTimeStamp);
    }
}
