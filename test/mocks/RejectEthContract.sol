// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

/**
 * @title RejectEthContract
 * @dev Contract with no receive() or fallback() - rejects all ETH transfers
 * Used to test Raffle__FailedToSendWinnerFunds error
 */
contract RejectEthContract {
    function getBalance() external view returns (uint256) {
        return address(this).balance;
    }
    
    // No receive() or fallback() = reverts on .call{value: ...}("")
}