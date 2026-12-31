# FOMONITOR - Project Summary

**Version:** 1.0  
**Last Updated:** November 2025  
**Platform:** iOS (SwiftUI, MVVM, CoreData)

---

## 📱 Project Overview

FOMONITOR is an iOS application designed to help investors understand how their emotions influence financial decisions. It combines portfolio tracking with behavioral insights to reduce impulsive actions driven by FOMO (Fear of Missing Out) and similar emotional biases.

**Core Philosophy:** "Better Safe Than Sorry" - The app promotes self-awareness and disciplined investing through calm, reflective analytics rather than performance competition.

---

## 🎯 Core Values

- **Transparency:** Clear analytics instead of hype
- **Calmness:** Neutral colors, no gamification, no dopamine loops
- **Self-awareness:** Tracking emotions and habits to promote balanced investing
- **Privacy:** All behavioral data stays on-device (CoreData, no external APIs for user data)

---

## 🏗️ Architecture

### Pattern: MVVM (Model-View-ViewModel)
- **Models:** Data structures and business logic
- **ViewModels:** State management and business logic coordination
- **Views:** SwiftUI presentation layer
- **Services:** Data fetching, persistence, and external API integration

### Technology Stack
- **UI Framework:** SwiftUI
- **Persistence:** CoreData (local storage)
- **Concurrency:** Async/Await, Combine
- **Charts:** Swift Charts
- **APIs:** Finnhub (primary), CoinGecko, Yahoo Finance (fallback)

---

## 📁 Project Structure

```
FomonitorApp/
├── FomonitorAppApp.swift          # App entry point
├── ContentView.swift               # Main tab navigation
├── SplashScreenView.swift          # App launch screen
│
├── Models/                         # Data Models (11 files)
│   ├── Asset.swift                 # Market asset (crypto/stock)
│   ├── AssetSortOption.swift       # Sorting options
│   ├── ChartTimePeriod.swift       # Time period enums
│   ├── EmotionalRiskCalculator.swift
│   ├── FOMOCalculator.swift        # Core FOMO index calculation
│   ├── FOMOExposureCalculator.swift
│   ├── MarketData.swift
│   ├── MoodEntry.swift             # Mood tracking model
│   ├── PortfolioAnalytics.swift    # Portfolio analytics
│   ├── PortfolioAsset.swift        # User holdings
│   ├── PortfolioNetWorthSnapshot.swift
│   └── UserBehavior.swift          # Behavior tracking model
│
├── ViewModels/                     # ViewModels (7 files)
│   ├── AddAssetViewModel.swift     # Add asset to portfolio
│   ├── DashboardViewModel.swift    # Dashboard state & FOMO index
│   ├── EmotionsViewModel.swift     # Mood entries management
│   ├── MarketViewModel.swift       # Market data & price updates
│   ├── NotificationsViewModel.swift
│   ├── PortfolioDetailViewModel.swift
│   └── PortfolioViewModel.swift    # Portfolio management
│
├── Views/                          # SwiftUI Views
│   ├── DashboardView.swift         # Main dashboard
│   ├── PortfolioView.swift         # Portfolio overview
│   ├── MarketView.swift             # Market prices (crypto/stocks)
│   ├── EmotionsView.swift           # Mood logging & trends
│   ├── AddAssetView.swift           # Add new holding
│   ├── EditAssetView.swift          # Edit existing holding
│   ├── AssetDetailView.swift        # Asset details & charts
│   ├── PortfolioDetailView.swift    # Portfolio asset details
│   ├── EditMoodEntryView.swift
│   ├── NotificationSettingsView.swift
│   └── Components/                  # Reusable UI components
│       ├── AllocationPieChart.swift
│       ├── AssetIconView.swift      # Asset icon/logo display
│       ├── AssetRow.swift           # Market asset row
│       ├── EmotionalRiskBadge.swift
│       ├── FOMOIndicator.swift      # FOMO index visualization
│       ├── MoodLogger.swift         # Mood input component
│       ├── NetWorthChart.swift      # Net worth trend chart
│       └── PortfolioAssetRow.swift  # Portfolio holding row
│
├── Services/                        # Business Logic Services (9 files)
│   ├── BehaviorTracker.swift        # User behavior tracking
│   ├── CoinGeckoService.swift      # Crypto prices (fallback)
│   ├── CoreDataMoodStore.swift      # Mood persistence
│   ├── FinnhubService.swift         # Primary market data API
│   ├── MoodStoreError.swift
│   ├── NetWorthTrackingService.swift
│   ├── NotificationDelegate.swift   # Notification delegate for foreground handling
│   ├── PortfolioStorageService.swift # Portfolio CRUD operations
│   └── YahooFinanceService.swift   # Stock prices (fallback)
│
├── CoreData/                        # CoreData Configuration
│   ├── MoodEntryEntity+Extensions.swift
│   └── PersistenceController.swift  # CoreData stack
│
├── Resources/
│   └── symbols_us.json              # Stock symbols reference
│
└── FomonitorApp.xcdatamodeld/      # CoreData Model Definition
    └── FomonitorApp.xcdatamodel/
        └── contents                 # Entity definitions
```

---

## 🗄️ CoreData Entities

### 1. MoodEntryEntity
- `id: UUID` - Unique identifier
- `mood: String` - Emoji mood representation
- `timestamp: Date` - When mood was logged
- `notes: String?` - Optional notes
- `marketVolatility: Double` - Market volatility at time of entry

### 2. UserBehaviorEntity
- `id: UUID` - Unique identifier
- `type: String` - Behavior type (marketViewOpened, assetTapped, priceCheck)
- `timestamp: Date` - When behavior occurred
- `assetId: String?` - Related asset (if applicable)
- `volatility: Double` - Market volatility at time
- `fomoIndex: Double` - FOMO index at time (optional)

### 3. PortfolioEntryEntity
- `id: UUID` - Unique identifier
- `symbol: String` - Asset symbol (e.g., "BTC", "AAPL")
- `amount: Double` - Quantity held
- `averageBuyPrice: Double` - Average purchase price (-1 if not set)
- `notes: String?` - Optional notes
- `timestampAdded: Date` - When added to portfolio

