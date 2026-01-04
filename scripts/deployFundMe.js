// import ethers.js
// create a main function
// deploy the FundMe contract
import { network } from "hardhat";

const { ethers } = await network.connect();

async function main() {
    // create factory
    const fundMeFactory = await ethers.getContractFactory("FundMe")
    console.log("Deploying FundMe contract...")
    //deploy contract from factory
    // _lockTime: 锁定期时间（秒），例如 7 天 = 7 * 24 * 60 * 60 = 604800 秒
    const lockTime = 7 * 24 * 60 * 60; // 7 天
    const fundMe = await fundMeFactory.deploy(lockTime)
    await fundMe.waitForDeployment()
    console.log("FundMe contract deployed to:", fundMe.target)
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});