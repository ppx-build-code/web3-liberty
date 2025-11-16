/// we import what we need from the #rocketh alias, see ../rocketh.ts
import { deployScript, artifacts } from "#rocketh";

export default deployScript(
  async ({ deploy, namedAccounts }) => {
    const { admin } = namedAccounts;

    await deploy("NFTAuction", {
      account: admin,
      artifact: artifacts.NFTAuction,
      args: [],
    });
  },
  // finally you can pass tags and dependencies
  { 
    tags: ["NFTAuction"],
    dependencies: ["MyToken"]
  },

);