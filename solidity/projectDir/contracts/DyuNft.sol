// SPDX-License-Identifier: MIT 
pragma solidity ^0.8;
import "@openzeppelin/contracts/token/ERC721/ERC721.sol";

contract DyuNft is ERC721 {

    uint256 private nextId;
    mapping(uint256 => string) private nftmaps;
    mapping(address => uint256) private userNftNoMaps;

    constructor() ERC721("DYU", "DY-MTK") {
        _mint(msg.sender, nextId++);
    }

    function mintDY(string memory tokenUri) public returns (uint256) {
        nextId++;
        uint256 tokenId = nextId;
        nftmaps[tokenId] = tokenUri;
        userNftNoMaps[msg.sender] = tokenId;
        _mint(msg.sender, tokenId);
        return tokenId;
    }
}