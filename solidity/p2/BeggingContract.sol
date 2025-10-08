// SPDX-License-Identifier: MIT
pragma solidity ^0.8;

contract BeggingContract {


    modifier onlyOwnner() {
        require(msg.sender == owner, "unauth");
        _;
    }

    event Donation(address indexed donatePerson, uint256 amount);

    mapping(address => uint256) donationAmounts;
    address[] donationPersons;

    address owner;

    constructor() {
        owner = msg.sender;
    }

    function donate() public payable returns (bool) {
        donationAmounts[msg.sender] = msg.value;
        donationPersons.push(msg.sender);
        emit Donation(msg.sender, msg.value);
        return true;
    }

    function withdraw() public onlyOwnner returns(bool) {
        uint256 amount = 0;

        for(uint i = 0; i < donationPersons.length; i ++) {
            amount += donationAmounts[donationPersons[i]];
            donationAmounts[donationPersons[i]] = 0;
        }
        (bool succ, ) = payable(msg.sender).call{value: amount}("");
        require(succ, "withdraw failed");
        return succ;
    }
    function getDonation(address addr) public view returns(uint256) {
        require(msg.sender == owner, "unauth");
        return donationAmounts[addr];
    }


}