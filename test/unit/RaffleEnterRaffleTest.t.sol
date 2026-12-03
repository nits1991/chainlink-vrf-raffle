// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {RaffleTestBase} from "./RaffleTestBase.sol";

contract RaffleEnterRaffleTest is RaffleTestBase {
    
    function testEnterRaffle_SinglePlayer_Success() public {
        // Act
        enterRaffleAs(player1, entranceFee);
        
        // Assert
        assertEq(raffle.getPlayers(0), player1);
        assertEq(address(raffle).balance, entranceFee);
    }
    
    function testEnterRaffle_MultiplePlayers_Success() public {
        // Act
        enterRaffleAs(player1, entranceFee);
        enterRaffleAs(player2, entranceFee);
        enterRaffleAs(player3, entranceFee);
        
        // Assert
        assertEq(raffle.getPlayers(0), player1);
        assertEq(raffle.getPlayers(1), player2);
        assertEq(raffle.getPlayers(2), player3);
        assertEq(address(raffle).balance, entranceFee * 3);
    }
    
    function testEnterRaffle_ExcessEth_Success() public {
        uint256 excessAmount = entranceFee + 1 ether;
        
        // Act
        vm.prank(player1);
        raffle.enterRaffle{value: excessAmount}();
        
        // Assert - player enters, excess stays in contract
        assertEq(raffle.getPlayers(0), player1);
        assertEq(address(raffle).balance, excessAmount);
    }
}