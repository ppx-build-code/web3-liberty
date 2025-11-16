// SPDX-License-Identifier: MIT 
pragma solidity ^0.8;

import "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import { AggregatorV3Interface } from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";



import "hardhat/console.sol";

contract NFTAuction is Initializable {

    struct Auction {
        // 卖家
        address seller;
        // 拍卖持续时间
        uint256 duration;
        // 起始价格
        uint256 startPrice;
        // 开始时间
        uint256 startTime;
        // 是否结束
        bool ended;
        // 最高出价者
        address highestBidder;
        // 最高价格
        uint256 highestPrice;
        // NFT合约地址
        address nftAddress;
        // NFT ID
        uint256 tokenId;
        // 价格地址
        address tokenAddress;
    }

    struct FeeTier {
        uint256 threshold; //金额阈值
        uint256 feeRate; //手续费率
    }



    mapping(uint256 => Auction) auctions;
    uint256 public nextAuctionId;
    address owner;
    uint256 _tokenId;
    mapping(uint256 => string) nftmaps;
    mapping(uint256 => address) nftBelongs;
    FeeTier [] feeTireList;

    // 授权的 nft 
    mapping(uint256 => address) approvalNftToken;

    mapping(address => AggregatorV3Interface) priceFeeds;

    AggregatorV3Interface internal dataFeed;

    constructor() {
        owner = msg.sender;
        // _mint(msg.sender, _tokenId);
        dataFeed = AggregatorV3Interface(
            0x1b44F3514812d835EB1BDB0acB33d3fA3351Ee43
        );
        feeTireList.push(FeeTier(1000, 100));
        feeTireList.push(FeeTier(5000, 80));
        feeTireList.push(FeeTier(type(uint256).max, 50));
    }

    function _init() public onlyInitializing {
        owner = msg.sender;
        dataFeed = AggregatorV3Interface(
            0x1b44F3514812d835EB1BDB0acB33d3fA3351Ee43
        );
        feeTireList.push(FeeTier(1000, 100));
        feeTireList.push(FeeTier(5000, 80));
        feeTireList.push(FeeTier(type(uint256).max, 50));
    }

    function getFeeRate(uint256 amount) public view returns (uint256) {
        for(uint256 i = 0; i < feeTireList.length; i ++) {
            if (amount <= feeTireList[i].threshold) {
                return feeTireList[i].feeRate;
            }
        }
        return feeTireList[0].feeRate;
    }

    function calcFeeRate(uint256 amount) internal view returns (uint256) {
        uint256 feeRate = getFeeRate(amount);
        return amount * feeRate / 10000;
    }

    function initialize() public initializer() {
        _init();
    }

    function getOwner() public view returns(address) {
        return owner;
    }

    function setPriceFeed(address tokenAddress, address _priceFeed) public {
        priceFeeds[tokenAddress] = AggregatorV3Interface(_priceFeed);
    }

    function getChainlinkDataFeedLatestAnswer(address tokenAddress) public view returns(int){
        (
            /* uint80 roundId */,
            int256 answer,
            /*uint256 startedAt*/,
            /*uint256 updatedAt*/,
            /*uint80 answeredInRound*/
        ) = priceFeeds[tokenAddress].latestRoundData();
        return answer;
    }

    // function approval(address _tokenAddress, uint256 amount) public returns (bool) {
    //     IERC20(_tokenAddress).approve(address(this), amount);
    //     return true;
    // }

    // function approve(address _tokenAddress, uint256 tokenId) public {
    //     // _transfer(from, to, tokenId);
    //     IERC721(_tokenAddress).approve(address(this), tokenId);
    //     approvalNftToken[tokenId] = msg.sender;
    // }


    function createAuction(uint256 _duration, uint256 _startPrice, address _nftAddress, uint256 tokenId) public returns (uint256) {
        require(msg.sender == owner, " only ownner can create auctions");
        require(_duration > 10, "the duration must be more than ten seconds");
        require(_startPrice > 0, "thie start price must be more than 0");
        nextAuctionId++;
        IERC721(_nftAddress).transferFrom(msg.sender, address(this), tokenId);
        auctions[nextAuctionId] = Auction({
            seller: msg.sender,
            duration: _duration,
            startPrice: _startPrice,
            startTime: block.timestamp,
            ended: false,
            nftAddress: _nftAddress,
            tokenId: tokenId,
            highestBidder: address(0),
            highestPrice: 0,
            tokenAddress: address(0)
        });
        return nextAuctionId;
    }

    // 获取拍卖的
    

    // 0x694AA1769357215DE4FAC081bf1f309aDC325306 ETH/USD
    function placeBid(uint256 auctionId, uint amount, address tokenAddress) public payable returns (bool) {
        Auction storage auction = auctions[auctionId];
        require(auction.nftAddress != address(0), "auction not found");
        require(!auction.ended, "the auction has ended.");
        require(block.timestamp - auction.startTime < auction.duration, "the auction have over.");

        uint payAmount;
        if(tokenAddress != address(0)) {
            payAmount = amount * uint(getChainlinkDataFeedLatestAnswer(tokenAddress));
        } else {
            amount = msg.value;
            payAmount = amount * uint(getChainlinkDataFeedLatestAnswer(address(0)));
        }

        uint startAmount = auction.startPrice * uint(getChainlinkDataFeedLatestAnswer(auction.tokenAddress));
        uint higestAmount = auction.highestPrice * uint(getChainlinkDataFeedLatestAnswer(auction.tokenAddress));

        require(payAmount >= startAmount && payAmount > higestAmount, "the price must be more than start price or highest price");
        address oldBidderAddr = auction.highestBidder;

        // 转移代币到合约
        if(tokenAddress != address(0)) {
            IERC20(tokenAddress).transferFrom(msg.sender, address(this), amount);
        }

        console.logString("----------------------return token");
        console.logInt(int(auction.highestPrice));
        if(auction.highestPrice > 0) {
            
            if(auction.tokenAddress == address(0)){
                payable(oldBidderAddr).transfer(auction.highestPrice);
            }else{
                console.logString("return token start");
                console.logAddress(auction.highestBidder);
                console.logInt(int(IERC20(auction.tokenAddress).balanceOf(address(this))));
                IERC20(auction.tokenAddress).transfer(auction.highestBidder, auction.highestPrice);
                
            }
        }
        auction.highestBidder = msg.sender;
        auction.highestPrice = amount;
        auction.tokenAddress = tokenAddress;
        console.logInt(int(auction.highestPrice));
        return true;
    }

    // 结束拍卖，并根据拍卖金额动态决定平台手续费，扣除手续费后将剩余金额转给售卖者
    function endAuction(uint256 auctionId) public {
        require(auctions[auctionId].nftAddress != address(0), "auction not found");
        require(msg.sender == owner, " only administater can end auctions");
        Auction memory auction = auctions[auctionId];
        auction.ended = true;
        address highestBidder = auction.highestBidder;
        if(highestBidder != address(0)) {

            // 获取拍卖品的USD价值
            uint256 uAmount = 0;
            if(auction.tokenAddress == address(0)) {
                console.log("compute price", auction.highestPrice, uint256(getChainlinkDataFeedLatestAnswer(auction.tokenAddress)));
                uAmount = auction.highestPrice / 1 ether * uint256(getChainlinkDataFeedLatestAnswer(auction.tokenAddress));
            }else {
                uAmount = auction.highestPrice * uint256(getChainlinkDataFeedLatestAnswer(auction.tokenAddress));
            }

            // 计算费率
            uint256 feeRate = getFeeRate(uAmount);
            // 获取平台手续费
            // 剩余费用转移给售卖者
            uint256 platformFee = auction.highestPrice * feeRate / 10000;
            console.log("platformFee>>>>>>>>>>", platformFee,uAmount);
            if (auction.tokenAddress == address(0)) {
                payable(auction.seller).transfer(auction.highestPrice - platformFee);
            }else {
                IERC20(auction.tokenAddress).transfer(auction.seller, auction.highestPrice - platformFee);
            }
            // payable(auction.seller).transfer();
            IERC721(auction.nftAddress).safeTransferFrom(address(this), auction.highestBidder, auction.tokenId);
        } else {
            // 拍卖不成功，拍卖品返还给拍卖者
            IERC721(auction.nftAddress).safeTransferFrom(address(this), auction.seller, auction.tokenId);
        }

    }

    function getNextId() public view returns(uint256) {
        return nextAuctionId;
    }

    function getLatestAuctionResult(uint256 auctionId) public view returns (Auction memory) {
        return auctions[auctionId];
    }


    function onERC721Received(
        address operator,
        address from,
        uint256 tokenId,
        bytes calldata data
    ) external pure returns (bytes4) {
        return this.onERC721Received.selector;
    }
}

