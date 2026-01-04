# Web3 Tutorial Project / Web3 教程项目

This is a Web3 development tutorial project built with Hardhat, featuring multiple smart contracts including a decentralized fundraising platform (FundMe), a Counter contract, and more.

这是一个使用 Hardhat 构建的 Web3 开发教程项目，包含多个智能合约，包括去中心化众筹平台（FundMe）、计数器合约等。

---

## Features / 功能特性

### FundMe Contract / FundMe 合约
- **Decentralized Fundraising / 去中心化众筹**: Create a fundraising campaign with time-locked withdrawals
- **Chainlink Price Oracle / Chainlink 价格预言机**: Real-time ETH/USD price feeds for USD-based fundraising
- **Investor Management / 投资人管理**: Track individual investor contributions
- **Refund Mechanism / 退款机制**: Automatic refunds if funding goal is not reached
- **Withdrawal System / 提款系统**: Secure fund withdrawal after lock period expires
- **创建众筹活动**: 创建带有时间锁定提款功能的众筹活动
- **Chainlink 价格预言机**: 实时 ETH/USD 价格数据，支持基于美元的众筹
- **投资人管理**: 跟踪每个投资人的贡献金额
- **退款机制**: 如果未达到筹款目标，自动退款
- **提款系统**: 锁定期结束后安全的资金提款

### Counter Contract / 计数器合约
- Simple counter with increment functions
- 简单的计数器，带递增功能

---

## Tech Stack / 技术栈

- **Hardhat**: Development environment for Ethereum smart contracts
- **Solidity**: Smart contract programming language (^0.8.20, ^0.8.28)
- **TypeScript/JavaScript**: Scripting and testing
- **Ethers.js**: Ethereum library for interacting with the blockchain
- **Chainlink Contracts**: Price oracle integration
- **Mocha**: Testing framework
- **Sepolia Testnet**: Test network for deployment

- **Hardhat**: 以太坊智能合约开发环境
- **Solidity**: 智能合约编程语言 (^0.8.20, ^0.8.28)
- **TypeScript/JavaScript**: 脚本编写和测试
- **Ethers.js**: 与区块链交互的以太坊库
- **Chainlink 合约**: 价格预言机集成
- **Mocha**: 测试框架
- **Sepolia 测试网**: 用于部署的测试网络

---

## Project Structure / 项目结构

```
Web3_tutorial/
├── contracts/           # Smart contracts / 智能合约
│   ├── FundME.sol      # Fundraising contract / 众筹合约
│   ├── Counter.sol     # Counter contract / 计数器合约
│   ├── Counter.t.sol   # Counter test contract / Counter 测试合约
│   └── Lock.sol        # Lock contract / Lock 合约
├── scripts/             # Deployment scripts / 部署脚本
│   ├── deployFundMe.js # FundMe deployment script / FundMe 部署脚本
│   └── send-op-tx.ts   # Optimism transaction script / Optimism 交易脚本
├── test/                # Test files / 测试文件
│   ├── Counter.ts      # Counter tests / Counter 测试
│   └── Lock.js         # Lock tests / Lock 测试
├── ignition/            # Hardhat Ignition modules / Hardhat Ignition 模块
├── hardhat.config.ts    # Hardhat configuration / Hardhat 配置
└── package.json         # Dependencies / 依赖项
```

---

## Prerequisites / 前置要求

- Node.js (v16+ recommended / 推荐 v16+)
- npm or yarn
- Git

---

## Installation / 安装

1. **Clone the repository / 克隆仓库**
   ```bash
   git clone <repository-url>
   cd Web3_tutorial
   ```

2. **Install dependencies / 安装依赖**
   ```bash
   npm install
   ```

3. **Set up environment variables / 设置环境变量**
   
   This project uses encrypted environment variables with `@chainlink/env-enc`.
   
   本项目使用 `@chainlink/env-enc` 来管理加密的环境变量。
   
   Create encrypted environment variables using:
   
   使用以下命令创建加密的环境变量：
   
   ```bash
   npx env-enc set
   ```
   
   Required variables / 必需的变量：
   - `SEPOLIA_URL`: Sepolia testnet RPC endpoint URL
   - `PRIVATE_KEY`: Private key for deployment (without 0x prefix)
   - `ETHERSCAN_API_KEY`: Etherscan API key for contract verification (optional)
   - `SEPOLIA_URL`: Sepolia 测试网 RPC 端点 URL
   - `PRIVATE_KEY`: 用于部署的私钥（不带 0x 前缀）
   - `ETHERSCAN_API_KEY`: Etherscan API 密钥，用于合约验证（可选）

