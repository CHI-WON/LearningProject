/**
 * @fileoverview Hardhat 配置文件
 * @description 配置 Hardhat 开发环境，包括 Solidity 编译器设置、网络配置和插件
 * @author Web3 Tutorial
 */

import hardhatToolboxMochaEthersPlugin from "@nomicfoundation/hardhat-toolbox-mocha-ethers";
import { defineConfig } from "hardhat/config";
import hardhatVerify from "@nomicfoundation/hardhat-verify";
import * as envEnc from "@chainlink/env-enc";

/**
 * @description 加载加密的环境变量（从 .env.enc 文件）
 */
envEnc.config();

/**
 * @description 从环境变量中获取配置，如果不存在则抛出错误
 * @constant {string} SEPOLIA_RPC_URL - Sepolia 测试网 RPC 端点 URL
 * @constant {string} SEPOLIA_PRIVATE_KEY - 用于部署合约的私钥
 * @constant {string} ETHERSCAN_API_KEY - Etherscan API 密钥，用于合约验证
 */
const SEPOLIA_RPC_URL = process.env.SEPOLIA_URL;
const SEPOLIA_PRIVATE_KEY = process.env.PRIVATE_KEY;
const ETHERSCAN_API_KEY = process.env.ETHERSCAN_API_KEY;

/**
 * @description 验证必需的环境变量是否存在
 * @throws {Error} 如果 SEPOLIA_URL 未设置
 */
if (!SEPOLIA_RPC_URL) {
  throw new Error("请在加密的环境变量文件中设置 SEPOLIA_URL。使用 'npx env-enc set' 命令设置变量。");
}

/**
 * @description 验证必需的环境变量是否存在
 * @throws {Error} 如果 PRIVATE_KEY 未设置
 */
if (!SEPOLIA_PRIVATE_KEY) {
  throw new Error("请在加密的环境变量文件中设置 PRIVATE_KEY。使用 'npx env-enc set' 命令设置变量。");
}

/**
 * @description Hardhat 主配置对象
 * @returns {import("hardhat/config").HardhatUserConfig} Hardhat 配置对象
 */
export default defineConfig({
  /**
   * @description Hardhat 插件配置
   * @property {Plugin} hardhatToolboxMochaEthersPlugin - Mocha 和 Ethers.js 集成插件
   * @property {Plugin} hardhatVerify - 合约验证插件
   */
  plugins: [hardhatToolboxMochaEthersPlugin, hardhatVerify],
  
  /**
   * @description Solidity 编译器配置
   * @property {Object} profiles - 编译器配置档案
   * @property {Object} profiles.default - 默认编译配置，使用 Solidity 0.8.28
   * @property {Object} profiles.production - 生产环境配置，启用优化器，运行 200 次
   */
  solidity: {
    profiles: {
      default: {
        version: "0.8.28",
      },
      production: {
        version: "0.8.28",
        settings: {
          optimizer: {
            enabled: true,
            runs: 200,
          },
        },
      },
    },
  },

  /**
   * @description 合约验证配置
   * @property {Object} etherscan - Etherscan 验证配置
   * @property {string} etherscan.apiKey - Etherscan API 密钥，用于验证合约源代码
   * @see {@link https://etherscan.io/} 获取 API 密钥
   */
  verify: {
    etherscan: {
      apiKey: ETHERSCAN_API_KEY!,
    },
  },

  /**
   * @description 网络配置
   * @property {Object} hardhatMainnet - Hardhat 模拟主网环境（EDR 模拟）
   * @property {Object} hardhatOp - Hardhat 模拟 Optimism 环境（EDR 模拟）
   * @property {Object} sepolia - Sepolia 测试网配置
   * @property {string} sepolia.url - Sepolia RPC 端点 URL
   * @property {string[]} sepolia.accounts - 用于部署和交互的账户私钥数组
   */
  networks: {
    hardhatMainnet: {
      type: "edr-simulated",
      chainType: "l1",
    },
    hardhatOp: {
      type: "edr-simulated",
      chainType: "op",
    },
    sepolia: {
      type: "http",
      chainType: "l1",
      url: SEPOLIA_RPC_URL!,
      accounts: [SEPOLIA_PRIVATE_KEY!],
    },
  },
});