### 4. NetWorthEntryEntity
- `id: UUID` - Unique identifier
- `timestamp: Date` - Snapshot time
- `value: Double` - Net worth value

---

## 🧮 Core Logic & Calculations

### FOMO Index Calculation

**Basic Formula:**
```
FOMO Index = (checkFrequency × volatility) / max(timeSinceLastCheck, 1)
Result: Clamped to 0-100
```

**Portfolio-Weighted FOMO Index:**
- Calculates emotional risk per asset
- Weights by portfolio allocation
- Combines into overall portfolio FOMO score

**Levels:**
- **Low (0-30):** Balanced approach
- **Moderate (30-60):** Consider mindful breaks
- **High (60-100):** Time to step back and reflect

### Emotional Risk Calculation
- **Check Frequency:** How often user checks specific assets
- **Volatility:** Market volatility correlation
- **Mood Correlation:** Relationship between mood and market movements
- **Combined Score:** Weighted emotional risk per asset

### Behavior Tracking
- Tracks: Market view opens, asset taps, price checks
- Records: Timestamp, asset ID, volatility at time
- Calculates: Check frequency, patterns, correlations

---

## 📐 Complete Formulas & Algorithms

### 1. FOMO Index Calculation

**Basic FOMO Index:**
```
FOMO Index = (checkFrequency × volatility) / max(timeSinceLastCheck, 1)
Range: 0-100 (clamped)
```

**Parameters:**
- `checkFrequency`: Checks per hour (Double)
- `volatility`: Market volatility percentage (Double)
- `timeSinceLastCheck`: Seconds since last check (TimeInterval)
- Result clamped to 0-100 range

**Implementation:**
```swift
let timeInterval = max(timeSinceLastCheck, 1) // Prevent division by zero
let rawIndex = (checkFrequency * volatility) / timeInterval
return min(max(rawIndex, 0), 100) // Clamp to 0-100
```

### 2. Check Frequency Calculation

**Formula:**
```
checkFrequency = behaviorCount / timeWindow (hours)
```

**For All Behaviors:**
```
checkFrequency = count(behaviors within N hours) / N hours
Default: N = 24 hours
```

**For Specific Asset:**
```
checkFrequency = count(behaviors for asset within N days) / N days
Default: N = 7 days
```

**Implementation:**
```swift
let cutoffDate = Date().addingTimeInterval(-withinHours * 3600)
let recentBehaviors = behaviors.filter { $0.timestamp >= cutoffDate }
return Double(recentBehaviors.count) / withinHours
```

### 3. Average Volatility Calculation

**Formula:**
```
averageVolatility = Σ(volatility_i) / count(behaviors)
```

**Implementation:**
```swift
let cutoffDate = Date().addingTimeInterval(-withinHours * 3600)
let recentBehaviors = behaviors.filter { $0.timestamp >= cutoffDate }
guard !recentBehaviors.isEmpty else { return 0 }
let sum = recentBehaviors.reduce(0.0) { $0 + $1.volatility }
return sum / Double(recentBehaviors.count)
```

### 4. Emotional Risk Score

**Formula:**
```
emotionalRisk = (normalizedFrequency × 0.4) + (normalizedVolatility × 0.4) + (normalizedMoodCorrelation × 0.2)
Range: 0-100 (clamped)
```

**Normalization Steps:**
```
normalizedFrequency = min(checkFrequency / 20.0, 1.0) × 100
  (Assumes max 20 checks per day is high)

normalizedVolatility = min(volatility / 50.0, 1.0) × 100
  (Assumes max 50% volatility is high)

normalizedMoodCorrelation = (1.0 - moodCorrelation) × 50
  (Converts -1..1 to 0..100, where negative correlation increases risk)
```

**Implementation:**
```swift
let normalizedFrequency = min(checkFrequency / 20.0, 1.0) * 100
let normalizedVolatility = min(volatility / 50.0, 1.0) * 100
let normalizedMoodCorrelation = (1.0 - moodCorrelation) * 50
let rawRisk = (normalizedFrequency * 0.4) + (normalizedVolatility * 0.4) + (normalizedMoodCorrelation * 0.2)
return min(max(rawRisk, 0), 100)
```

**Weights:**
- Check Frequency: 40%
- Volatility: 40%
- Mood Correlation: 20%

### 5. Mood Correlation Calculation

**Formula:**
```
correlation = (avgMoodDuringHighVol - globalAvgMood) / 3.0
Range: -1 to 1 (clamped)
```

**Steps:**
1. Find high volatility periods for asset (volatility ≥ threshold, default 10%)
2. Get mood entries within ±30 minutes of high volatility events
3. Calculate average mood during high volatility periods
4. Calculate global average mood from all entries
5. Compute difference and normalize

**Implementation:**
```swift
// Find high volatility behaviors
let highVolatilityBehaviors = behaviors.filter { 
    $0.assetId == symbol && $0.volatility >= volatilityThreshold 
}

// Get moods within 1 hour window of high volatility events
var moodsDuringHighVol: [Int] = []
for behavior in highVolatilityBehaviors {
    let timeWindow = behavior.timestamp.addingTimeInterval(-1800)...behavior.timestamp.addingTimeInterval(1800)
    let relevantMoods = moodEntries.filter { timeWindow.contains($0.timestamp) }
    moodsDuringHighVol.append(contentsOf: relevantMoods.map { $0.mood.value })
}

// Calculate averages
let avgMoodDuringHighVol = moodsDuringHighVol.isEmpty ? 3.0 : 
    Double(moodsDuringHighVol.reduce(0, +)) / Double(moodsDuringHighVol.count)
let globalAvgMood = moodEntries.isEmpty ? 3.0 :
    Double(moodEntries.map { $0.mood.value }.reduce(0, +)) / Double(moodEntries.count)

// Correlation: negative means mood drops during high volatility (bad)
let correlation = avgMoodDuringHighVol - globalAvgMood
return max(-1.0, min(1.0, correlation / 3.0))
```

**Interpretation:**
- **Positive (>0):** Mood stays stable or improves during volatility (good)
- **Negative (<0):** Mood drops during volatility (bad, increases risk)
- **Zero:** No correlation detected

### 6. FOMO Exposure Score

