import { network, artifacts } from "hardhat"
import { parseEther, zeroAddress } from 'viem'
import { beforeEach, describe,it } from "node:test"
import { setupFixtures } from "./utils/index.js";
import { assert } from "console";
import { expect } from "earl";




describe("MyAuctionTest", async () => {
const { provider, networkHelpers, viem } = await network.connect();
const { deployAll } = setupFixtures(provider);
    const USDC = '0x10279e6333f9d0ee103f4715b8aaea75be61464c';
    const { env, NFTAuction,MyToken,DyuNft,MyMockV3Aggregator, unnamedAccounts } = await networkHelpers.loadFixture(
      deployAll
    );
    it("first", async () => {
        const { deployer, admin, treasury } = env.namedAccounts;
        console.table([{"deployer": deployer, "admin": admin, "treasury": treasury}])
        console.table([{"NFTAuction": NFTAuction.address, "MyToken": MyToken.address}])

        unnamedAccounts.forEach(item => {console.log(item)})

        const deployerClient = await viem.getWalletClient(deployer);
        const adminClient = await viem.getWalletClient(admin);
        const treasuryClient = await viem.getWalletClient(treasury);
        
        // 合约 ownner 授权 1000 代币的额度给管理员
        const MTK = await viem.getContractAt("MyToken", MyToken.address, { client: { wallet: deployerClient} })
        await MTK.write.approve([admin, 1000n])
        let allowanceCount = await MTK.read.allowance([deployer, admin])
        console.log("allowanceCount", allowanceCount)

        // 合约 ownner 转账代币给 treasury
        const deployMTK = await viem.getContractAt("MyToken", MyToken.address, { client: { wallet: deployerClient} })
        const treasuryMTK = await viem.getContractAt("MyToken", MyToken.address, { client: { wallet: treasuryClient} })
        await deployMTK.write.transfer([treasury, 500n]);

        let ownerbalance = await MTK.read.balanceOf([deployer]);
        console.log("ownerbalance", ownerbalance)
        expect(ownerbalance).toEqual(99500n)



        // 授权 tokenId 给管理员
        const DYMTK = await viem.getContractAt("DyuNft", DyuNft.address, { client: { wallet: deployerClient }})
        const adminDYMTK = await viem.getContractAt("DyuNft", DyuNft.address, { client: { wallet: adminClient }})

        // 创建一个收藏品
        await DYMTK.write.mintDY(["sadfjaskfjsafjas"])
        // 将该收藏品授权给管理员
        // await DYMTK.write.approve([admin, 2n])
        // 转移 nft 给管理员
        await DYMTK.write.transferFrom([deployer, admin, 2n])
        // 将该收藏品授权给合约
        await adminDYMTK.write.approve([NFTAuction.address, 2n])
        // 管理员创建拍卖
        const auction = await viem.getContractAt("NFTAuction", NFTAuction.address, { client: { wallet: adminClient }})

        const priceData = await viem.getContractAt("MyMockV3Aggregator", MyMockV3Aggregator.address, { client: { wallet: adminClient }})
        await priceData.write.genFeedAddress2([zeroAddress]);
        await priceData.write.genFeedAddress2([MyToken.address]);
        const priceDataAddr1 = await priceData.read.getFeedAddress2([zeroAddress]);
        const priceDataAddr2 = await priceData.read.getFeedAddress2([MyToken.address])

        console.log("price addrs: ", priceDataAddr1, priceDataAddr2)

        await auction.write.setPriceFeed([zeroAddress, priceDataAddr1])
        await auction.write.setPriceFeed([MyToken.address, priceDataAddr2])
        const treasuryAuction = await viem.getContractAt("NFTAuction", NFTAuction.address, { client: { wallet: treasuryClient }})
        const dAuction = await viem.getContractAt("NFTAuction", NFTAuction.address, { client: { wallet: deployerClient }})
        // 参数拍卖 价格 10token
        const approvedAddr = await DYMTK.read.getApproved([2n])
        console.log("token approved: ", approvedAddr)

        await auction.write.createAuction([11n, 10n, DyuNft.address, 2n])
        // 授权 token 给合约
        await treasuryMTK.write.approve([NFTAuction.address, 400n])
        await treasuryAuction.write.placeBid([1n, 400n, MyToken.address])
        

        // 参数拍卖 价格 1eth
        await deployerClient.writeContract({
          address: NFTAuction.address,
          abi: NFTAuction.abi,
          functionName: "placeBid",
          value: parseEther('1'),
          args: [1n, 0n, zeroAddress]
        })
        const beforeEthBal = await (await viem.getPublicClient()).getBalance({address: NFTAuction.address})
        console.log("auction constract eth balance before end: ",)
        // 结束拍卖
        await auction.write.endAuction([1n])
        const treasuryTokenBalance = await treasuryMTK.read.balanceOf([treasury])

        // 检查目标账户是否有对应收藏品
        const ownerAddr = await DYMTK.read.ownerOf([2n])
        expect(ownerAddr.toLowerCase()).toEqual(deployer.toLowerCase());
        expect(treasuryTokenBalance).toEqual(500n);
        
        const afterEthBal = await (await viem.getPublicClient()).getBalance({address: NFTAuction.address})
        console.log("auction constract balance: ",await adminDYMTK.read.balanceOf([NFTAuction.address]))
        console.log("auction constract eth balance: ",beforeEthBal, afterEthBal, beforeEthBal - afterEthBal)

    })
})