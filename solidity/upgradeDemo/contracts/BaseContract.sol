// SPDX-License-Identifier: MIT 
pragma solidity ^0.8;

import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";

contract BaseContract is Initializable, UUPSUpgradeable, OwnableUpgradeable {

    address owner;
    uint256 counter;
    
    function initializable() public initializer {
        __Ownable_init(msg.sender);
        __UUPSUpgradeable_init();
        owner = msg.sender;
    }

    function add() public {
        counter += 1;
    }

    function _authorizeUpgrade(address newImplementation) 
    internal 
    view 
    override  
    onlyOwner 
    {}
}