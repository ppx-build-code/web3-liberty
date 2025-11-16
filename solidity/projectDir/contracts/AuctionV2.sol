// SPDX-License-Identifier: MIT 
pragma solidity ^0.8;

import "./Auction.sol";

contract AuctionV2 is NFTAuction {

    function createAuctionV2(uint256 _duration, uint256 _startPrice, address _nftAddress, uint256 _tokenId) public returns(uint256) {
        uint256 id = createAuction(_duration, _startPrice, _nftAddress, _tokenId);
        // TODO
        return id;
    }

    function testUpgrade() public pure returns(string memory) {
        return "this is AuctionV2";
    }
}