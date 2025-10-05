// SPDX-License-Identifier: MIT
pragma solidity ^0.8;

interface IBANK {

    function deposit() external payable returns (bool);

    function withdraw(uint256 amount) external payable returns (bool);

    function getBalance() external  returns (uint256);

}