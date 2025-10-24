const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("SimpleVoting", function () {
  let simpleVoting;
  let owner;
  let addr1;
  let addr2;

  beforeEach(async function () {
    [owner, addr1, addr2] = await ethers.getSigners();
    const SimpleVoting = await ethers.getContractFactory("SimpleVoting");
    simpleVoting = await SimpleVoting.deploy();
    await simpleVoting.deployed();
  });

  it("Should create a proposal", async function () {
    await simpleVoting.createProposal("Test proposal", 3600);
    const proposal = await simpleVoting.getProposal(0);
    expect(proposal.description).to.equal("Test proposal");
  });

  it("Should allow voting", async function () {
    await simpleVoting.createProposal("Test proposal", 3600);
    await simpleVoting.connect(addr1).vote(0, true);
    const proposal = await simpleVoting.getProposal(0);
    expect(proposal.yesVotes).to.equal(1);
  });

  it("Should prevent double voting", async function () {
    await simpleVoting.createProposal("Test proposal", 3600);
    await simpleVoting.connect(addr1).vote(0, true);
    await expect(simpleVoting.connect(addr1).vote(0, false))
      .to.be.revertedWith("Already voted");
  });
});
