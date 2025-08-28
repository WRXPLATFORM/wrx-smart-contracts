const { ethers, upgrades } = require("hardhat");
const fs = require("fs");

async function main() {
  const [deployer] = await ethers.getSigners();
  
  console.log("Deploying contracts with the account:", deployer.address);
  console.log("Account balance:", (await deployer.getBalance()).toString());

  // Deploy WRX Token
  console.log("\n1. Deploying WRX Token...");
  const WRXToken = await ethers.getContractFactory("WRXToken");
  const wrxToken = await WRXToken.deploy();
  await wrxToken.deployed();
  console.log("WRX Token deployed to:", wrxToken.address);

  // Deploy WRX Pre-Sale
  console.log("\n2. Deploying WRX Pre-Sale...");
  const WRXPreSale = await ethers.getContractFactory("WRXPreSale");
  const presaleRate = ethers.utils.parseUnits("1000", 18); // 1 MATIC = 1000 WRX
  const presaleCap = ethers.utils.parseUnits("1000000", 18); // 1M WRX cap
  const minContribution = ethers.utils.parseEther("1"); // 1 MATIC min
  const maxContribution = ethers.utils.parseEther("100"); // 100 MATIC max
  
  const wrxPreSale = await WRXPreSale.deploy(
    wrxToken.address,
    presaleRate,
    presaleCap,
    minContribution,
    maxContribution
  );
  await wrxPreSale.deployed();
  console.log("WRX Pre-Sale deployed to:", wrxPreSale.address);

  // Deploy WRX Property Investment
  console.log("\n3. Deploying WRX Property Investment...");
  const WRXPropertyInvestment = await ethers.getContractFactory("WRXPropertyInvestment");
  const platformFee = 250; // 2.5%
  const minInvestment = ethers.utils.parseUnits("100", 18); // 100 WRX
  
  const wrxPropertyInvestment = await WRXPropertyInvestment.deploy(
    wrxToken.address,
    platformFee,
    minInvestment
  );
  await wrxPropertyInvestment.deployed();
  console.log("WRX Property Investment deployed to:", wrxPropertyInvestment.address);

  // Verify contracts on Etherscan/Polygonscan
  if (network.name !== "hardhat" && network.name !== "localhost") {
    console.log("\n4. Waiting for block confirmations...");
    await wrxToken.deployTransaction.wait(6);
    await wrxPreSale.deployTransaction.wait(6);
    await wrxPropertyInvestment.deployTransaction.wait(6);

    console.log("\n5. Verifying contracts...");
    try {
      await hre.run("verify:verify", {
        address: wrxToken.address,
        constructorArguments: [],
      });
      console.log("WRX Token verified");
    } catch (error) {
      console.log("WRX Token verification failed:", error.message);
    }

    try {
      await hre.run("verify:verify", {
        address: wrxPreSale.address,
        constructorArguments: [
          wrxToken.address,
          presaleRate,
          presaleCap,
          minContribution,
          maxContribution
        ],
      });
      console.log("WRX Pre-Sale verified");
    } catch (error) {
      console.log("WRX Pre-Sale verification failed:", error.message);
    }

    try {
      await hre.run("verify:verify", {
        address: wrxPropertyInvestment.address,
        constructorArguments: [
          wrxToken.address,
          platformFee,
          minInvestment
        ],
      });
      console.log("WRX Property Investment verified");
    } catch (error) {
      console.log("WRX Property Investment verification failed:", error.message);
    }
  }

  // Save deployment addresses
  const deploymentInfo = {
    network: network.name,
    deployedAt: new Date().toISOString(),
    deployer: deployer.address,
    contracts: {
      WRXToken: wrxToken.address,
      WRXPreSale: wrxPreSale.address,
      WRXPropertyInvestment: wrxPropertyInvestment.address
    },
    constructorArgs: {
      WRXPreSale: {
        tokenAddress: wrxToken.address,
        rate: presaleRate.toString(),
        cap: presaleCap.toString(),
        minContribution: minContribution.toString(),
        maxContribution: maxContribution.toString()
      },
      WRXPropertyInvestment: {
        tokenAddress: wrxToken.address,
        platformFee: platformFee,
        minInvestment: minInvestment.toString()
      }
    }
  };

  fs.writeFileSync(
    `deployments-${network.name}.json`,
    JSON.stringify(deploymentInfo, null, 2)
  );

  console.log("\n6. Deployment Summary:");
  console.log("======================");
  console.log("Network:", network.name);
  console.log("Deployer:", deployer.address);
  console.log("WRX Token:", wrxToken.address);
  console.log("WRX Pre-Sale:", wrxPreSale.address);
  console.log("WRX Property Investment:", wrxPropertyInvestment.address);
  console.log("\nDeployment info saved to:", `deployments-${network.name}.json`);
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
