# Architecture

```mermaid
flowchart LR
    U[Depositor] -->|assets| V[StrataVault ERC-4626 vault]
    V -->|shares| U
    V -->|bounded allocation| S[Yield strategy]
    S -->|liquidity / gains| V
    K[Keeper] -->|report| V
    V -. events .-> A[Accounting API]
    A --> W[React dashboard]
```

The vault is the authoritative share ledger. `totalAssets()` includes idle assets plus the strategy's current asset balance, so gains and losses flow into ERC-4626 conversions without an off-chain oracle.

The strategy cannot mint shares and can return assets only when called by its immutable vault. Governance can allocate idle funds, report gains, recall all strategy liquidity, pause new deposits, and update bounded configuration.

The API/dashboard layer is read-only in the local portfolio environment. Transaction construction can later be attached through wagmi/viem without moving accounting authority out of the contracts.

