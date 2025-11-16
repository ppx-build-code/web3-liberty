import { ethers, upgrades} from "hardhat"
import { expect } from "chai";

describe("testMyContract", () => {

    
    // const baseContract = await BaseContract.deploy();
    
    it("transparent constrct upgrades", async ()=> {

        const [owner, otherAccount] = await ethers.getSigners()
        const BaseContract = await ethers.getContractFactory("BaseContract");
        const baseContract = await upgrades.deployProxy(BaseContract, [])
        await baseContract.waitForDeployment();

        await baseContract.add();
        await baseContract.add();
        await baseContract.add();
        await baseContract.add();

        const MyContract = await ethers.getContractFactory("MyContract");
        const myContract = await upgrades.upgradeProxy(await baseContract.getAddress(), MyContract);
        expect(await myContract.get()).equal(4)

    })

    it("uups constrct upgrades", async ()=> {

        const [owner, otherAccount] = await ethers.getSigners()
        const BaseContract = await ethers.getContractFactory("BaseContract");
        const baseContract = await upgrades.deployProxy(BaseContract, [], {
            initializer: "initialize",
            kind: "uups"
        })
        await baseContract.waitForDeployment();

        await baseContract.add();
        await baseContract.add();
        await baseContract.add();
        await baseContract.add();
        await baseContract.add();

        const MyContract = await ethers.getContractFactory("MyContract");
        const myContract = await upgrades.upgradeProxy(await baseContract.getAddress(), MyContract)
        expect(await myContract.get()).equal(4)

    })
})