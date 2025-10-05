// SPDX-License-Identifier: MIT
pragma solidity ^0.8;

import "./IBANK.sol";


contract DYBANK is IBANK {

    mapping(address => uint256) public balances;

    function deposit() external payable override returns (bool)  {
        require(msg.value > 0, "amount > 0");
        balances[msg.sender] += msg.value;
        return true;
    }

    function withdraw(uint256 amount) external payable  override returns (bool) {
        require(balances[msg.sender] > amount, "balance Insufficient");
        balances[msg.sender] -= amount;
        payable(msg.sender).transfer(amount);
        return true;
    }

    function getBalance() external view override returns (uint256) {
        return balances[msg.sender];
    }

}