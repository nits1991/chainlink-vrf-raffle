// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {RaffleTestBase} from "./RaffleTestBase.sol";
import {Raffle} from "../../src/Raffle.sol";
import {VRFCoordinatorV2_5Mock} from "@chainlink/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2_5Mock.sol";
import {RejectEthContract} from "../mocks/RejectEthContract.sol";

contract RaffleFulfillEdgeCases is RaffleTestBase {
    
    function testFulfillRandomWords_InvalidRequestId_Reverts() public {
        vm.expectRevert(VRFCoordinatorV2_5Mock.InvalidRequest.selector);
        vrfCoordinatorMock.fulfillRandomWords(9999, address(raffle));
    }
    
    function testFulfillRandomWords_EmptyRandomWordsArray_Reverts() public {
        // Arrange: Valid request
        enterRaffleAs(player1, entranceFee);
        fastForwardInterval();
        uint256 requestId = performUpkeepAndGetRequestId();
        
        // The mock requires exactly the number of words requested (one).
        uint256[] memory wrongLengthWords = new uint256[](2);
        vm.expectRevert(VRFCoordinatorV2_5Mock.InvalidRandomWords.selector);
        vrfCoordinatorMock.fulfillRandomWordsWithOverride(requestId, address(raffle), wrongLengthWords);
    }
    
    function testFulfillRandomWords_WinnerRejectsEth_Reverts() public {
        // Arrange: Deploy contract that rejects ETH
        RejectEthContract rejector = new RejectEthContract();
        vm.deal(address(rejector), 1 ether); // For gas
        
        // Enter with rejector as player
        vm.prank(address(rejector));
        raffle.enterRaffle{value: entranceFee}();
        
        fastForwardInterval();
        uint256 requestId = performUpkeepAndGetRequestId();
        
        // Act & Assert: Transfer to rejector fails
        uint256[] memory randomWords = new uint256[](1);
        randomWords[0] = 0; // index 0 = rejector
        vm.prank(address(vrfCoordinatorMock));
        vm.expectRevert(Raffle.Raffle__FailedToSendWinnerFunds.selector);
        raffle.rawFulfillRandomWords(requestId, randomWords);
    }
    
    function testFulfillRandomWords_DoubleFulfillSameRequestId_Reverts() public {
        // Arrange
        enterRaffleAs(player1, entranceFee);
        fastForwardInterval();
        uint256 requestId = performUpkeepAndGetRequestId();
        
        // First fulfill succeeds
        fulfillWithRandomWord(requestId, 0);
        
        // Second fulfill reverts (requestId already consumed)
        vm.expectRevert(VRFCoordinatorV2_5Mock.InvalidRequest.selector);
        fulfillWithRandomWord(requestId, 0);
    }
}
