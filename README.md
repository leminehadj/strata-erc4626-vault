# StrataVault ERC-4626 Yield Vault

StrataVault is a full-stack tokenized yield vault demonstrating precise ERC-4626 accounting, constrained strategy allocation, transparent fees, and defensive behavior under adversarial deposits and liquidity conditions.

It includes production-shaped Solidity contracts, a deterministic strategy simulator, an accounting API, and a responsive portfolio dashboard. Everything runs locally without wallets, RPC credentials, or real funds.

## Core capabilities

- ERC-4626 deposit, mint, withdraw, redeem, preview, and conversion semantics;
- virtual shares/assets to reduce first-depositor inflation attacks;
- configurable deposit cap and bounded performance fee;
- strategy allocation included in `totalAssets()`;
- automatic strategy liquidity pullback during withdrawals;
- gain reporting, fee realization, pause, and emergency exit;
- API endpoints for accounting snapshots, history, activity, and quotes;
- dashboard for vault actions, share-price growth, allocation, and capacity.

## Quick start

Requirements: Node.js 20+ and npm.

```bash
npm install
npm run check
npm run dev
```

Open `http://localhost:5173`. The API runs at `http://127.0.0.1:4300`.

## Commands

| Command | Purpose |
| --- | --- |
| `npm run dev` | Start API and dashboard |
| `npm run test:contracts` | Run ERC-4626 accounting and attack tests |
| `npm test` | Run every contract, API, and UI test |
| `npm run compile` | Compile Solidity contracts |
| `npm run build` | Build all TypeScript packages and the dashboard |
| `npm run check` | Type-check, test, compile, and build the entire project |

## Layout

```text
packages/contracts/  ERC-4626 vault, mock asset, strategy adapter
packages/shared/     Typed accounting and event models
apps/api/            Read-only vault accounting and quote API
apps/web/            React operations and analytics dashboard
test/                Hardhat accounting and adversarial tests
docs/                Architecture and security specification
```

See [architecture](docs/ARCHITECTURE.md), [accounting specification](docs/ACCOUNTING.md), and [security model](docs/SECURITY_MODEL.md).

## Verification snapshot

- 5 vault accounting, strategy, liquidity, cap, pause, and inflation tests;
- 3 accounting API tests;
- frontend operations/analytics smoke test;
- strict TypeScript checks, Solidity compilation, and production builds.

This repository is research and portfolio software, not an audited production vault.

