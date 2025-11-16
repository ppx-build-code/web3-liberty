import { artifacts, loadAndExecuteDeployments } from "#rocketh";
import { EthereumProvider } from "hardhat/types/providers";

export function setupFixtures(provider: EthereumProvider) {
    return {
        async deployAll() {
            const env = await loadAndExecuteDeployments({
                provider: provider
            });

            const NFTAuction = env.get<typeof artifacts.NFTAuction.abi>("NFTAuction");
            const MyToken = env.get<typeof artifacts.MyToken.abi>("MyToken");
            const DyuNft = env.get<typeof artifacts.DyuNft.abi>("DyuNft");
            const MyMockV3Aggregator = env.get<typeof artifacts.MyMockV3Aggregator.abi>("MyMockV3Aggregator");
            return {
                env,
                NFTAuction,
                MyToken,
                DyuNft,
                MyMockV3Aggregator,
                namedAccounts: env.namedAccounts,
                unnamedAccounts: env.unnamedAccounts,
            }
        }
    };
}