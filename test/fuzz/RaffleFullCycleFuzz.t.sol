// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {RaffleTestBase} from "../unit/RaffleTestBase.sol";
import {Raffle} from "../../src/Raffle.sol";

contract RaffleFullCycleFuzz is RaffleTestBase {
    
    function testFuzz_FullCycle_RandomConfig(uint256 randomWord, uint8 numPlayers) public {
        vm.assume(numPlayers >= 1);
        vm.assume(numPlayers <= 10);
        
        // Enter players
        for (uint8 i = 0; i < numPlayers; i++) {
            address player = makeAddr(string(abi.encodePacked("fuzzPlayer", i)));
            vm.deal(player, PLAYER_BALANCE);
            vm.prank(player);
            raffle.enterRaffle{value: entranceFee}();
        }
        
        uint256 totalPrize = entranceFee * numPlayers;
        
        // Complete cycle
        fastForwardInterval();
        uint256 requestId = performUpkeepAndGetRequestId();
        fulfillWithRandomWord(requestId, randomWord);
        
        // Property: Winner receives exactly totalPrize
        address winner = raffle.getRecentWinner();
        
        // Winner's balance increased by totalPrize
        // Find which player won by checking balances
        bool foundWinner = false;
        for (uint8 i = 0; i < numPlayers; i++) {
            address player = makeAddr(string(abi.encodePacked("fuzzPlayer", i)));
            if (player == winner) {
                assertEq(player.balance, PLAYER_BALANCE - entranceFee + totalPrize);
                foundWinner = true;
                break;
            }
        }
        assertTrue(foundWinner);
        
        assertEq(address(raffle).balance, 0);
        assertTrue(raffle.getRaffleState() == Raffle.RaffleState.OPEN);
    }
}
