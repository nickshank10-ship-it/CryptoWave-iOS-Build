import Foundation

// One explicit identity mapping. These are candidate USD spot feeds, not a claim that each is
// currently listed or sufficiently liquid. A current, valid provider response is always required.
struct ResearchAsset {
    let id: String
    let name: String
    let symbol: String
    var pair: String { symbol + "-USD" }
}
enum CoinUniverse {
    static let globalRankLimit = 30
    static let assets: [ResearchAsset] = [
        ResearchAsset(id: "btc-bitcoin", name: "Bitcoin", symbol: "BTC"),
        ResearchAsset(id: "eth-ethereum", name: "Ethereum", symbol: "ETH"),
        ResearchAsset(id: "sol-solana", name: "Solana", symbol: "SOL"),
        ResearchAsset(id: "xrp-xrp", name: "XRP", symbol: "XRP"),
        ResearchAsset(id: "doge-dogecoin", name: "Dogecoin", symbol: "DOGE"),
        ResearchAsset(id: "ada-cardano", name: "Cardano", symbol: "ADA"),
        ResearchAsset(id: "avax-avalanche", name: "Avalanche", symbol: "AVAX"),
        ResearchAsset(id: "link-chainlink", name: "Chainlink", symbol: "LINK"),
        ResearchAsset(id: "ltc-litecoin", name: "Litecoin", symbol: "LTC"),
        ResearchAsset(id: "bch-bitcoin-cash", name: "Bitcoin Cash", symbol: "BCH"),
        ResearchAsset(id: "trx-tron", name: "TRON", symbol: "TRX"),
        ResearchAsset(id: "hype-hyperliquid", name: "Hyperliquid", symbol: "HYPE"),
        ResearchAsset(id: "xlm-stellar", name: "Stellar", symbol: "XLM"),
        ResearchAsset(id: "dot-polkadot", name: "Polkadot", symbol: "DOT"),
        ResearchAsset(id: "atom-cosmos", name: "Cosmos", symbol: "ATOM"),
        ResearchAsset(id: "algo-algorand", name: "Algorand", symbol: "ALGO"),
        ResearchAsset(id: "near-near-protocol", name: "NEAR Protocol", symbol: "NEAR"),
        ResearchAsset(id: "uni-uniswap", name: "Uniswap", symbol: "UNI"),
        ResearchAsset(id: "aave-new", name: "Aave", symbol: "AAVE"),
        ResearchAsset(id: "etc-ethereum-classic", name: "Ethereum Classic", symbol: "ETC"),
        ResearchAsset(id: "fil-filecoin", name: "Filecoin", symbol: "FIL"),
        ResearchAsset(id: "hbar-hedera-hashgraph", name: "Hedera", symbol: "HBAR"),
        ResearchAsset(id: "xtz-tezos", name: "Tezos", symbol: "XTZ"),
        ResearchAsset(id: "shib-shiba-inu", name: "Shiba Inu", symbol: "SHIB"),
        ResearchAsset(id: "inj-injective-protocol", name: "Injective", symbol: "INJ"),
        ResearchAsset(id: "sui-sui", name: "Sui", symbol: "SUI"),
        ResearchAsset(id: "apt-aptos", name: "Aptos", symbol: "APT"),
        ResearchAsset(id: "arb-arbitrum", name: "Arbitrum", symbol: "ARB"),
        ResearchAsset(id: "op-optimism", name: "Optimism", symbol: "OP"),
        ResearchAsset(id: "icp-internet-computer", name: "Internet Computer", symbol: "ICP"),
        ResearchAsset(id: "pepe-pepe", name: "Pepe", symbol: "PEPE"),
        ResearchAsset(id: "bonk-bonk", name: "Bonk", symbol: "BONK"),
    ]
    static let pairs = assets.map(\.pair)
    static let byID = Dictionary(uniqueKeysWithValues:assets.map{($0.id,$0.pair)})
    static let pegged = Set(["usdt-tether","usdc-usd-coin","usde-ethena-usde","dai-dai","usd1-usd1","pyusd-paypal-usd","usds-usds","usdd-usdd","tusd-trueusd","fdusd-first-digital-usd","paxg-pax-gold","xaut-tether-gold"])
}
