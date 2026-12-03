// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {RaffleTestBase} from "./RaffleTestBase.sol";
import {Raffle} from "../../src/Raffle.sol";

contract RaffleEnterRaffleEdgeCases is RaffleTestBase {
    
    function testEnterRaffle_BelowEntranceFee_Reverts() public {
        vm.expectRevert(
            abi.encodeWithSelector(Raffle.Raffle__NotEnoughETHSentToEnterRaffle.selector, entranceFee - 1 wei)
        );
        enterRaffleAs(player1, entranceFee - 1 wei);
    }
    
    function testEnterRaffle_ZeroValue_Reverts() public {
        vm.expectRevert(
            abi.encodeWithSelector(Raffle.Raffle__NotEnoughETHSentToEnterRaffle.selector, 0)
        );
        enterRaffleAs(player1, 0);
    }
    
    function testEnterRaffle_WhenCalculating_Reverts() public {
        // Arrange: Move to CALCULATING state
        enterRaffleAs(player1, entranceFee);
        fastForwardInterval();
        raffle.performUpkeep("");
        
        // Act & Assert
        vm.expectRevert(Raffle.Raffle__RaffleNotOpen.selector);
        enterRaffleAs(player2, entranceFee);
    }
    
    function testGetPlayers_InvalidIndex_Reverts() public {
        enterRaffleAs(player1, entranceFee); // length = 1
        
        // Index 1 is out of bounds (valid: 0 only)
        vm.expectRevert(); // Panic: index out of bounds
        raffle.getPlayers(1);
    }
}