**Formula:**
```
fomoExposure = assetWeight × emotionalRiskScore
Range: 0-100 (clamped)
```

**Implementation:**
```swift
let exposure = assetWeight * emotionalRiskScore
return min(max(exposure, 0), 100)
```

### 7. Portfolio-Weighted FOMO Index

**Formula:**
```
portfolioFOMO = Σ(assetWeight_i × assetFOMOScore_i)
Where: assetWeight_i = assetValue_i / totalNetWorth
Range: 0-100 (clamped)
```

**Steps:**
1. For each asset, calculate:
   - Asset value (amount × currentPrice)
   - Asset weight (value / totalNetWorth)
   - Emotional risk score
   - FOMO exposure score (weight × emotionalRisk)
2. Sum all weighted FOMO scores
3. Clamp to 0-100

**Implementation:**
```swift
let weightedSum = assets.reduce(0.0) { sum, asset in
    let weight = asset.value / totalNetWorth
    return sum + (weight * asset.fomoScore)
}
return min(max(weightedSum, 0), 100)
```

### 8. Asset Weight Calculation

**Formula:**
```
assetWeight = assetValue / totalNetWorth
Range: 0-1 (percentage of portfolio)
```

**Implementation:**
```swift
guard totalNetWorth > 0 else { return 0 }
return assetValue / totalNetWorth
```

### 9. Portfolio Value Calculations

**Current Value:**
```
currentValue = amount × currentPrice
```

**Cost Basis:**
```
costBasis = amount × averageBuyPrice
(Returns 0 if buyPrice not set)
```

**Profit/Loss (Amount):**
```
profitLoss = currentValue - costBasis
```

**Profit/Loss (Percentage):**
```
profitLossPercentage = (profitLoss / costBasis) × 100
(Returns 0 if costBasis is 0)
```

### 10. Volatility Calculation

**From Price Data:**
```
volatility = ((high - low) / high) × 100
```

**Implementation:**
```swift
let high = quote.h ?? currentPrice
let low = quote.l ?? currentPrice
let volatility = high > 0 ? ((high - low) / high) * 100 : 0
```

### 11. Time Since Last Check

**Formula:**
```
timeSinceLastCheck = currentTime - lastCheckTimestamp
Default: 3600 seconds (1 hour) if never checked
```

**Implementation:**
```swift
guard let lastCheck = lastCheckDate else { return 3600 }
return Date().timeIntervalSince(lastCheck)
```

### 12. Net Worth Snapshot Logic

**Should Save Snapshot:**
```
shouldSave = !isDateInToday(lastSnapshotDate)
(Saves once per day maximum)
```

**Snapshot Value:**
```
netWorth = Σ(asset.currentValue for all assets)
```

---

## 🗄️ Complete Data Schemas

### CoreData Entity Schemas

#### 1. MoodEntryEntity
```swift
MoodEntryEntity {
    id: UUID?                    // Unique identifier
    mood: String?                // Emoji mood (e.g., "😊", "😐", "😢")
    timestamp: Date?             // When mood was logged
    notes: String?                // Optional user notes
    marketVolatility: Double     // Market volatility at time (default: 0.0)
}
```

**Relationships:** None

**Constraints:**
- `id` is optional but should be set
- `mood` should be valid emoji string
- `timestamp` defaults to current date if nil

#### 2. UserBehaviorEntity
```swift
UserBehaviorEntity {
    id: UUID?                    // Unique identifier
    type: String?                // Behavior type: "marketViewOpened", "assetTapped", "priceCheck"
    timestamp: Date?             // When behavior occurred
    assetId: String?              // Related asset symbol (optional)
    volatility: Double            // Market volatility at time (default: 0.0)
    fomoIndex: Double            // FOMO index at time (optional, default: 0.0)
}
```

**Relationships:** None

**Behavior Types:**
- `"marketViewOpened"`: User opened Markets page
- `"assetTapped"`: User tapped on an asset
- `"priceCheck"`: User checked price (explicit action)

#### 3. PortfolioEntryEntity
```swift
PortfolioEntryEntity {
    id: UUID?                    // Unique identifier
    symbol: String?              // Asset symbol (e.g., "BTC", "AAPL")
    amount: Double               // Quantity held (default: 0.0)
    averageBuyPrice: Double      // Average purchase price (default: 0.0, -1 = not set)
    notes: String?                // Optional notes
    timestampAdded: Date?        // When added to portfolio
}
```

**Relationships:** None

**Special Values:**
- `averageBuyPrice = -1`: Sentinel value indicating price not set
- `averageBuyPrice > 0`: Valid buy price

#### 4. NetWorthEntryEntity
```swift
NetWorthEntryEntity {
    id: UUID?                    // Unique identifier
    timestamp: Date?              // Snapshot time
    value: Double                 // Net worth value (default: 0.0)
}
```

**Relationships:** None

**Usage:**
- One entry per day (maximum)
- Used for historical net worth tracking
- Powers the net worth trend chart

### Data Model Schemas

#### PortfolioAsset
```swift
struct PortfolioAsset {
    let id: UUID
    let symbol: String
    var amount: Double
    var averageBuyPrice: Double?
    var notes: String?
    let timestampAdded: Date
    var currentPrice: Double?    // Fetched from API
    
    // Computed properties:
    var currentValue: Double      // amount × currentPrice
    var costBasis: Double         // amount × averageBuyPrice
    var profitLoss: Double        // currentValue - costBasis
    var profitLossPercentage: Double  // (profitLoss / costBasis) × 100
    var allocation: Double        // Percentage of portfolio (calculated externally)
}
```

#### Asset
```swift
struct Asset {
    let id: String
    let symbol: String
    let name: String
    let type: AssetType           // .crypto or .stock
    let currentPrice: Double?
    let priceChange24h: Double?
    let priceChangePercentage24h: Double?
    let volatility: Double
    let lastUpdated: Date?
}
```

#### MoodEntryData
```swift
struct MoodEntryData {
    let id: UUID
    let mood: Mood                // Enum: .happy, .neutral, .sad, etc.
    let timestamp: Date
    let notes: String?
    let marketVolatility: Double?
}
```

