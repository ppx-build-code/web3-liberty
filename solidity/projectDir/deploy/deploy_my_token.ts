
import { deployScript, artifacts } from "#rocketh";


export default deployScript(
  async ({ deploy, namedAccounts }) => {
    const { deployer } = namedAccounts;
    // Deploy token first
    await deploy("MyToken", {
      account: deployer,
      artifact: artifacts.MyToken,
      args: [100000n],
    });
  },
  { tags: ["MyToken", "tokens"] }
);