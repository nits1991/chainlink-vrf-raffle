// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {RaffleTestBase} from "./RaffleTestBase.sol";

contract RaffleCheckUpKeepTest is RaffleTestBase {
    
    function testCheckUpKeep_AllConditionsMet_ReturnsTrue() public {
        // Arrange: All 4 conditions true
        enterRaffleAs(player1, entranceFee);  // hasPlayers + hasBalance
        fastForwardInterval();                 // timePassed
        // raffle is OPEN by default
        
        // Act
        (bool upKeepNeeded,) = raffle.checkUpKeep("");
        
        // Assert
        assertTrue(upKeepNeeded);
    }
}