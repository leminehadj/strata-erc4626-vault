import { expect } from "chai";
import { ethers } from "hardhat";
describe("StrataVault", () => {
  const unit = 10n ** 6n;
  async function fixture() {
    const [owner, alice, bob, feeRecipient] = await ethers.getSigners();
    const Asset = await ethers.getContractFactory("MockAsset"); const asset = await Asset.deploy();
    const Vault = await ethers.getContractFactory("StrataVault"); const vault = await Vault.deploy(asset, 1_000_000n * unit, feeRecipient.address);
    const Strategy = await ethers.getContractFactory("MockYieldStrategy"); const strategy = await Strategy.deploy(asset, await vault.getAddress());
    await vault.setStrategy(strategy);
    for (const user of [alice, bob]) { await asset.mint(user.address, 100_000n * unit); await (asset.connect(user) as any).approve(vault, ethers.MaxUint256); }
    return { owner, alice, bob, feeRecipient, asset, vault, strategy };
  }
  it("implements proportional ERC-4626 deposits and redemptions", async () => { const { alice, asset, vault } = await fixture(); await (vault.connect(alice) as any).deposit(10_000n * unit, alice.address); expect(await vault.previewRedeem(await vault.balanceOf(alice.address))).to.equal(10_000n * unit); await (vault.connect(alice) as any).redeem(await vault.balanceOf(alice.address), alice.address, alice.address); expect(await asset.balanceOf(alice.address)).to.equal(100_000n * unit); });
  it("includes strategy gains and charges only bounded performance fees", async () => { const { alice, feeRecipient, asset, vault, strategy } = await fixture(); await (vault.connect(alice) as any).deposit(10_000n * unit, alice.address); await vault.allocate(8_000n * unit); await asset.mint(strategy, 1_000n * unit); await vault.report(); expect(await asset.balanceOf(feeRecipient.address)).to.equal(100n * unit); expect(await vault.totalAssets()).to.equal(10_900n * unit); });
  it("pulls strategy liquidity for withdrawals and emergency exits", async () => { const { alice, asset, vault, strategy } = await fixture(); await (vault.connect(alice) as any).deposit(10_000n * unit, alice.address); await vault.allocate(9_000n * unit); await (vault.connect(alice) as any).withdraw(5_000n * unit, alice.address, alice.address); expect(await asset.balanceOf(alice.address)).to.equal(95_000n * unit); await vault.emergencyExit(); expect(await asset.balanceOf(strategy)).to.equal(0); });
  it("enforces caps and pause controls", async () => { const { alice, vault } = await fixture(); await vault.setDepositCap(1_000n * unit); await expect((vault.connect(alice) as any).deposit(1_001n * unit, alice.address)).to.be.revertedWithCustomError(vault, "CapExceeded"); await vault.pause(); expect(await vault.maxDeposit(alice.address)).to.equal(0); });
  it("dilutes donation-based first-depositor attacks with virtual shares", async () => { const { alice, bob, asset, vault } = await fixture(); await (vault.connect(alice) as any).deposit(1, alice.address); await (asset.connect(alice) as any).transfer(vault, 10_000n * unit); const bobShares = await (vault.connect(bob) as any).deposit.staticCall(1_000n * unit, bob.address); expect(bobShares).to.be.greaterThan(0); });
});
