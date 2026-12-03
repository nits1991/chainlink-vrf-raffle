// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {RaffleTestBase} from "./RaffleTestBase.sol";
import {Raffle} from "../../src/Raffle.sol";

contract RaffleFullCycleTest is RaffleTestBase {
    
    function testFullRaffleCycle_TwoConsecutiveRaffles_StateResetsProperly() public {
        // === FIRST RAFFLE ===
        enterRaffleAs(player1, entranceFee);
        enterRaffleAs(player2, entranceFee);
        fastForwardInterval();
        uint256 requestId1 = performUpkeepAndGetRequestId();
        fulfillWithRandomWord(requestId1, 0); // player1 wins
        
        address firstWinner = raffle.getRecentWinner();
        
        // Verify reset
        assertTrue(raffle.getRaffleState() == Raffle.RaffleState.OPEN);
        assertEq(address(raffle).balance, 0);
        
        // === SECOND RAFFLE ===
        enterRaffleAs(player2, entranceFee);
        enterRaffleAs(player3, entranceFee);
        fastForwardInterval();
        uint256 requestId2 = performUpkeepAndGetRequestId();
        fulfillWithRandomWord(requestId2, 1); // player3 wins (index 1)
        
        // Assert: completely independent
        assertTrue(raffle.getRecentWinner() != firstWinner);
        assertEq(raffle.getRecentWinner(), player3);
        assertGt(raffle.getLastTimeStamp(), block.timestamp - interval - 1);
        assertEq(address(raffle).balance, 0);
    }
}
