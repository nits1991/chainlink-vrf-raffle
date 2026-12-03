// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {RaffleTestBase} from "./RaffleTestBase.sol";

contract RaffleCheckUpKeepEdgeCases is RaffleTestBase {
    
    function testCheckUpKeep_TimeNotPassed_ReturnsFalse() public {
        // Arrange: No time passed, but has players + balance + open
        enterRaffleAs(player1, entranceFee);
        
        (bool upKeepNeeded,) = raffle.checkUpKeep("");
        assertFalse(upKeepNeeded);
    }
    
    function testCheckUpKeep_NoBalance_ReturnsFalse() public {
        // Arrange: Time passed, but no players = no balance
        fastForwardInterval();
        
        (bool upKeepNeeded,) = raffle.checkUpKeep("");
        assertFalse(upKeepNeeded);
    }
    
    function testCheckUpKeep_NoPlayers_ReturnsFalse() public {
        // Arrange: Time passed, but no players entered
        fastForwardInterval();
        
        (bool upKeepNeeded,) = raffle.checkUpKeep("");
        assertFalse(upKeepNeeded);
    }
    
    function testCheckUpKeep_NotOpenState_ReturnsFalse() public {
        // Arrange: Move to CALCULATING
        enterRaffleAs(player1, entranceFee);
        fastForwardInterval();
        raffle.performUpkeep("");
        
        (bool upKeepNeeded,) = raffle.checkUpKeep("");
        assertFalse(upKeepNeeded);
    }
}
