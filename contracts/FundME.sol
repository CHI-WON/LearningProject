//SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

/**
 * @title FundMe
 * @notice 一个去中心化的众筹合约，支持以下功能：
 *         1. 创建一个收款函数
 *         2. 记录投资人并且查看
 *         3. 在锁定期内，达到目标值，生产商可以提款
 *         4. 在锁定期内，没有达到目标值，投资人在锁定期以后退款
 * @dev 使用 Chainlink 价格预言机获取 ETH/USD 汇率
 */
contract FundMe {
    /// @notice 记录每个投资人的投资金额
    mapping(address => uint256) public fundersToAmount;

    /// @notice 最小投资金额（USD），单位为 wei
    uint256 constant MINIMUM_VALUE = 100 * 10 ** 18;
    
    /// @notice Chainlink 价格预言机接口，用于获取 ETH/USD 汇率
    AggregatorV3Interface internal dataFeed;

    /// @notice 目标筹资金额（USD），单位为 wei
    uint256 constant TARGET = 1000 * 10 ** 18;

    /// @notice 合约所有者地址
    address public owner;

    /// @notice 合约部署时间戳
    uint256 deploymentTimestamp;
    
    /// @notice 锁定期时长（秒）
    uint256 lockTime;

    /// @notice ERC20 代币合约地址（用于特殊权限调用）
    address erc20Addr;

    /// @notice 标志位，表示是否成功提取资金
    bool public getFundSuccess = false;

    /**
     * @notice 构造函数，初始化合约
     * @param _lockTime 锁定期时长（秒），在此期限内不能提取或退款
     * @dev 使用 Sepolia 测试网的 Chainlink 价格预言机地址
     */
    constructor(uint256 _lockTime) {
        // Sepolia testnet Chainlink ETH/USD price feed
        dataFeed = AggregatorV3Interface(0x694AA1769357215DE4FAC081bf1f309aDC325306);
        owner = msg.sender;
        deploymentTimestamp = block.timestamp;
        lockTime = _lockTime;
    }

    /**
     * @notice 投资函数，允许用户向合约发送 ETH
     * @dev 要求投资金额必须大于等于最小投资金额，且必须在锁定期内
     * @dev 投资金额会被记录到 fundersToAmount 映射中
     */
    function fund() external payable {
        require(convertEthToUsd(msg.value) >= MINIMUM_VALUE, "Send more ETH");
        require(block.timestamp < deploymentTimestamp + lockTime, "window is closed");
        fundersToAmount[msg.sender] = msg.value;
    }

    /**
     * @notice 获取 Chainlink 价格预言机的最新价格
     * @notice 从 Chainlink 价格预言机获取最新的 ETH/USD 价格
     * @return answer ETH/USD 价格（带 8 位小数）
     * @dev 价格数据来自 Chainlink 价格预言机
     */
    function getChainlinkDataFeedLatestAnswer() public view returns (int) {
        (
            int answer, 
        ) = dataFeed.latestRoundData();
        return answer;
    }

    /**
     * @notice 将 ETH 数量转换为 USD 价值
     * @param ethAmount ETH 数量（单位为 wei）
     * @return USD 价值（单位为 wei）
     * @dev 使用 Chainlink 价格预言机的实时汇率进行转换
     */
    function convertEthToUsd(uint256 ethAmount) internal view returns(uint256){
        uint256 ethPrice = uint256(getChainlinkDataFeedLatestAnswer());
        return ethAmount * ethPrice / (10 ** 8);
    }

    /**
     * @notice 转移合约所有权
     * @param newOwner 新所有者地址
     * @dev 只能由当前所有者调用
     */
    function transferOwnership(address newOwner) public onlyOwner{
        owner = newOwner;
    }

    /**
     * @notice 提取资金函数，仅在达到目标金额且锁定期结束后可调用
     * @dev 只能由合约所有者调用，且必须在锁定期结束后
     * @dev 要求合约余额的 USD 价值必须大于等于目标金额
     * @dev 使用 call 方法进行 ETH 转账，这是推荐的安全转账方式
     */
    function getFund() external windowClosed onlyOwner{
        require(convertEthToUsd(address(this).balance) >= TARGET, "Target is not reached");
        // transfer: transfer ETH and revert if tx failed
        // payable(msg.sender).transfer(address(this).balance);
        
        // send: transfer ETH and return false if failed
        // bool success = payable(msg.sender).send(address(this).balance);
        // require(success, "tx failed");
        
        // call: transfer ETH with data return value of function and bool (推荐方式)
        bool success;
        (success, ) = payable(msg.sender).call{value: address(this).balance}("");
        require(success, "transfer tx failed");
        fundersToAmount[msg.sender] = 0;
        getFundSuccess = true;
    }

    /**
     * @notice 退款函数，允许投资人在未达到目标金额时取回投资
     * @dev 只能在锁定期结束后调用
     * @dev 要求合约余额的 USD 价值必须小于目标金额
     * @dev 要求调用者必须有投资记录
     */
    function refund() external windowClosed {
        require(convertEthToUsd(address(this).balance) < TARGET, "Target is reached");
        require(fundersToAmount[msg.sender] != 0, "there is no fund for you");
        bool success;
        (success, ) = payable(msg.sender).call{value: fundersToAmount[msg.sender]}("");
        require(success, "transfer tx failed");
        fundersToAmount[msg.sender] = 0;
    }

    /**
     * @notice 设置投资人的投资金额（仅限 ERC20 合约调用）
     * @param funder 投资人地址
     * @param amountToUpdate 要更新的投资金额
     * @dev 只能由预设的 ERC20 合约地址调用，用于支持 ERC20 代币投资
     */
    function setFunderToAmount(address funder, uint256 amountToUpdate) external {
        require(msg.sender == erc20Addr, "you do not have permission to call this funtion");
        fundersToAmount[funder] = amountToUpdate;
    }

    /**
     * @notice 设置 ERC20 代币合约地址
     * @param _erc20Addr ERC20 代币合约地址
     * @dev 只能由合约所有者调用
     */
    function setErc20Addr(address _erc20Addr) public onlyOwner {
        erc20Addr = _erc20Addr;
    }

    /**
     * @notice 修饰符：检查锁定期是否已结束
     * @dev 要求当前时间必须大于等于部署时间加上锁定期
     */
    modifier windowClosed() {
        require(block.timestamp >= deploymentTimestamp + lockTime, "window is not closed");
        _;
    }

    /**
     * @notice 修饰符：检查调用者是否为合约所有者
     * @dev 要求 msg.sender 必须等于 owner
     */
    modifier onlyOwner() {
        require(msg.sender == owner, "this function can only be called by owner");
        _;
    }

}