// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {RaffleTestBase} from "./RaffleTestBase.sol";
import {Raffle} from "../../src/Raffle.sol";

contract RaffleFulfillRandomWordsTest is RaffleTestBase {
    
    function testFulfillRandomWords_SingleWinner_PicksWinnerResetsStateTransfersFunds() public {
        // Arrange
        enterRaffleAs(player1, entranceFee);
        fastForwardInterval();
        uint256 requestId = performUpkeepAndGetRequestId();
        uint256 winnerStartBalance = player1.balance;
        
        // Act: randomWord = 0 means index 0 (player1 wins)
        fulfillWithRandomWord(requestId, 0);
        
        // Assert
        assertEq(raffle.getRecentWinner(), player1);
        assertTrue(raffle.getRaffleState() == Raffle.RaffleState.OPEN);
        // After fulfill, players array is cleared - getPlayers(0) will return address(0)
        assertGt(raffle.getLastTimeStamp(), block.timestamp - interval - 1);
        assertEq(player1.balance, winnerStartBalance + entranceFee);
        assertEq(address(raffle).balance, 0);
    }
    
    function testFulfillRandomWords_MultiplePlayers_RandomWinnerSelected() public {
        // Arrange: 4 players, indices 0,1,2,3
        enterRaffleAs(player1, entranceFee);  // index 0
        enterRaffleAs(player2, entranceFee);  // index 1
        enterRaffleAs(player3, entranceFee);  // index 2
        address player4 = makeAddr("player4");
        vm.deal(player4, PLAYER_BALANCE);
        enterRaffleAs(player4, entranceFee);  // index 3
        
        fastForwardInterval();
        uint256 requestId = performUpkeepAndGetRequestId();
        
        // Act: randomWord = 5, 5 % 4 = 1 → player2 wins (index 1)
        fulfillWithRandomWord(requestId, 5);
        
        // Assert
        assertEq(raffle.getRecentWinner(), player2);
        // player2 paid one entrance fee before receiving the full prize.
        assertEq(player2.balance, PLAYER_BALANCE - entranceFee + entranceFee * 4);
    }
}
