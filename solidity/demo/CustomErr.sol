// SPDX-License-Identifier: MIT
pragma solidity ^0.8;

contract CustomErr {

    error Unauthorized();

    error InsufficientBalance(uint256 available, uint256 required);

    error TransferFailed(address from, address to, uint256 amount, string reason);

    function checkNoParameter() public pure returns (string memory) {
        revert Unauthorized();
    }

    function buy(address payable to,uint256 amount) public payable  returns (bool, uint256) {
         
        if(address(this).balance < amount) {
            revert InsufficientBalance(address(this).balance, msg.value);
        }
        to.transfer(amount);
        return (true, to.balance);
    }

    function pay() public payable returns(bool) {
        return true;
    }

    function checkAsset(address user, uint256 amount) public view {
        require(user.balance > amount, "balance insufficient");
    }

    mapping(string => uint256) asserttable;
    mapping(string => address) assertbelong;
    constructor() {
        asserttable["abc"] = 10000;
    }
    function buyAsset(string memory assertcode) public payable returns (bool, string memory) {
        assert(asserttable[assertcode] != 0);
        if (msg.value < asserttable[assertcode]) {
            revert InsufficientBalance(msg.value,  asserttable[assertcode]);
        }
        assertbelong[assertcode] =  msg.sender;
        return (true, string(msg.sender.code));
    }
}