---

## Usage / 使用方法

### Compile Contracts / 编译合约

```bash
npx hardhat compile
```

### Run Tests / 运行测试

```bash
# Run all tests / 运行所有测试
npx hardhat test

# Run tests with gas reporting / 运行测试并显示 gas 报告
REPORT_GAS=true npx hardhat test
```

### Deploy Contracts / 部署合约

#### Deploy FundMe Contract / 部署 FundMe 合约

```bash
npx hardhat run scripts/deployFundMe.js --network sepolia
```

This will deploy the FundMe contract with a 7-day lock period to Sepolia testnet.

这将把 FundMe 合约（锁定期为 7 天）部署到 Sepolia 测试网。

#### Deploy with Hardhat Ignition / 使用 Hardhat Ignition 部署

```bash
npx hardhat ignition deploy ./ignition/modules/Lock.js
```

### Start Local Node / 启动本地节点

```bash
npx hardhat node
```

This starts a local Hardhat network that you can use for testing.

这将启动一个本地 Hardhat 网络，可用于测试。

### Verify Contracts / 验证合约

Contract verification is automatically handled in the deployment script using Hardhat Verify plugin.

合约验证通过 Hardhat Verify 插件在部署脚本中自动处理。

---

## Contract Details / 合约详情

### FundMe Contract / FundMe 合约

**Key Parameters / 关键参数:**
- `MINIMUM_VALUE`: Minimum investment amount (100 USD) / 最小投资金额（100 美元）
- `TARGET`: Fundraising goal (1000 USD) / 筹款目标（1000 美元）
- `lockTime`: Lock period before withdrawals/refunds are allowed / 允许提款/退款前的锁定期

**Main Functions / 主要功能:**
- `fund()`: Invest ETH into the contract / 向合约投资 ETH
- `getFund()`: Owner can withdraw funds if goal is reached / 达到目标后，所有者可以提取资金
- `refund()`: Investors can get refund if goal is not reached / 如果未达到目标，投资人可以退款
- `getChainlinkDataFeedLatestAnswer()`: Get current ETH/USD price / 获取当前 ETH/USD 价格
- `convertEthToUsd()`: Convert ETH amount to USD value / 将 ETH 数量转换为 USD 价值

**Security Features / 安全特性:**
- Only owner can withdraw funds / 只有所有者可以提取资金
- Time-locked withdrawals and refunds / 时间锁定的提款和退款
- Minimum investment amount enforcement / 强制执行最小投资金额
- Reentrancy protection using `call` method / 使用 `call` 方法防止重入攻击

### Counter Contract / 计数器合约

Simple counter with increment functionality:
- `inc()`: Increment counter by 1 / 计数器加 1
- `incBy(uint by)`: Increment counter by specified amount / 计数器增加指定数量

简单的计数器，带递增功能：
- `inc()`: 计数器加 1
- `incBy(uint by)`: 计数器增加指定数量

---

## Network Configuration / 网络配置

The project is configured to work with:
- **Sepolia Testnet**: Main deployment network
- **Hardhat Mainnet (EDR)**: Simulated mainnet environment
- **Hardhat Op (EDR)**: Simulated Optimism environment

项目配置为支持以下网络：
- **Sepolia 测试网**: 主要部署网络
- **Hardhat Mainnet (EDR)**: 模拟主网环境
- **Hardhat Op (EDR)**: 模拟 Optimism 环境

---

## Development / 开发

### Run Help / 查看帮助

```bash
npx hardhat help
```

### Available Tasks / 可用任务

- `compile`: Compile contracts / 编译合约
- `test`: Run tests / 运行测试
- `node`: Start local Hardhat node / 启动本地 Hardhat 节点
- `clean`: Clean cache and artifacts / 清理缓存和编译产物
- `verify`: Verify contracts on Etherscan / 在 Etherscan 上验证合约

---

## License / 许可证

ISC

---

## Resources / 资源

- [Hardhat Documentation](https://hardhat.org/docs)
- [Solidity Documentation](https://docs.soliditylang.org/)
- [Chainlink Documentation](https://docs.chain.link/)
- [Ethers.js Documentation](https://docs.ethers.org/)

---

## Notes / 注意事项

- This is a tutorial project for learning purposes / 这是一个用于学习目的的教程项目
- Always use test networks for testing / 请始终使用测试网络进行测试
- Never commit private keys or sensitive information / 永远不要提交私钥或敏感信息
- The FundMe contract uses Chainlink price feeds on Sepolia testnet / FundMe 合约使用 Sepolia 测试网上的 Chainlink 价格源
