// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;
import {ERC4626} from "@openzeppelin/contracts/token/ERC20/extensions/ERC4626.sol";
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {Ownable2Step, Ownable} from "@openzeppelin/contracts/access/Ownable2Step.sol";
import {Pausable} from "@openzeppelin/contracts/utils/Pausable.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import {MockYieldStrategy} from "./MockYieldStrategy.sol";

contract StrataVault is ERC4626, Ownable2Step, Pausable, ReentrancyGuard {
    using SafeERC20 for IERC20;
    uint256 public constant BPS = 10_000;
    uint256 public depositCap;
    uint16 public performanceFeeBps;
    address public feeRecipient;
    MockYieldStrategy public strategy;
    uint256 public accountingCheckpoint;
    event StrategyConfigured(address indexed strategy);
    event CapitalAllocated(uint256 assets);
    event StrategyReported(uint256 managedAssets, uint256 gain, uint256 fee);
    event EmergencyExit(uint256 assetsRecovered);
    error InvalidConfiguration(); error CapExceeded(); error InsufficientLiquidity();

    constructor(IERC20 asset_, uint256 cap_, address feeRecipient_) ERC20("StrataVault Share", "svUSDC") ERC4626(asset_) Ownable(msg.sender) {
        if (feeRecipient_ == address(0)) revert InvalidConfiguration();
        depositCap = cap_; feeRecipient = feeRecipient_; performanceFeeBps = 1_000;
    }
    function _decimalsOffset() internal pure override returns (uint8) { return 3; }
    function totalAssets() public view override returns (uint256) { return IERC20(asset()).balanceOf(address(this)) + (address(strategy) == address(0) ? 0 : strategy.totalAssets()); }
    function maxDeposit(address) public view override returns (uint256) { return paused() || totalAssets() >= depositCap ? 0 : depositCap - totalAssets(); }
    function maxMint(address receiver) public view override returns (uint256) { return convertToShares(maxDeposit(receiver)); }
    function setStrategy(MockYieldStrategy strategy_) external onlyOwner { if (address(strategy) != address(0) || strategy_.vault() != address(this) || address(strategy_.asset()) != asset()) revert InvalidConfiguration(); strategy = strategy_; accountingCheckpoint = totalAssets(); emit StrategyConfigured(address(strategy_)); }
    function setDepositCap(uint256 cap_) external onlyOwner { if (cap_ < totalAssets()) revert InvalidConfiguration(); depositCap = cap_; }
    function setPerformanceFee(uint16 bps, address recipient) external onlyOwner { if (bps > 2_000 || recipient == address(0)) revert InvalidConfiguration(); performanceFeeBps = bps; feeRecipient = recipient; }
    function pause() external onlyOwner { _pause(); } function unpause() external onlyOwner { _unpause(); }
    function allocate(uint256 assets) external onlyOwner nonReentrant { if (address(strategy) == address(0) || assets > IERC20(asset()).balanceOf(address(this))) revert InvalidConfiguration(); IERC20(asset()).safeTransfer(address(strategy), assets); accountingCheckpoint = totalAssets(); emit CapitalAllocated(assets); }
    function report() external onlyOwner nonReentrant returns (uint256 gain, uint256 fee) { uint256 managed = totalAssets(); if (managed > accountingCheckpoint) { gain = managed - accountingCheckpoint; fee = gain * performanceFeeBps / BPS; if (fee > 0) strategy.withdrawTo(feeRecipient, fee); } accountingCheckpoint = totalAssets(); emit StrategyReported(accountingCheckpoint, gain, fee); }
    function emergencyExit() external onlyOwner { uint256 amount = address(strategy) == address(0) ? 0 : strategy.totalAssets(); if (amount > 0) strategy.withdrawTo(address(this), amount); accountingCheckpoint = totalAssets(); emit EmergencyExit(amount); }
    function deposit(uint256 assets, address receiver) public override whenNotPaused nonReentrant returns (uint256) { if (assets > maxDeposit(receiver)) revert CapExceeded(); return super.deposit(assets, receiver); }
    function mint(uint256 shares, address receiver) public override whenNotPaused nonReentrant returns (uint256) { if (shares > maxMint(receiver)) revert CapExceeded(); return super.mint(shares, receiver); }
    function _withdraw(address caller, address receiver, address owner, uint256 assets, uint256 shares) internal override { uint256 idle = IERC20(asset()).balanceOf(address(this)); if (idle < assets) { if (address(strategy) == address(0) || strategy.totalAssets() < assets - idle) revert InsufficientLiquidity(); strategy.withdrawTo(address(this), assets - idle); } super._withdraw(caller, receiver, owner, assets, shares); accountingCheckpoint = totalAssets(); }
}
