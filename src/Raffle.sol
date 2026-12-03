/* Layout of Contract and Functions
    // Layout of Contract:
    // 1. pragme solidity version
    // 2. imports
    // 3. custom errors
    // 4. interfaces, libraries,
    // 5. contracts
    // 5.1. Type declarations
    // 5.2. State variables
    // 5.3. Events
    // 5.4. Modifiers
    // 5.5. Functions

    // Layout of Functions:
    // 5.5.1. constructor
    // 5.5.2. receive function (if exists)
    // 5.5.3. fallback function (if exists)
    // 5.5.4. external
    // 5.5.5. public
    // 5.5.6. internal
    // 5.5.7. private
    // 5.5.8. view & pure functions
*/

// SPDX-License-Identifier: MIT

pragma solidity 0.8.19;

// Contract Interface
import {VRFConsumerBaseV2Plus} from "@chainlink/contracts/src/v0.8/vrf/VRFConsumerBaseV2Plus.sol";
//library
import {VRFV2PlusClient} from "@chainlink/contracts/src/v0.8/vrf/libraries/VRFV2PlusClient.sol";

/**
 * @title A sample raffle contract
 * @author Nitin Aggarwal
 * @notice This contract is for creating and managing a raffle.
 * @dev Implements chainlink VRFv2.5
 */