#### UserBehaviorData
```swift
struct UserBehaviorData {
    let id: UUID
    let type: BehaviorType        // Enum: .marketViewOpened, .assetTapped, .priceCheck
    let timestamp: Date
    let assetId: String?
    let volatility: Double
    let fomoIndex: Double?
}
```

#### PortfolioAnalytics
```swift
struct PortfolioAnalytics {
    let symbol: String
    let checkFrequency: Double    // Checks per day
    let volatility: Double       // Average volatility
    let moodCorrelation: Double   // -1 to 1
    let emotionalRiskScore: Double  // 0-100
    let fomoExposureScore: Double    // 0-100
    let emotionalRiskLevel: EmotionalRiskLevel  // .low, .moderate, .high
}
```

#### NetWorthChartData
```swift
struct NetWorthChartData {
    let id: UUID
    let date: Date
    let value: Double
}
```

---

## 🔢 Algorithm Details

### FOMO Level Classification

**Algorithm:**
```
if index < 30:
    level = "Low"
    color = "green" (or blue in UI)
else if index < 60:
    level = "Moderate"
    color = "yellow" (or gray in UI)
else:
    level = "High"
    color = "red" (or blue in UI)
```

### Emotional Risk Level Classification

**Algorithm:**
```
if score < 33:
    level = .low
else if score < 66:
    level = .moderate
else:
    level = .high
```

### Data Filtering Algorithms

**Net Worth Chart Filtering:**
```
filteredData = data.filter { $0.date >= startDate }
                 .sorted { $0.date < $1.date }
                 .removeDuplicates(by: day)
```

**Mood Trend Filtering:**
```
filteredData = moodEntries.sorted { $0.timestamp < $1.timestamp }
```

**Behavior Filtering:**
```
recentBehaviors = behaviors.filter { 
    $0.timestamp >= cutoffDate && 
    ($0.assetId == symbol || symbol == nil)
}
```

### Sorting Algorithms

**Asset Sorting:**
```
sorted = assets.sorted { asset1, asset2 in
    switch sortOption {
    case .alphabet:
        comparison = asset1.symbol < asset2.symbol
    case .price:
        comparison = asset1.currentPrice < asset2.currentPrice
    case .priceChange:
        comparison = asset1.priceChangePercentage24h < asset2.priceChangePercentage24h
    }
    return sortDirection.isAscending ? comparison : !comparison
}
```

### Caching Algorithms

**Symbol Name Cache:**
```
Cache Structure: [String: String]  // [SYMBOL: NAME]
Storage: UserDefaults (JSON encoded)
Preload: On first stock fetch, loads all US stock symbols
```

**Logo Cache (when implemented):**
```
Cache Structure: [String: UIImage]  // [SYMBOL_TYPE: IMAGE]
Storage: In-memory (LogoCache.shared)
Key Format: "{type}_{SYMBOL}"  // e.g., "crypto_BTC", "stock_AAPL"
```

---

## 📊 Calculation Flow Diagrams

### Portfolio FOMO Index Calculation Flow

```
1. Load Portfolio Assets
   ↓
2. For Each Asset:
   a. Calculate checkFrequency (behaviors for asset / days)
   b. Fetch/calculate volatility
   c. Calculate moodCorrelation
   d. Calculate emotionalRisk (weighted formula)
   e. Calculate assetWeight (value / totalNetWorth)
   f. Calculate fomoExposure (weight × emotionalRisk)
   ↓
3. Calculate Portfolio FOMO:
   portfolioFOMO = Σ(assetWeight_i × fomoExposure_i)
   ↓
4. Clamp to 0-100
```

### Basic FOMO Index Calculation Flow

```
1. Get Recent Behaviors (last 24 hours)
   ↓
2. Calculate checkFrequency = count(behaviors) / 24
   ↓
3. Calculate averageVolatility = avg(behavior.volatility)
   ↓
4. Get timeSinceLastCheck = now - lastCheckDate
   ↓
5. Calculate FOMO Index:
   fomoIndex = (checkFrequency × volatility) / timeSinceLastCheck
   ↓
6. Clamp to 0-100
```

### Emotional Risk Calculation Flow

```
1. Get Asset-Specific Behaviors (last 7 days)
   ↓
2. Calculate checkFrequency = count(behaviors) / 7 days
   ↓
3. Normalize checkFrequency (max 20/day = 100)
   ↓
4. Get/Calculate volatility
   ↓
5. Normalize volatility (max 50% = 100)
   ↓
6. Calculate moodCorrelation:
   a. Find high volatility periods
   b. Get moods within ±30min
   c. Calculate avgMoodDuringHighVol
   d. Calculate globalAvgMood
   e. correlation = (avgMoodDuringHighVol - globalAvgMood) / 3.0
   ↓
7. Normalize moodCorrelation: (1.0 - correlation) × 50
   ↓
8. Calculate emotionalRisk:
   risk = (normalizedFrequency × 0.4) + 
          (normalizedVolatility × 0.4) + 
          (normalizedMoodCorrelation × 0.2)
   ↓
9. Clamp to 0-100
```

---

This project summary represents the current state of FOMONITOR as of November 2025. The architecture is designed for maintainability, testability, and user privacy.

---

## 🔄 Data Flow & State Management

### Dashboard Flow
1. **View Appears** → `DashboardViewModel.startAutoUpdate()`
2. **Timer (60s)** → Updates FOMO Index automatically
3. **FOMO Calculation:**
   - If portfolio exists → Portfolio-weighted FOMO
   - Else → Basic FOMO from behavior data
4. **UI Updates** → Reactive via `@Published` properties

### Market Data Flow
1. **View Appears** → `MarketViewModel.startAutoRefresh()`
2. **Initial Load** → Batch fetch all prices (crypto + stocks)
3. **Timer (60s)** → Auto-refresh prices in background
4. **Pull-to-Refresh** → Manual refresh via swipe down
5. **Non-blocking** → UI shows immediately, prices update as they arrive

### Portfolio Flow
1. **Load Portfolio** → Fetch from CoreData
2. **Fetch Prices** → Update current prices for holdings
3. **Calculate Analytics** → P/L, allocation, emotional risk
4. **Update Net Worth** → Track portfolio value over time

### Mood Tracking Flow
1. **User Logs Mood** → Save to CoreData
2. **Display Trend** → Chart shows all mood entries
3. **Correlate with Behavior** → Link mood to market activity

