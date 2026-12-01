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

// SPDX-License-Identifier: MIT

pragma solidity 0.8.19;

import {VRFConsumerBaseV2Plus} from "@chainlink/contracts/src/v0.8/vrf/VRFConsumerBaseV2Plus.sol";
import {VRFV2PlusClient} from "@chainlink/contracts/src/v0.8/vrf/libraries/VRFV2PlusClient.sol";

/**
 * @title A sample raffle contract
 * @author Nitin Aggarwal
 * @notice This contract is for creating and managing a raffle.
 * @dev Implements chainlink VRFv2.5
 */
contract Raffle {
    /*
    Error section, Prefix with contract name to avoid collisions with 2 underscores
    */
    error Raffle__NotEnoughETHSentToEnterRaffle();

    // cannot change , initialize in constructor, in Native currency
    uint256 private immutable i_entranceFee;
    uint256 private immutable i_interval; // interval b/w the lotteries in seconds
    address payable[] private s_players; // participants list
    uint256 private s_lastTimeStamp; // Raffle started time

    /* Events */
    event RaffleEntered(address indexed player); // New player entered the raffle

    constructor(uint256 entranceFee, uint256 interval) {
        i_entranceFee = entranceFee;
        i_interval = interval;
        s_lastTimeStamp = block.timestamp;
    }

    //1. People should be able to enter the raffle
    // 2. pay for raffle entry that will be added to money pool-which is the prize
    // 3. should be payable function to enter
    function enterRaffle() external payable {
        // require(msg.value>=i_entranceFee,"Not enough ETH to enter raffle!"); // not very gas efficient
        // require(msg.value >= i_entranceFee, Raffle__NotEnoughETHSentToEnterRaffle()); // works on specific compiler level
        if (msg.value < i_entranceFee) {
            revert Raffle__NotEnoughETHSentToEnterRaffle();
        }
        // since array was payable , each element needs to be payable as well
        s_players.push(payable(msg.sender));
        // should emits events whenever storage is updated
        // 1. Makes migration easier
        // Frontend Indexing of logging of events
        emit RaffleEntered(msg.sender);
        // normal flow
    }

    // 1. This fn should be picking the raffle winner
    // Get a random number to pick the winning player
    // should be automatically called based on how long lottries run
    function pickWinner() external {
        // enough time has passed

        if ((block.timestamp - s_lastTimeStamp) < i_interval) {
            revert();
        }
        //Get the random number from off chain , Oracle
        // VRF2.5 version of the chainlink
        // 1. Request RNG
        // 2. Get RNG
    }

    function getEntranceFee() external view returns (uint256) {
        return i_entranceFee;
    }
}

// 0x353cf49badd07ae24dddff73902c46051ced7fd4 ChainLink subscription admin address
