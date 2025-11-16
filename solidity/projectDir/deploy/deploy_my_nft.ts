import { deployScript, artifacts } from "#rocketh";

export default deployScript(
    async({deploy, namedAccounts }) => {
        const { deployer } = namedAccounts;

        await deploy("DyuNft", {
            account: deployer,
            artifact: artifacts.DyuNft,
            args: [],
        });
    },
    {
        tags: ["DyuNft"]
    }
)