---

## 🔌 API Integration

### Primary: Finnhub API
- **Endpoint:** `https://finnhub.io/api/v1`
- **Rate Limit:** 60 calls/minute (free tier)
- **Features:**
  - Stock quotes (`/quote?symbol={SYMBOL}`)
  - Crypto quotes (via exchange format: `BINANCE:BTCUSDT`)
  - Batch fetching with parallel requests
  - Symbol name caching

### Fallback Services
- **CoinGecko:** Cryptocurrency prices (backup)
- **Yahoo Finance:** Stock prices (backup)

### API Usage Strategy
- **Batch Operations:** Fetch all prices in single parallel operation
- **Caching:** Symbol names cached in UserDefaults
- **Error Handling:** Graceful fallback, non-blocking UI
- **Rate Limiting:** Throttling and batch delays

---

## 🎨 UI Design Principles

### Color Palette
- **Neutral Colors:** Calm blues, grays (no red/green triggers)
- **Reflective Tone:** Supportive, non-judgmental
- **Minimal Animation:** Focus on clarity

### Typography
- **Font:** SF Pro (system font)
- **Weight:** Medium for headings, regular for body
- **Hierarchy:** Clear visual hierarchy with spacing

### Components
- **Cards:** Rounded corners (16-20px), subtle shadows
- **Charts:** Explanatory, not competitive
- **Icons:** SF Symbols throughout
- **Spacing:** Generous padding (16-24px)

---

## ⚡ Key Features

### 1. Dashboard
- **FOMO Index Display:** Large circular indicator with insights
- **Activity Stats:** Checks today, volatility, last check time
- **Cooldown Mode:** 30-minute break feature
- **Auto-update:** FOMO Index refreshes every minute

### 2. Portfolio
- **Net Worth Tracking:** Current value, P/L, portfolio FOMO
- **Net Worth Chart:** Historical trend with time period selector
- **Holdings List:** All assets with edit/delete options
- **Allocation Chart:** Pie chart of portfolio distribution
- **Top Movers:** Assets with notable price movements

### 3. Markets
- **Crypto & Stocks:** Segmented view
- **Smart Refresh:** Only loads on first open, then auto-refreshes every minute while visible
- **Pull-to-Refresh:** Swipe down to manually update
- **Non-blocking:** UI displays immediately, prices update in background
- **Sorting:** By price, alphabet, price change
- **Asset Details:** Tap to view charts and details
- **Asset Search:** Search with debouncing (300ms) for adding holdings

### 4. Emotions
- **Mood Logging:** Emoji-based mood input with swipeable picker
- **Mood Logger UI:** 
  - Large emoji display with swipeable TabView
  - Custom page indicator dots (centered between text and emoji selector)
  - Quick selection buttons with visual feedback
  - Equal spacing for balanced layout
- **Mood Trend Chart:** Visualizes all mood entries over time (line + area chart)
- **Recent Entries:** List with edit/delete
- **7-Day Average:** Weekly mood summary

### 5. Notifications
- **High Volatility Alerts:** When market volatility is high
- **Frequent Checking Warnings:** 10+ checks per day
- **Cooldown Reminders:** Break mode notifications
- **Permission Handling:** Requests on first launch

---

## 🔄 Auto-Update Mechanisms

### Dashboard FOMO Index
- **Interval:** 60 seconds
- **Method:** Timer-based automatic updates
- **Lifecycle:** Starts on view appear, stops on disappear

### Market Prices
- **Interval:** 60 seconds (only while view is visible)
- **Method:** Timer-based background refresh
- **Behavior:** 
  - Loads only on first open (if assets empty)
  - Does NOT reload when switching tabs
  - Auto-refreshes every minute while visible
  - Stops timer when view disappears
- **Non-blocking:** UI displays immediately, prices update in background
- **Manual:** Pull-to-refresh always available

---

## 📊 Data Visualization

### Charts Used
1. **FOMO Indicator:** Circular progress indicator (0-100)
2. **Net Worth Chart:** Line + Area chart with time periods
   - Handles single data point (shows as point marker)
   - Removes duplicate entries (groups by day)
   - Dynamic Y-axis range with padding
   - Proper edge case handling (all same values, empty data)
3. **Mood Trend Chart:** Line + Area chart with all entries (not just 7 days)
4. **Allocation Pie Chart:** Portfolio distribution
5. **Price Charts:** Asset price history (in detail views)

### Chart Features
- **Time Periods:** 1H, 1D, 1M, 6M, YTD, 1Y, 5Y, All
- **Dynamic Axes:** Adapts to selected time period
- **Smooth Interpolation:** CatmullRom curves
- **Neutral Colors:** Blue/gray palette

---

## 🔐 Data Persistence

### CoreData Entities
- Mood entries (persistent mood history)
- User behaviors (tracking patterns)
- Portfolio entries (holdings)
- Net worth snapshots (historical values)

### UserDefaults
- Last check time
- Checks today count
- Cooldown mode state
- Symbol name cache (Finnhub)

### Privacy
- **All data local:** No external APIs for user data
- **On-device only:** CoreData stays on device
- **No tracking:** Behavioral data never leaves device

---

## 🎯 User Interactions

### Portfolio Management
- **Add Asset:** Search and add holdings
- **Edit Asset:** Modify amount, buy price, notes
- **Delete Asset:** Remove from portfolio
- **View Details:** See asset analytics and charts

### Mood Tracking
- **Log Mood:** Quick emoji-based entry
- **Add Notes:** Optional context
- **Edit Entry:** Modify existing entries
- **Delete Entry:** Remove mood logs
- **View Trends:** See mood patterns over time

### Market Browsing
- **View Prices:** Real-time crypto and stock prices
- **Sort Assets:** By various criteria
- **Refresh:** Pull down or auto-refresh
- **View Details:** Tap for detailed charts

---

## 🧪 Testing & Quality

### Architecture Benefits
- **MVVM:** Easy to test business logic
- **Dependency Injection:** Services are testable
- **Separation of Concerns:** Clear boundaries

### Error Handling
- **Graceful Degradation:** UI never blocks
- **Error Messages:** User-friendly feedback
- **Fallback Strategies:** Multiple API sources

