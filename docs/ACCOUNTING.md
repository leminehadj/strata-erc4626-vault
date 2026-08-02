# Accounting specification

The vault uses OpenZeppelin's ERC-4626 implementation and a three-decimal virtual-share offset. Conversion rounding follows ERC-4626 requirements: deposits/redeems round down while mint/withdraw requirements round up.

```text
managed assets = idle assets + strategy assets
share price    = managed assets / share supply
gain           = managed assets - accounting checkpoint
fee            = gain × performance fee basis points / 10,000
```

Performance fees are assessed only on positive gains since the checkpoint and are paid in underlying assets. Deposits do not carry an entry fee. Withdrawals first consume idle capital, then request only the shortfall from the strategy.

The virtual offset does not make donation attacks impossible; it makes the attack economically lossy by diluting the first depositor against virtual liquidity. Caps and preview functions remain part of the defense.

