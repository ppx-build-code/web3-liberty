import { UserConfig } from "rocketh";

export const config = {
  accounts: {
    deployer: {
      default: 0, // Use first account by default
    },
    admin: {
      default: 1, // Use second account by default
    },
    treasury: {
      default: 2, // Use third account by default
    },
  },
} as const satisfies UserConfig;

// ------------------------------------------------------------------------------------------------
// Imports and Re-exports
// ------------------------------------------------------------------------------------------------
// Import extensions we need for deploy scripts
import * as deployExtensions from '@rocketh/deploy';
import * as readExecuteExtensions from '@rocketh/read-execute';
const extensions = {...deployExtensions, ...readExecuteExtensions};

// Re-export artifacts for easy access
import * as artifacts from './generated/artifacts/index.js';
export {artifacts};

// ------------------------------------------------------------------------------------------------
// Setup rocketh with extensions
// ------------------------------------------------------------------------------------------------
import {setup} from 'rocketh';
const {deployScript, loadAndExecuteDeployments} = setup<typeof extensions, typeof config.accounts, typeof config.data>(
    extensions,
);

// Setup hardhat-deploy integration
import {setupHardhatDeploy} from 'hardhat-deploy/helpers';
const {loadEnvironmentFromHardhat} = setupHardhatDeploy(extensions);

// Export everything needed for deploy scripts and tests
export {loadAndExecuteDeployments, deployScript, loadEnvironmentFromHardhat};