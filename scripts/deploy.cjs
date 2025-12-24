// scripts/deploy.cjs
const hre = require("hardhat");

async function main() {
  const [deployer] = await hre.ethers.getSigners();

  console.log("Deploying with:", deployer.address);

  const Registry = await hre.ethers.getContractFactory("Registry");
  const registry = await Registry.deploy(deployer.address); // <-- IMPORTANT

  await registry.deployed();

  console.log("Registry deployed at:", registry.address);
  console.log("Validator:", await registry.validator());
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
