// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {RaffleTestBase} from "../unit/RaffleTestBase.sol";

contract RaffleEnterRaffleFuzz is RaffleTestBase {
    
    function testFuzz_EnterRaffle_RandomFeeAndPlayers(uint8 numPlayers) public {
        vm.assume(numPlayers >= 1);
        vm.assume(numPlayers <= 20);
        
        // Note: HelperConfig uses fixed entranceFee, so we test with the configured fee
        // This fuzz test verifies the property with the configured fee
        
        uint256 totalExpected = entranceFee * numPlayers;
        
        // Enter random number of players
        for (uint8 i = 0; i < numPlayers; i++) {
            address player = makeAddr(string(abi.encodePacked("fuzzPlayer", i)));
            vm.deal(player, PLAYER_BALANCE);
            vm.prank(player);
            raffle.enterRaffle{value: entranceFee}();
        }
        
        // Property: Contract balance == entranceFee * numPlayers
        assertEq(address(raffle).balance, totalExpected);
    }
}