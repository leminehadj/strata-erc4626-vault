// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

contract MockYieldStrategy {
    using SafeERC20 for IERC20;
    IERC20 public immutable asset;
    address public immutable vault;
    error OnlyVault(); error InsufficientLiquidity();
    constructor(IERC20 asset_, address vault_) { asset = asset_; vault = vault_; }
    modifier onlyVault() { if (msg.sender != vault) revert OnlyVault(); _; }
    function totalAssets() external view returns (uint256) { return asset.balanceOf(address(this)); }
    function withdrawTo(address recipient, uint256 amount) external onlyVault {
        if (amount > asset.balanceOf(address(this))) revert InsufficientLiquidity();
        asset.safeTransfer(recipient, amount);
    }
}

