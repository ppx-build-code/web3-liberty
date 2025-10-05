// SPDX-License-Identifier: MIT
pragma solidity ^0.8;

import "./IERC20.sol";

contract BankUser {

    function deposit(address bankAddress) external payable {
        IBANK bank = IBANK(bankAddress);
        bank.deposit{value: msg.value}();
    }

}