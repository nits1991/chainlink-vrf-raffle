// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {RaffleTestBase} from "./RaffleTestBase.sol";

contract RafflePerformUpkeepTest is RaffleTestBase {
    
    function testPerformUpkeep_ValidConditions_ChangesStateAndRequestsRandomness() public {
        // Arrange
        enterRaffleAs(player1, entranceFee);
        fastForwardInterval();
        
        // Act
        uint256 requestId = performUpkeepAndGetRequestId();
        
        // Assert
        assertEq(uint256(raffle.getRaffleState()), 1); // CALCULATING
        assertGt(requestId, 0);
    }
}