---

## 🚀 Performance Optimizations

1. **Batch API Calls:** Fetch all prices in parallel
2. **Caching:** Symbol names, logos (when implemented)
3. **Lazy Loading:** Data loads as needed
4. **Non-blocking UI:** All network calls are async
5. **Efficient CoreData:** Proper fetch requests with predicates

---

## 📱 App Flow

1. **Launch** → SplashScreenView (2 seconds)
2. **Main App** → ContentView (TabView)
   - **Dashboard Tab:** FOMO Index, stats, cooldown
   - **Portfolio Tab:** Holdings, net worth, charts
   - **Markets Tab:** Crypto/stocks, prices
   - **Emotions Tab:** Mood logging, trends
3. **Auto-updates:** Background timers keep data fresh
4. **Notifications:** Gentle behavioral feedback

---

## 🔮 Future Enhancements (Not Implemented)

- Cloud sync (with privacy controls)
- Expanded analytics per asset class
- Behavioral experiments
- Anonymized research export
- Android/web versions

---

## 📝 Technical Notes

### Concurrency
- **@MainActor:** All ViewModels are main actor isolated
- **Async/Await:** Modern concurrency for API calls
- **Timer Safety:** Non-isolated timers with proper cleanup

### Swift Charts
- **Axis Formatting:** Dynamic based on time period
- **Data Filtering:** Efficient date-based filtering
- **Visual Style:** Neutral, explanatory charts

### CoreData
- **Code Generation:** Class-based entities
- **Thread Safety:** Proper context usage
- **Migration:** Ready for future schema changes

### Notifications
- **Foreground Support:** NotificationDelegate handles notifications when app is open
- **Permission Handling:** Async permission requests with status checking
- **Error Handling:** Comprehensive logging and error messages
- **Test Support:** Built-in test notification functionality
- **UI Feedback:** Permission status display in settings

---

## 🎨 Design System

### Colors
- **Primary:** Blue (calm, neutral)
- **Secondary:** Gray (supportive)
- **Background:** System colors (supports dark mode)
- **No Red/Green:** Avoids emotional triggers

### Spacing
- **Card Padding:** 16-24px
- **Section Spacing:** 20-24px
- **Component Spacing:** 12-16px

### Typography
- **Headlines:** .headline, .title3
- **Body:** .subheadline, .caption
- **Weights:** Medium for emphasis, regular for body

---

## ✅ Implementation Status

### Completed Features
- ✅ FOMO Index calculation (basic + portfolio-weighted)
- ✅ Market data integration (Finnhub primary)
- ✅ Portfolio tracking (CRUD operations - Add, Edit, Delete)
- ✅ Mood logging with CoreData
- ✅ Behavior tracking
- ✅ Swift Charts integration
- ✅ Local notifications with foreground support
- ✅ Cooldown mode
- ✅ Auto-refresh mechanisms (Dashboard every minute, Markets every minute while visible)
- ✅ Edit/Delete holdings (via menu button on portfolio assets)
- ✅ Mood trend visualization (all entries, not just 7 days)
- ✅ Net worth tracking with fixed chart rendering
- ✅ Modern, calm UI design
- ✅ Smart market refresh (only on first open, not on tab switch)
- ✅ Asset search with debouncing and improved dropdown
- ✅ Net worth chart fixes (handles single point, duplicates, edge cases)
- ✅ MoodLogger UI improvements (proper spacing, centered dots, custom page indicators)
- ✅ Notification system with delegate for foreground notifications
- ✅ Permission handling and UI feedback for notifications

### Current Limitations
- Logo implementation removed (for later)
- Some API services not actively used (CoinGecko, Yahoo Finance as fallback)
- Free tier API limits (60 calls/minute for Finnhub)

---

## 🔧 Configuration

### API Keys Required
- **Finnhub:** Free tier available at finnhub.io
- **Token:** Replace `YOUR_FINNHUB_API_KEY_HERE` in `FinnhubService.swift` with your API key

### Build Requirements
- **iOS:** 16.0+
- **Xcode:** Latest version
- **Swift:** 5.9+
- **Frameworks:** SwiftUI, CoreData, Charts, Combine

---

## 📚 Key Algorithms

### FOMO Index
```swift
FOMO Index = (checkFrequency × volatility) / max(timeSinceLastCheck, 1)
Clamped: min(max(result, 0), 100)
```

### Portfolio FOMO
```swift
For each asset:
  emotionalRisk = calculateEmotionalRisk(...)
  fomoScore = assetWeight × emotionalRisk
Portfolio FOMO = weighted average of all fomoScores
```

### Check Frequency
```swift
checkFrequency = behaviorCount / timeWindow (hours)
```

---

## 🎯 User Experience Highlights

1. **Instant Display:** UI shows immediately, data loads in background
2. **Non-blocking:** Never waits for API calls
3. **Reflective:** Supportive messaging, not judgmental
4. **Calm:** Neutral colors, minimal animation
5. **Intuitive:** Clear navigation, familiar patterns

---

## 📊 Statistics & Metrics Tracked

- Check frequency (per asset, per day)
- Market volatility correlation
- Mood patterns and trends
- Portfolio performance (P/L, allocation)
- Net worth history
- Emotional risk scores
- FOMO exposure per asset

---

---

## 🔧 Complete Methods Reference

### ViewModels

#### DashboardViewModel
- `updateStats(context: NSManagedObjectContext)` - Updates FOMO Index and dashboard statistics
- `calculateOriginalFOMOIndex()` - Calculates FOMO Index from behavior data (private)
- `enableCooldownMode()` - Activates 30-minute cooldown period
- `disableCooldownMode()` - Deactivates cooldown mode
- `startAutoUpdate(context: NSManagedObjectContext)` - Starts timer for automatic FOMO Index updates (every 60s)
- `stopAutoUpdate()` - Stops automatic update timer

