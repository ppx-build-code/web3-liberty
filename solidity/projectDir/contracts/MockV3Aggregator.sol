
// SPDX-License-Identifier: MIT
pragma solidity ^0.8;

import "@chainlink/local/src/data-feeds/MockV3Aggregator.sol";

contract MyMockV3Aggregator {

    MockV3Aggregator public mockFeed;
    mapping(address => address) priceFeedMappings;

    constructor() {
        // decimals, initialAnswer
        mockFeed = new MockV3Aggregator(8, 2000 * 10 ** 8);
    }

    function getFeedAddress() external view returns (address) {
        return address(mockFeed);
    }

    function genFeedAddress2(address tokenAddr) external {
        if(priceFeedMappings[tokenAddr] == address(0)) {
            MockV3Aggregator tmpMockFeed = new MockV3Aggregator(8, 2000 * 10 ** 8);
            priceFeedMappings[tokenAddr] = address(tmpMockFeed);
        }
    }

    function getFeedAddress2(address tokenAddr) external view returns (address) {
        return priceFeedMappings[tokenAddr];
    }

}