contract Raffle is VRFConsumerBaseV2Plus {
    /*
    Error section, Prefix with contract name to avoid collisions with 2 underscores
    */
    error Raffle__NotEnoughETHSentToEnterRaffle(uint256 value);
    error Raffle__FailedToSendWinnerFunds();
    error Raffle__RaffleNotOpen();
    error Raffle__UpKeepNotNeeded(uint256 currentBalance, uint256 numPlayers, RaffleState raffleState);
    /* Type Declarations */
    enum RaffleState {
        OPEN,
        CALCULATING
    }
    /*State Variables*/
    uint16 private constant REQUEST_CONFIRMATIONS = 3;
    uint32 private constant NUM_WORDS = 1;
    // cannot change , initialize in constructor, in Native currency
    uint256 private immutable i_entranceFee;
    uint256 private immutable i_interval; // interval b/w the lotteries in seconds
    bytes32 private immutable i_keyhash; // VRF chainlink gasLane keyhash
    uint256 private immutable i_subsriptionId;
    uint32 private immutable i_callbackGasLimit;
    address payable[] private s_players; // participants list
    uint256 private s_lastTimeStamp; // Raffle started time
    address private s_recentWinner;
    RaffleState private s_raffleState;

    /* Events */
    event RaffleEntered(address indexed player); // New player entered the raffle
    event RaffleWinnerPicked(address indexed winner);
    event RequestedRandomWords(uint256 requestId);

    // Passing vrfCoordinator from our constructor to VRFConsumerBaseV2Plus constructor
    constructor(
        uint256 entranceFee,
        uint256 interval,
        address vrfCoordinator,
        bytes32 gasLane,
        uint256 subsriptionId,
        uint32 callbackGasLimit
    ) VRFConsumerBaseV2Plus(vrfCoordinator) {
        // need to pass vrfCoordinator to VRFConsumerBaseV2Plus constructor
        i_entranceFee = entranceFee;
        i_interval = interval;
        i_keyhash = gasLane;
        i_subsriptionId = subsriptionId;
        i_callbackGasLimit = callbackGasLimit;
        s_lastTimeStamp = block.timestamp;
        s_raffleState = RaffleState.OPEN; // RaffleState(0)
    }

    /*
        //1. People should be able to enter the raffle
        // 2. pay for raffle entry that will be added to money pool-which is the prize
        // 3. should be payable function to enter
    */
    function enterRaffle() external payable {
        // First check if the raffle is even open to enter and then only accept money
        if (s_raffleState != RaffleState.OPEN) {
            revert Raffle__RaffleNotOpen();
        }
        if (msg.value < i_entranceFee) {
            revert Raffle__NotEnoughETHSentToEnterRaffle(msg.value);
        }

        // since array was payable , each element needs to be payable as well
        s_players.push(payable(msg.sender));
        /*
            // should emits events whenever storage is updated
            // 1. Makes migration easier
            // 2. Frontend Indexing of logging of events
        */
        emit RaffleEntered(msg.sender);
    }

    /*
         * @dev This is the function that the Chainlink Keeper nodes call continously
         * they look for `upkeepNeeded` to return True.
         * the following should be true for this to return true:
         * 1. The time interval has passed between raffle runs.
         * 2. The lottery is open.
         * 3. The contract has ETH.
         * 4. Implicity, your subscription is funded with LINK.
         * @param checkData The data to check against the upkeep condition. (ignored)
         * @return upKeepNeeded Whether the raffle needs to be upkept.
         * @return performData The data to pass to the performUpkeep function.
     */
    function checkUpKeep(
        bytes memory /*checkData*/
    )
        public
        view
        //override
        returns (
            bool upKeepNeeded, // initilized here already, no need to initialize in fn
            bytes memory /*performData*/
        )
    {
        // // Raffle has run for defined time and now that time is passed
        bool timeHasPassed = (block.timestamp - s_lastTimeStamp) >= i_interval;
        // Raffle is stil in Open state.
        bool raffleIsOpen = s_raffleState == RaffleState.OPEN;
        // Raffle has balance > 0
        bool hasBalance = address(this).balance > 0;
        // Raffle has players > 0
        bool hasPlayers = s_players.length > 0;
        // If all above conditions are true
        upKeepNeeded = timeHasPassed && raffleIsOpen && hasBalance && hasPlayers;
        return (upKeepNeeded, ""); // If true then it's time to pick winner
    }

    /* What performUpkeep needs to do
        * 1. This function should pick the raffle winner.
        * 2. Get a random number to pick the winning player.
        * 3. This should be called automatically based on how long lotteries run.
        * 4. The function name should be performUpkeep, since keeper nodes call it
        * to check whether upkeep is needed.
    */
    function performUpkeep(
        bytes calldata /*performData*/
    )
        external
    {
        // enough time has passed
        // checks
        // if ((block.timestamp - s_lastTimeStamp) < i_interval) {
        //     revert();
        // }
        (bool upKeepNeeded,) = checkUpKeep("");
        if (!upKeepNeeded) {
            revert Raffle__UpKeepNotNeeded(address(this).balance, s_players.length, s_raffleState);
        }
        // change the state to calculating
        s_raffleState = RaffleState.CALCULATING;
        /*
            //Get the random number from off chain , Oracle
            // VRF2.5 version of the chainlink
            // 1. Request RNG
            // 2. Get RNG
            @param
            req: - a struct containing following fields for randomness request:

            keyHash - Corresponds to a particular oracle job which uses
            that key for generating the VRF proof. Different keyHash’s have different gas price
            ceilings, so you can select a specific one to bound your maximum per request cost.

            subId  - The ID of the VRF subscription. Must be funded
            with the minimum subscription balance required for the selected keyHash.
            requestConfirmations - How many blocks you’d like the
            oracle to wait before responding to the request. See SECURITY CONSIDERATIONS
            for why you may want to request more. The acceptable range is
            [minimumRequestBlockConfirmations, 200].

            callbackGasLimit - How much gas you’d like to receive in your
            fulfillRandomWords callback. Note that gasleft() inside fulfillRandomWords
            may be slightly less than this amount because of gas used calling the function
            (argument decoding etc.), so you may need to request slightly more than you expect
            to have inside fulfillRandomWords. The acceptable range is
            [0, maxGasLimit]

            numWords - The number of uint256 random values you’d like to receive
            in your fulfillRandomWords callback. Note these numbers are expanded in a
            secure way by the VRFCoordinator from a single random value supplied by the oracle.

            extraArgs - abi-encoded extra args
        */

        // Use library code to construct the request object for ChainLink VRF
        VRFV2PlusClient.RandomWordsRequest memory req = VRFV2PlusClient.RandomWordsRequest({
            keyHash: i_keyhash,
            subId: i_subsriptionId,
            requestConfirmations: REQUEST_CONFIRMATIONS,
            callbackGasLimit: i_callbackGasLimit,
            numWords: NUM_WORDS,
            extraArgs: VRFV2PlusClient._argsToBytes(VRFV2PlusClient.ExtraArgsV1({nativePayment: false}))
        });

        // Sending the request to the VRF Contract which will call the oracle off chain
        uint256 requestId = s_vrfCoordinator.requestRandomWords(req);
        emit RequestedRandomWords(requestId);
    }

    function getEntranceFee() external view returns (uint256) {
        return i_entranceFee;
    }

    /*
        // overriden from VRFConsumerBaseV2Plus, the  VRFConsumerBaseV2Plus will callback
        // function to give us response with random words
        // CEI Pattern ,
        //
    */
    function fulfillRandomWords(uint256, uint256[] calldata randomWords) internal override {
        //checks

        // Effects --> State Changes
        uint256 indexOfWinner = randomWords[0] % s_players.length;
        address payable recentWinner = s_players[indexOfWinner];
        s_recentWinner = recentWinner;

        s_raffleState = RaffleState.OPEN; // reset the state for new raffle
        s_players = new address payable[](0); // clear the players list for new raffle
        s_lastTimeStamp = block.timestamp; // reset the last timestamp for new raffle
        emit RaffleWinnerPicked(recentWinner);

        // Interactions
        (bool success,) = recentWinner.call{value: address(this).balance}("");
        if (!success) {
            revert Raffle__FailedToSendWinnerFunds();
        }
    }

    function getRaffleState() external view returns (RaffleState) {
        return s_raffleState;
    }

    function getPlayers(uint256 index) external view returns (address) {
        return s_players[index];
    }

    function getLastTimeStamp() external view returns (uint256) {
        return s_lastTimeStamp;
    }

    function getRecentWinner() external view returns (address) {
        return s_recentWinner;
    }
}

// 0x353cf49badd07ae24dddff73902c46051ced7fd4 ChainLink subscription admin address