#### PortfolioViewModel
- `loadPortfolio(context: NSManagedObjectContext) async` - Loads portfolio assets, prices, analytics, and net worth
- `updatePrices(context: NSManagedObjectContext) async` - Fetches current prices for all portfolio assets (private)
- `updateAnalytics(context: NSManagedObjectContext) async` - Calculates emotional risk and analytics (private)
- `fetchPrice(for symbol: String) async throws -> Double?` - Fetches price for a single asset (private)
- `calculateVolatility(for symbol: String) -> Double` - Calculates asset volatility (private)
- `calculateSummary()` - Calculates portfolio summary (total value, P/L, FOMO) (private)
- `refresh(context: NSManagedObjectContext) async` - Refreshes portfolio data
- `deleteAsset(_ asset: PortfolioAsset, context: NSManagedObjectContext)` - Deletes asset from portfolio
- `getTopMovers() -> [PortfolioAsset]` - Returns assets with notable price movements

#### PortfolioDetailViewModel
- `loadAnalytics(context: NSManagedObjectContext) async` - Loads detailed analytics for a specific asset
- `calculateVolatility(for symbol: String) -> Double` - Calculates volatility for asset (private)
- `generatePriceHistory()` - Generates mock price history for chart (private)
- `generateBehaviorHistory(behaviors: [UserBehaviorData])` - Generates behavior timeline (private)

#### MarketViewModel
- `loadAssets(context: NSManagedObjectContext, forceRefresh: Bool = false)` - Loads market prices (crypto + stocks)
- `loadAssetsAsync(context: NSManagedObjectContext, forceRefresh: Bool = false) async` - Async version for pull-to-refresh
- `selectAsset(_ asset: Asset, context: NSManagedObjectContext)` - Selects asset and tracks behavior
- `refreshAssets(context: NSManagedObjectContext)` - Manual refresh trigger
- `refreshAssetsAsync(context: NSManagedObjectContext) async` - Async refresh for pull-to-refresh
- `startAutoRefresh(context: NSManagedObjectContext)` - Starts timer for auto-refresh (every 60s)
- `stopAutoRefresh()` - Stops auto-refresh timer

#### EmotionsViewModel
- `load() async` - Loads mood entries from CoreData
- `add(mood: Mood, notes: String? = nil, marketVolatility: Double? = nil) async` - Adds new mood entry
- `update(entry: MoodEntryData) async` - Updates existing mood entry
- `delete(entry: MoodEntryData) async` - Deletes mood entry
- `sortEntries()` - Sorts entries by timestamp (private)
- `getMoodEntriesForLast7Days() -> [MoodEntryData]` - Returns entries from last 7 days
- `getAverageMoodForLast7Days() -> Double` - Calculates average mood value

#### AddAssetViewModel
- `searchAssets() async` - Searches for assets (crypto + stocks) with debouncing
- `searchCryptos() async -> [Asset]` - Searches cryptocurrencies (private)
- `searchStocks() async -> [Asset]` - Searches stocks (private)
- `searchPopularStocks() async -> [Asset]` - Searches in popular stocks list (private)
- `saveAsset(context: NSManagedObjectContext) throws` - Saves asset to portfolio
- `selectAsset(_ asset: Asset)` - Selects asset from search results

#### NotificationsViewModel
- `loadSettings()` - Loads notification settings from UserDefaults (private)
- `setupObservers()` - Sets up Combine observers for settings (private)
- `requestPermission() async` - Requests notification permission from user
- `checkPermission() async` - Checks current notification permission status
- `scheduleNotification(id: String, title: String, body: String) async` - Schedules a notification (private)
- `scheduleHighVolatilityNotification() async` - Schedules high volatility alert
- `scheduleFrequentCheckNotification(checkCount: Int) async` - Schedules frequent checking warning
- `scheduleCooldownReminder() async` - Schedules cooldown mode reminder
- `sendAllTestNotifications() async` - Sends test notifications for all types (with permission check)
- `resetToDefaults()` - Resets all notification settings to defaults

#### NotificationDelegate
- `userNotificationCenter(_:willPresent:withCompletionHandler:)` - Handles notifications when app is in foreground
- `userNotificationCenter(_:didReceive:withCompletionHandler:)` - Handles notification tap events

### Services

#### FinnhubService
- `preloadSymbolNames() async` - Preloads US stock symbol names into cache
- `loadCacheFromUserDefaults()` - Loads symbol cache from UserDefaults (private)
- `saveCacheToUserDefaults()` - Saves symbol cache to UserDefaults (private)
- `fetchStocks(symbols: [String]) async throws -> [Asset]` - Fetches multiple stocks in parallel
- `fetchStock(symbol: String) async throws -> Asset` - Fetches single stock by symbol
- `fetchCrypto(symbol: String) async throws -> Asset` - Fetches cryptocurrency price
- `fetchCryptoFromExchange(symbol: String, exchangeSymbol: String) async throws -> Asset` - Fetches from specific exchange (private)
- `fetchTopCryptos(limit: Int = 20) async throws -> [Asset]` - Fetches top cryptocurrencies
- `fetchPopularStocks() async throws -> [Asset]` - Fetches popular stocks list
- `fetchAllMarketPrices(cryptoLimit: Int = 15, stockLimit: Int = 20) async throws -> (cryptos: [Asset], stocks: [Asset])` - Batch fetch all market prices
- `fetchCryptoBatch(symbols: [String]) async throws -> [Asset]` - Internal batch crypto fetch (private)
- `fetchStockBatch(symbols: [String]) async throws -> [Asset]` - Internal batch stock fetch (private)

#### PortfolioStorageService
- `savePortfolioAsset(_ asset: PortfolioAsset, context: NSManagedObjectContext) throws` - Saves asset to CoreData
- `fetchPortfolioAssets(context: NSManagedObjectContext) -> [PortfolioAsset]` - Fetches all portfolio assets
- `deletePortfolioAsset(id: UUID, context: NSManagedObjectContext) throws` - Deletes asset by ID
- `updatePortfolioAsset(_ asset: PortfolioAsset, context: NSManagedObjectContext) throws` - Updates existing asset

#### NetWorthTrackingService
- `saveNetWorthSnapshot(value: Double, context: NSManagedObjectContext) throws` - Saves net worth snapshot
- `fetchNetWorthHistory(context: NSManagedObjectContext, limit: Int = 100) -> [PortfolioNetWorthSnapshot]` - Fetches net worth history
- `fetchNetWorthHistoryForChart(context: NSManagedObjectContext, days: Int = 30) -> [NetWorthChartData]` - Fetches data for chart
- `shouldSaveSnapshot() -> Bool` - Checks if snapshot should be saved (daily check)
- `getLatestNetWorth(context: NSManagedObjectContext) -> Double?` - Gets most recent net worth value

