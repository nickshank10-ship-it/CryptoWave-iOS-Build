import SwiftUI
import Foundation

/// Display-only CoinLore pilot. No saved market history, notification scheduling,
/// orders, paper fills, research scoring, or inference. The scorecard remains offline.
struct OfflineSignalResultsView: View {
    @State private var period = "24h"
    @State private var stream = "App"
    @State private var model = "CW-TA-1"
    @State private var horizon = "15m"
    @State private var asset = "BTC-USD"
    @State private var direction = "Long"
    @State private var displayQuotes: [String: Double] = [:]
    @State private var receivedAt: Date?
    @State private var lastRequest: Date?
    @State private var fetching = false
    @State private var displayStatus = "Not loaded"
    private let unavailable = "Unavailable"
    private var breakout: Bool { model == "CW-BREAKOUT-1" }
    private var dex: Bool { model == "CW-DEX-SHAPE-0" }
    private var horizons: [String] {
        switch model {
        case "CW-TA-1": return ["15m", "1h", "4h", "24h"]
        case "CW-TA-2": return ["4h", "24h"]
        case "CW-BREAKOUT-1": return ["24h"]
        case "CW-SWING-1": return ["72h", "120h"]
        case "CW-DEX-SHAPE-0": return ["4h"]
        default: return ["4h", "24h", "72h", "120h"]
        }
    }
    private var models: [String] {
        switch stream {
        case "Research": return ["CW-TA-1","CW-TA-2","CW-XMARKET-1","CW-WAVE-2","CW-SWING-1","CW-DEX-SHAPE-0","CW-BREAKOUT-1"]
        case "Paper": return ["CW-TA-1","CW-TA-2","CW-BREAKOUT-1"]
        default: return ["CW-TA-1","CW-TA-2"]
        }
    }
    private var assets: [String] {
        dex ? ["WETH/USDC · Uniswap v3"] : CoinUniverse.pairs
    }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack(spacing: 12) {
                        WaveBrandIcon(size: 58)
                        VStack(alignment: .leading, spacing: 3) {
                            Text("CryptoWave").font(.title2.bold())
                            Text("Signal intelligence").font(.subheadline).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: "lock.shield").foregroundStyle(.cyan)
                    }
                    VStack(alignment: .leading, spacing: 9) {
                        Label("MARKET DISPLAY · RESEARCH PAUSED", systemImage: "shield.checkered")
                            .font(.caption.weight(.semibold)).foregroundStyle(.cyan)
                        Text("Outcome verification paused").font(.title2.bold())
                        Text("CoinLore has reconfirmed free attributed commercial display and ordinary indicators. AI training, outcome scoring, and learned model deployment are not authorized. No live signal, trade, or performance percentage is shown.")
                            .font(.subheadline).foregroundStyle(.secondary)
                    }.frame(maxWidth: .infinity, alignment: .leading).padding(18)
                        .background(Color.cyan.opacity(0.09), in: RoundedRectangle(cornerRadius: 18))
                        .overlay { RoundedRectangle(cornerRadius: 18).strokeBorder(Color.cyan.opacity(0.25)) }
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Prospective scorecard").font(.headline)
                        Picker("Period", selection: $period) {
                            Text("Rolling 24h").tag("24h")
                            Text("Cumulative").tag("all")
                        }.pickerStyle(.segmented)
                        Picker("Signal stream", selection: $stream) {
                            Text("App").tag("App")
                            Text("Research").tag("Research")
                            Text("Paper").tag("Paper")
                        }.pickerStyle(.segmented)
                        LabeledContent("Candidate model") {
                            Picker("Model", selection: $model) {
                                ForEach(models, id: \.self) { Text($0).tag($0) }
                            }.labelsHidden().pickerStyle(.menu)
                        }
                        LabeledContent("Candidate asset") {
                            Picker("Candidate asset", selection: $asset) {
                                ForEach(assets, id: \.self) { Text($0).tag($0) }
                            }.labelsHidden().pickerStyle(.menu)
                        }
                        Picker("Direction", selection: $direction) {
                            Text("Long").tag("Long")
                            Text("Short").tag("Short")
                        }.pickerStyle(.segmented)
                        Picker("Horizon", selection: $horizon) {
                            ForEach(horizons, id: \.self) { Text($0).tag($0) }
                        }.pickerStyle(.segmented)
                        Text(period == "24h" ? "Rolling 24 hours · UTC issue-time window" : dex ? "No approved DEX prospective start" : "Requested start: Dec 19, 2026 UTC · no approved prospective ledger")
                            .font(.caption).foregroundStyle(.secondary)
                        if breakout {
                            Text("Fixed closed-candle experimental strategy · up to 24h hold, not a fixed directional forecast. No validated paper fills or app-issued records.")
                                .font(.caption).foregroundStyle(.orange)
                        }
                        if dex {
                            Text("DEX candidate, not frozen. USDC quote is not USD. No confirmed real-market issuance.")
                                .font(.caption).foregroundStyle(.orange)
                        }
                    }.padding(16).background(.thinMaterial, in: RoundedRectangle(cornerRadius: 18))
                    LazyVGrid(columns: [GridItem(.flexible()),GridItem(.flexible())], spacing: 12) {
                        metric(breakout ? "Completed simulated trades" : "Direction accuracy", "scope")
                        metric("Net-win rate", "checkmark.seal")
                        metric(breakout ? "Mean net / simulated trade" : "Mean net / forecast", "chart.line.uptrend.xyaxis")
                        metric("Mean net / opportunity", "chart.bar.xaxis")
                    }
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Outcome ledger").font(.headline)
                        ForEach(["Issued","Eligible","Matured","Pending","Excluded / missing","Wins / losses / ties"], id: \.self) { name in
                            LabeledContent(name, value: "Unknown").font(.subheadline)
                        }
                        Divider()
                        Text("Outcome unavailable — rights blocked").font(.caption.weight(.medium)).foregroundStyle(.orange)
                        Text("No records are loaded, including from previous app caches. Unknown counts are not zero.")
                            .font(.caption).foregroundStyle(.secondary)
                    }.padding(16).background(.thinMaterial, in: RoundedRectangle(cornerRadius: 18))
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Cost-adjusted controls").font(.headline)
                        ForEach(["40 bp","80 bp","120 bp"], id: \.self) { cost in
                            LabeledContent(cost, value: unavailable).font(.subheadline)
                        }
                        Text("Always-long, always-short, prior momentum, actual funding/slippage, drawdown and uncertainty require matched authorized samples.")
                            .font(.caption).foregroundStyle(.secondary)
                    }.padding(16).background(.thinMaterial, in: RoundedRectangle(cornerRadius: 18))
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Market display").font(.headline)
                            Spacer()
                            Text(displayStatus).font(.caption.weight(.medium)).foregroundStyle(.orange)
                        }
                        Text("CoinLore · attributed commercial display permitted")
                            .font(.subheadline.weight(.medium))
                        Text("BTC and ETH pilot · USD aggregate references, not native exchange listings.")
                            .font(.caption).foregroundStyle(.secondary)
                        ForEach(["BTC", "ETH"], id: \.self) { symbol in
                            LabeledContent(symbol, value: displayQuotes[symbol].map { $0.formatted(.currency(code: "USD")) } ?? unavailable).font(.subheadline)
                        }
                        Button(fetching ? "Loading…" : "Refresh BTC / ETH display") {
                            Task { await refreshDisplay() }
                        }.buttonStyle(.borderedProminent).disabled(fetching)
                        if let receivedAt {
                            Text("Received: \(receivedAt.formatted(date: .abbreviated, time: .standard)) · provider price time unknown")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        Text("Manual refresh only · minimum 60 seconds between requests. No executable exchange quote or guaranteed freshness.")
                            .font(.caption).foregroundStyle(.secondary)
                        Link("Data provided by CoinLore", destination: URL(string: "https://www.coinlore.com")!)
                            .font(.caption.weight(.medium))
                        Divider()
                        Text("AI research, paper scoring, model-weight use, third-party processing and perpetual retention are not granted. Display quotes are held in memory only.")
                            .font(.caption).foregroundStyle(.orange)
                    }.padding(16).frame(maxWidth: .infinity, alignment: .leading)
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 18))
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Economic data").font(.headline)
                            Spacer()
                            Text("Not connected").font(.caption.weight(.medium)).foregroundStyle(.orange)
                        }
                        Text("U.S. Bureau of Labor Statistics")
                            .font(.subheadline.weight(.medium))
                        ForEach(["Headline CPI", "Core CPI", "Nonfarm payrolls", "Unemployment rate"], id: \.self) { series in
                            LabeledContent(series, value: unavailable).font(.subheadline)
                        }
                        Text("Public-domain statistics identified. Release vintage, actual receipt and source access verification pending. No economic data loaded.")
                            .font(.caption).foregroundStyle(.secondary)
                        Link("Source: Bureau of Labor Statistics", destination: URL(string: "https://www.bls.gov")!)
                            .font(.caption.weight(.medium))
                        Text("BLS.gov cannot vouch for the data or analyses derived from these data after the data have been retrieved from BLS.gov.")
                            .font(.caption2).foregroundStyle(.secondary)
                    }.padding(16).frame(maxWidth: .infinity, alignment: .leading)
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 18))
                    VStack(alignment: .leading, spacing: 9) {
                        Text("Separate research source under review").font(.headline)
                        Text("FairOnChain · WETH/USDC").font(.subheadline.weight(.medium))
                        Text("Direct Uniswap swap records. Research candidate only; no source acquired or model validated in this preview.")
                            .font(.caption).foregroundStyle(.secondary)
                        Text("No real execution · No performance guarantee").font(.caption2).foregroundStyle(.secondary)
                    }.padding(16).frame(maxWidth: .infinity, alignment: .leading)
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 18))
                }.padding(18)
            }
            .background(CWPalette.ink)
            .navigationTitle("Results").navigationBarTitleDisplayMode(.inline)
        }
        .onChange(of: stream) { _,_ in
            if !models.contains(model) { model = models[0] }
        }
        .onChange(of: model) { _,_ in
            horizon = horizons[0]
            if !assets.contains(asset) { asset = assets[0] }
        }
    }
    // Manual, single batched GET; no history or research feed, no retry or background polling.
    @MainActor private func refreshDisplay() async {
        guard !fetching else { return }
        let now = Date()
        if let lastRequest, now.timeIntervalSince(lastRequest) < 60 {
            displayStatus = "Wait before refreshing"
            return
        }
        fetching = true
        lastRequest = now
        displayStatus = "Loading"
        displayQuotes = [:]
        receivedAt = nil
        defer { fetching = false }
        do {
            let values = try await CoinLoreDisplayOnly.fetch()
            displayQuotes = values
            receivedAt = Date()
            displayStatus = "Display received"
        } catch {
            displayStatus = "Unavailable"
        }
    }
    private func metric(_ title: String, _ icon: String) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            Image(systemName: icon).font(.subheadline).foregroundStyle(.cyan)
            Text(unavailable).font(.headline)
            Text(title).font(.caption).foregroundStyle(.secondary)
        }.frame(maxWidth: .infinity, alignment: .leading)
            .padding(14).background(.thinMaterial, in: RoundedRectangle(cornerRadius: 15))
    }
}

