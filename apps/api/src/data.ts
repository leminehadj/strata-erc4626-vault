import type { ChartPoint, VaultEvent, VaultSnapshot } from "@strata/shared";
export const snapshot: VaultSnapshot = { totalAssets: 12_842_760, totalSupply: 11_984_400, sharePrice: 1.07162, apy: 8.42, strategyAssets: 10_916_346, idleAssets: 1_926_414, utilization: 85, depositCap: 20_000_000, performanceFee: 10, updatedAt: new Date().toISOString() };
export const history: ChartPoint[] = [1,2,3,4,5,6,7,8,9,10,11,12].map((n) => ({ label:`W${n}`, sharePrice: 1 + n*n*0.00049, tvl: 4_200_000 + n*720_000 }));
export const events: VaultEvent[] = [
 {id:"evt-1",type:"deposit",account:"0x71A2…10F9",assets:25000,shares:23329,timestamp:"2 min ago"},
 {id:"evt-2",type:"harvest",account:"Keeper",assets:18420,shares:0,timestamp:"3 hours ago"},
 {id:"evt-3",type:"withdraw",account:"0x8B21…A771",assets:8450,shares:7893,timestamp:"5 hours ago"},
 {id:"evt-4",type:"rebalance",account:"Governance",assets:420000,shares:0,timestamp:"1 day ago"}
];
