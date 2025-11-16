// SPDX-License-Identifier: MIT
pragma solidity ^0.8;

import { ERC20 } from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import { ERC20Permit } from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Permit.sol";

contract DyuToken {

    string private _name;
    string private _symbol;
    uint256 private _totalSupply;

    mapping(address => uint256) balances;
    mapping(address => mapping(address => uint256)) allowbalances;

    error InvalidAddress();
    // 余额不足异常
    error InsufficientBalance(address user, uint256 excepted, uint256 actual);

    error AuthInsufficientBalance(address user, uint256 excepted, uint256 actual);
    error Unauthorized(address own, address spender);

    event Transfer(address from, address to, uint256 amount);

    event Approval(address own, address spender);

    constructor() {
        _name = "DYUUUUUUU";
        _symbol = "DYU";
        _totalSupply = 0;
        if (msg.sender == address(0)) {
            revert InvalidAddress();
        }
        balances[msg.sender] += 1000000;
        _totalSupply += 1000000;
    }

    function name() public view returns (string memory) {
        return _name;
    }

    function symbol() public view returns (string memory) {
        return _symbol;
    }

    function totalSupply() public view returns (uint256) {
        return _totalSupply;
    }

    function transfer(address to, uint256 amount) public payable returns(bool) {
        if (balances[msg.sender] < amount) {
            revert InsufficientBalance(to, amount, balances[msg.sender]);
        }
        balances[msg.sender] -= amount;
        balances[to] += amount;
        emit Transfer(msg.sender, to, amount);
        return true;
    }

    function balanceOf(address account) public view returns(uint256) {
        return balances[account];
    }
    
    function approve(address spender, uint256 amount) public  returns (bool) {
        uint256 bala = balances[msg.sender];
        if (bala < amount) {
            revert InsufficientBalance(msg.sender, amount, balances[msg.sender]);
        }
        allowbalances[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender);
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) public payable returns (bool){
        if (allowbalances[from][msg.sender] == 0) {
            revert Unauthorized(msg.sender, from);
        }
        if(allowbalances[from][msg.sender] < amount) {
            revert AuthInsufficientBalance(to, amount, allowbalances[msg.sender][from]);
        }
        if(balances[from] < amount) {
            revert InsufficientBalance(to, amount, balances[from]);
        }
        balances[from] -= amount;
        allowbalances[from][msg.sender] -= amount;
        balances[to] = amount;
        return true;
    }

}