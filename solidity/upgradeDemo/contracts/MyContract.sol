// SPDX-License-Identifier: MIT 
pragma solidity ^0.8;

import "./BaseContract.sol";

contract MyContract is BaseContract {

    function get() public view returns(uint256) {
        return counter;
    }
}