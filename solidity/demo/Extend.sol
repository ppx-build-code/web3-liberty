// SPDX-License-Identifier: MIT
pragma solidity ^0.8;

contract OnlyOwn {

    address public ownner;

    constructor() {
        ownner = msg.sender;
    }

    modifier onlyOwner (){
        require(msg.sender == ownner, "only own call this func");
        _;
    }
    function play() public pure virtual returns (string memory) {
        return "onlyown";
    }

// 0xB098aE7ddc405A6a6F891693e00c8B9895e1a93f
// 0xB098aE7ddc405A6a6F891693e00c8B9895e1a93f
    function getCurrentAddr() public view returns(address) {
        return address(this);
    }

}

contract EveryOne is OnlyOwn {

    function play() public pure override returns(string memory) {
        return "everyone";
    }

    function changeOwner(address newOwner) public onlyOwner {
        ownner = newOwner;
    }
}