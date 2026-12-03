// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {RaffleTestBase} from "../unit/RaffleTestBase.sol";

contract RaffleCheckUpKeepFuzz is RaffleTestBase {
    
    function testFuzz_CheckUpKeep_AllCombinations(
        bool timePassed,
        bool hasPlayers
    ) public {
        // Setup conditions based on boolean flags
        if (hasPlayers) {
            enterRaffleAs(player1, entranceFee);
        }
        if (timePassed) {
            fastForwardInterval();
        }
        
        // Note: On local/fork, we always have balance if hasPlayers is true
        // and raffle is OPEN by default unless we call performUpkeep
        // So we test the 4 combinations:
        // 1. timePassed=false, hasPlayers=false → false
        // 2. timePassed=false, hasPlayers=true → false
        // 3. timePassed=true, hasPlayers=false → false
        // 4. timePassed=true, hasPlayers=true → true
        
        // Act
        (bool upKeepNeeded,) = raffle.checkUpKeep("");
        
        // Property: upKeepNeeded == (timePassed && hasPlayers)
        // (balance is implied by hasPlayers, isOpen is true by default)
        bool expected = timePassed && hasPlayers;
        assertEq(upKeepNeeded, expected);
    }
}