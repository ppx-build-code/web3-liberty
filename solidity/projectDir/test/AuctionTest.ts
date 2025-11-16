
import { network, artifacts } from "hardhat"
import { parseEther } from 'viem'
import { beforeEach, describe,it } from "node:test"
import { assert } from "console";
// import { abi } from "../../../artifacts/contracts/Auction.sol/NFTAuction.json"

const zeroAddress = '0x0000000000000000000000000000000000000000';

describe("Auction test", async() => {
    const { viem } = await network.connect();
    // const publicClient = await viem.getPublicClient();

    it("all step", async()=> {
        const AuctionConstract = await viem.deployContract("NFTAuction");
        const contractAbi = await artifacts.readArtifact("NFTAuction")

        const [deployer] = await viem.getWalletClients();
        const publicClient = await viem.getPublicClient();


        // const res = await deployer.writeContract([100n,1n,deployer.account.address,1n])
        const res = await deployer.writeContract({
            address: AuctionConstract.address,
            abi: contractAbi.abi,
            functionName: 'createAuction',
            // value: parseEther('1'), // 支付 0.1 ETH
            args: [11n,1n,deployer.account.address,1n]
        })

        const receipt = await publicClient.waitForTransactionReceipt({ hash: res });
        console.log('Receipt:', receipt);

        console.log(res, "create auction result...")
        const hash = await deployer.writeContract({
            address: AuctionConstract.address,
            abi: contractAbi.abi,
            functionName: 'placeBid',
            value: parseEther('1'), // 支付 0.1 ETH
            args: [1n,1n,zeroAddress]
        })

        const id = await AuctionConstract.read.getNextId();
        let a = await AuctionConstract.read.getLatestAuctionResult([id]);
        console.log("----------------------",a)
        assert(!a.ended, "auction not end")
        await AuctionConstract.write.endAuction([id])
        a = await AuctionConstract.read.getLatestAuctionResult([id]);
        assert(a.ended, "auction has ended")
    })

    
})

