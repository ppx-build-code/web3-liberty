import { deployScript, artifacts } from "#rocketh";

export default deployScript(
    async({deploy, namedAccounts }) => {
        const { deployer } = namedAccounts;

        await deploy("MyMockV3Aggregator", {
            account: deployer,
            artifact: artifacts.MyMockV3Aggregator,
            args: [],
        });
    },
    {
        tags: ["MyMockV3Aggregator"]
    }
)