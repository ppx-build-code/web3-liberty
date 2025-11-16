// SPDX-License-Identifier: MIT 
pragma solidity ^0.8;
import "./Auction.sol";

contract AuctionFactory {

    address [] acutions;
    mapping(uint256 => address) auctionMaps;

    event AuctionCreated(address indexed auctionAddr, uint256 tokenId);

    function createAuction(uint256 duration, uint256 startPrice, address nftAddress, uint256 tokenId) external returns(address) {
        
        NFTAuction nftAuction = new NFTAuction();
        nftAuction.initialize();
        nftAuction.createAuction(
            duration,
            startPrice,
            nftAddress,
            tokenId
        );
        acutions.push(address(nftAuction));
        auctionMaps[tokenId] = address(nftAddress);

        emit AuctionCreated(address(nftAddress), tokenId);
        return address(nftAuction);
    }

    function getAuction(uint256 tokenId) public view returns(address) {
        return auctionMaps[tokenId];
    }
}