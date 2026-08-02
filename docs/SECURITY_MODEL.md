# Security model

## Controls

- virtual-share inflation resistance;
- operation-correct ERC-4626 rounding;
- cap enforced against total managed assets;
- performance fee capped at 20%;
- two-step ownership transfer;
- pause for new deposits and mints;
- non-reentrant deposits, mints, allocation, and reporting;
- emergency recall of all strategy liquidity;
- strategy may return funds only to its immutable vault.

## Trust assumptions

The owner controls strategy selection, allocation, fees, cap, and pause state. Production ownership should use a delayed multisig. A strategy can lose its allocated balance; ERC-4626 share price correctly socializes that loss among current shareholders.

The included strategy is deterministic test infrastructure, not an external protocol integration. Live deployment requires adapter-specific slippage, oracle, liquidity, and governance analysis.

