
import { network } from "hardhat"

import { beforeEach, describe,it } from "node:test"
import assert from "node:assert/strict"

describe("MyTokenTest", async() => {

    const { viem } = await network.connect();
    const publicClient = await viem.getPublicClient();
    const initialSupply = 10000n;
    let MyTokenContract: any

    beforeEach(async()=> {
        
        MyTokenContract = await viem.deployContract("MyToken", [initialSupply])
        const [deployer] = await viem.getWalletClients()
        const name = await MyTokenContract.read.name()

        console.log(MyTokenContract.address, "---------contract address------------")
        console.log(deployer.account.address, "---------contract owner address------------")
        console.log(name, "-------- contract name --------")
        const balance = await publicClient.getBalance({address: deployer.account.address})
        const tokenCount = await MyTokenContract.read.balanceOf([deployer.account.address])
        console.log("token balance", tokenCount)
        console.log("balance", balance)
    })

    it("Valid Contract", async() => {

        const {address1, address2} = MyTokenContract.read.address;
        console.log("c addr", address1, address2)
        assert.equal(MyTokenContract.read.name, "MyToken", "contract name error")
        assert.equal(MyTokenContract.read.balanceOf([address1]), initialSupply)
    })

    // it("transfer", async() => {
    //     myToken.
    // })

})

