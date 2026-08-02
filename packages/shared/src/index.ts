export interface VaultSnapshot { totalAssets:number; totalSupply:number; sharePrice:number; apy:number; strategyAssets:number; idleAssets:number; utilization:number; depositCap:number; performanceFee:number; updatedAt:string }
export interface VaultEvent { id:string; type:"deposit"|"withdraw"|"harvest"|"rebalance"; account:string; assets:number; shares:number; timestamp:string }
export interface ChartPoint { label:string; sharePrice:number; tvl:number }