#### BehaviorTracker
- `recordMarketViewOpened(volatility: Double = 0, context: NSManagedObjectContext)` - Records market view opened
- `recordAssetTapped(assetId: String, volatility: Double, context: NSManagedObjectContext)` - Records asset tap
- `recordPriceCheck(assetId: String?, volatility: Double, context: NSManagedObjectContext)` - Records price check
- `saveBehavior(type: BehaviorType, assetId: String?, volatility: Double, context: NSManagedObjectContext)` - Saves behavior to CoreData (private)
- `getLastCheckDate() -> Date?` - Returns timestamp of last market check
- `getChecksToday() -> Int` - Returns number of checks today
- `getBehaviors(from context: NSManagedObjectContext, withinHours: Double = 24) -> [UserBehaviorData]` - Fetches behaviors within time window
- `enableCooldownMode(durationMinutes: Int = 30)` - Enables cooldown mode
- `disableCooldownMode()` - Disables cooldown mode
- `isCooldownModeActive() -> Bool` - Checks if cooldown is active
- `getCooldownTimeRemaining() -> TimeInterval?` - Returns remaining cooldown time

#### CoreDataMoodStore
- `fetchEntries(limit: Int = 100) async throws -> [MoodEntryData]` - Fetches mood entries
- `saveEntry(_ entry: MoodEntryData) async throws` - Saves new mood entry
- `updateEntry(_ entry: MoodEntryData) async throws` - Updates existing entry
- `deleteEntry(id: UUID) async throws` - Deletes entry by ID

#### CoinGeckoService
- `throttle() async` - Throttles API calls to respect rate limits (private)
- `fetchTopCryptos(limit: Int = 20) async throws -> [Asset]` - Fetches top cryptocurrencies (fallback)
- `fetchCrypto(id: String) async throws -> Asset` - Fetches specific crypto (fallback)

#### YahooFinanceService
- `fetchStocks(symbols: [String]) async throws -> [Asset]` - Fetches multiple stocks (fallback)
- `fetchStock(symbol: String) async throws -> Asset` - Fetches single stock (fallback)
- `fetchPopularStocks() async throws -> [Asset]` - Fetches popular stocks (fallback)

### Models (Static Calculators)

#### FOMOCalculator
- `calculateFOMOIndex(checkFrequency: Double, volatility: Double, timeSinceLastCheck: TimeInterval) -> Double` - Calculates FOMO Index (0-100)
- `calculateCheckFrequency(from behaviors: [UserBehaviorData], withinHours: Double = 24) -> Double` - Calculates check frequency
- `calculateAverageVolatility(from behaviors: [UserBehaviorData], withinHours: Double = 24) -> Double` - Calculates average volatility
- `timeSinceLastCheck(lastCheckDate: Date?) -> TimeInterval` - Calculates time since last check
- `fomoLevel(for index: Double) -> (level: String, color: String)` - Returns FOMO level description

#### FOMOExposureCalculator
- `calculateFOMOExposure(checkFrequency: Double, volatility: Double, moodCorrelation: Double) -> Double` - Calculates FOMO exposure score
- `calculatePortfolioFOMOIndex(assets: [(value: Double, fomoScore: Double)], totalNetWorth: Double) -> Double` - Calculates portfolio-weighted FOMO
- `calculateAssetWeight(assetValue: Double, totalNetWorth: Double) -> Double` - Calculates asset weight in portfolio

#### EmotionalRiskCalculator
- `calculateEmotionalRisk(checkFrequency: Double, volatility: Double, moodCorrelation: Double) -> Double` - Calculates emotional risk score
- `calculateCheckFrequency(behaviors: [UserBehaviorData], assetId: String?, withinHours: Double) -> Double` - Calculates check frequency for asset
- `calculateMoodCorrelation(moodEntries: [MoodEntryData], behaviors: [UserBehaviorData], assetId: String?) -> Double` - Calculates mood correlation

### View Components (Helper Methods)

#### NetWorthChart
- `formatValue(_ value: Double) -> String` - Formats currency value (K/M notation) (private)

#### PortfolioAssetRow
- `formatPrice(_ price: Double) -> String` - Formats price display (private)
- `formatAmount(_ amount: Double) -> String` - Formats amount display (private)
- `determineAssetType(symbol: String) -> AssetType` - Determines if asset is crypto or stock (private)

#### AssetRow
- `formatPrice(_ price: Double) -> String` - Formats price for display (private)

#### PortfolioView
- `formatCurrency(_ value: Double) -> String` - Formats currency values (private)
- `fomoColor(_ index: Double) -> Color` - Returns color based on FOMO level (private)

#### DashboardView
- `timeAgoString(from date: Date) -> String` - Formats relative time string (private)
- `formatTime(_ interval: TimeInterval) -> String` - Formats time interval (private)
- `checkNotifications()` - Checks and requests notification permissions (private)

#### AssetDetailView
- `formatPrice(_ price: Double) -> String` - Formats price display (private)
- `formatDate(_ date: Date) -> String` - Formats date display (private)
- `generatePriceHistory()` - Generates mock price history (private)

#### PortfolioDetailView
- `formatCurrency(_ value: Double) -> String` - Formats currency values (private)
- `formatAmount(_ amount: Double) -> String` - Formats amount display (private)

#### AllocationPieChart
- `colorForSymbol(_ symbol: String) -> Color` - Returns color for asset symbol (private)

#### EditAssetView
- `saveAsset()` - Saves edited asset to CoreData (private)

### Extensions

#### Array Extension (FinnhubService)
- `chunked(into size: Int) -> [[Element]]` - Splits array into chunks of specified size

#### MoodEntryEntity Extension
- `toDataModel() -> MoodEntryData?` - Converts CoreData entity to data model

### Error Types

#### MoodStoreError
- `== (lhs: MoodStoreError, rhs: MoodStoreError) -> Bool` - Equatable conformance

---

This project summary represents the current state of FOMONITOR as of November 2025. The architecture is designed for maintainability, testability, and user privacy.

