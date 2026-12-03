// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {RaffleTestBase} from "./RaffleTestBase.sol";
import {Raffle} from "../../src/Raffle.sol";

contract RaffleStateEdgeCases is RaffleTestBase {
    
    function testStateTransitions_OpenToCalculatingToOpen() public {
        // Initial state: OPEN
        assertTrue(raffle.getRaffleState() == Raffle.RaffleState.OPEN);
        
        // Enter players
        enterRaffleAs(player1, entranceFee);
        enterRaffleAs(player2, entranceFee);
        
        // Time passes
        fastForwardInterval();
        
        // performUpkeep → CALCULATING
        uint256 requestId = performUpkeepAndGetRequestId();
        assertTrue(raffle.getRaffleState() == Raffle.RaffleState.CALCULATING);
        
        // fulfillRandomWords → OPEN
        fulfillWithRandomWord(requestId, 0);
        assertTrue(raffle.getRaffleState() == Raffle.RaffleState.OPEN);
    }
}