// Limited source adapter, never connected to the scorecard or paper engine.
private final class CoinLoreNoRedirect: NSObject, URLSessionTaskDelegate {
    func urlSession(_ session: URLSession, task: URLSessionTask,
                    willPerformHTTPRedirection response: HTTPURLResponse,
                    newRequest request: URLRequest,
                    completionHandler: @escaping (URLRequest?) -> Void) {
        completionHandler(nil)
    }
}

private enum CoinLoreDisplayOnly {
    struct Quote: Decodable {
        let id: String
        let symbol: String
        let price_usd: String
    }
    enum Failure: Error { case invalidResponse }
    static func fetch() async throws -> [String: Double] {
        let address = URL(string: "https://api.coinlore.net/api/ticker/?id=90,80")!
        let config = URLSessionConfiguration.ephemeral
        config.urlCache = nil
        config.httpCookieStorage = nil
        config.httpShouldSetCookies = false
        config.requestCachePolicy = .reloadIgnoringLocalCacheData
        config.timeoutIntervalForRequest = 10
        config.timeoutIntervalForResource = 15
        let session = URLSession(configuration: config, delegate: CoinLoreNoRedirect(), delegateQueue: nil)
        defer { session.invalidateAndCancel() }
        let (bytes, response) = try await session.bytes(from: address)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200,
              http.url == address else { throw Failure.invalidResponse }
        var data = Data()
        for try await byte in bytes {
            guard data.count < 32_768 else { throw Failure.invalidResponse }
            data.append(byte)
        }
        let rows = try JSONDecoder().decode([Quote].self, from: data)
        guard rows.count == 2 else { throw Failure.invalidResponse }
        let expected = ["90": "BTC", "80": "ETH"]
        var values: [String: Double] = [:]
        for row in rows {
            guard expected[row.id] == row.symbol, values[row.symbol] == nil,
                  let price = Double(row.price_usd), price.isFinite, price > 0
            else { throw Failure.invalidResponse }
            values[row.symbol] = price
        }
        guard values.count == 2 else { throw Failure.invalidResponse }
        return values
    }
}
