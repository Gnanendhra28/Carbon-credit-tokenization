const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("Carbon Credit Flow", function () {
  it("should mint tokens on approval and mint NFT on retire", async function () {
    const [deployer, validator, holder, buyer] = await ethers.getSigners();

    const Token = await ethers.getContractFactory("CarbonCreditToken");
    const token = await Token.deploy();
    await token.deployed();

    const NFT = await ethers.getContractFactory("OffsetNFT");
    const nft = await NFT.deploy();
    await nft.deployed();

    const Registry = await ethers.getContractFactory("Registry");
    const registry = await Registry.deploy(
      validator.address,
      token.address,
      nft.address
    );
    await registry.deployed();

    await token.setMinter(registry.address, true);
    await nft.transferOwnership(registry.address);

    // Submit by holder
    await registry
      .connect(holder)
      .submitProject("Test project", ethers.utils.parseUnits("50", 18));

    // Approve by validator
    await registry.connect(validator).approveProject(1);

    const balHolder = await token.balanceOf(holder.address);
    expect(ethers.utils.formatUnits(balHolder, 18)).to.equal("50.0");

    // transfer to buyer
    await token
      .connect(holder)
      .transfer(buyer.address, ethers.utils.parseUnits("20", 18));
    expect(
      ethers.utils.formatUnits(await token.balanceOf(buyer.address), 18)
    ).to.equal("20.0");

    // buyer approve and retire 5 tokens
    await token
      .connect(buyer)
      .approve(registry.address, ethers.utils.parseUnits("5", 18));
    await registry
      .connect(buyer)
      .retireCredits(ethers.utils.parseUnits("5", 18));

    // NFT #1 should belong to buyer
    const owner = await nft.ownerOf(1);
    expect(owner).to.equal(buyer.address);
  });
});
