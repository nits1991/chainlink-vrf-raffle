// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {RaffleTestBase} from "./RaffleTestBase.sol";
import {Raffle} from "../../src/Raffle.sol";

contract RafflePerformUpkeepEdgeCases is RaffleTestBase {
    
    function testPerformUpkeep_WhenCheckUpKeepFalse_Reverts() public {
        // No setup - raffle has no players, no balance, time not passed
        vm.expectRevert(
            abi.encodeWithSelector(
                Raffle.Raffle__UpKeepNotNeeded.selector,
                0, // currentBalance
                0, // numPlayers
                Raffle.RaffleState.OPEN
            )
        );
        raffle.performUpkeep("");
    }
    
    function testPerformUpkeep_DoubleCall_SecondReverts() public {
        // Arrange: Valid first call
        enterRaffleAs(player1, entranceFee);
        fastForwardInterval();
        raffle.performUpkeep(""); // First call succeeds
        
        // Act & Assert: Second call fails (state is now CALCULATING)
        vm.expectRevert(
            abi.encodeWithSelector(
                Raffle.Raffle__UpKeepNotNeeded.selector,
                address(raffle).balance,
                1, // players remain until the VRF callback completes
                Raffle.RaffleState.CALCULATING
            )
        );
        raffle.performUpkeep("");
    }
}
