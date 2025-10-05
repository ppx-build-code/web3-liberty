// SPDX-License-Identifier: MIT
pragma solidity ^0.8;

import { ERC721URIStorage, ERC721 } from "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";

contract MyNFT is ERC721URIStorage {

    uint256 private _tokenId;

    constructor() ERC721("DYUNFT", "DYU")  {
        _tokenId += 1;
        _mint(msg.sender, _tokenId);
    }

    function mintNFT(string memory tokenURI) public returns (uint256) {
        _tokenId += 1;
        _mint(msg.sender, _tokenId);
        _setTokenURI(_tokenId, tokenURI);
        uint256 tokenId = _tokenId;
        return tokenId;
    }



}