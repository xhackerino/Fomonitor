# FOMONITOR

An iOS app that helps investors notice when emotions drive their decisions. I designed and built it as my bachelor's thesis in Industrial Information Technology at LAB University of Applied Sciences (2025, grade 5/5).

<p>
  <img src="docs/images/dashboard.png" width="300" alt="Dashboard with the FOMO Index">
  <img src="docs/images/emotions.png" width="300" alt="Mood trend for the past week">
</p>

## What it does

- **FOMO Index:** a score from 0 to 100, based on how often you check an asset, its volatility, your mood and its share of the portfolio
- **Mood log:** entries with notes and a trend chart
- **Portfolio:** holdings, profit and loss, allocation and net worth over time
- **Market data:** stock and crypto prices from Finnhub, with CoinGecko and Yahoo Finance as fallbacks

## How it is built

Swift, SwiftUI, Swift Charts, Core Data, async/await and MVVM.

```
FomonitorApp/
├── Models/       data types and the risk calculations
├── ViewModels/   screen state
├── Views/        SwiftUI screens and components
├── Services/     price APIs, storage and behaviour tracking
└── CoreData/     persistence setup
FomonitorAppTests/  unit tests for the mood store
```

The formulas and the data model are described in [docs/design.md](docs/design.md). A good place to start reading the code is [EmotionalRiskCalculator.swift](FomonitorApp/Models/EmotionalRiskCalculator.swift).

## Run it

You need Xcode 26.1 or later. The app targets iOS 26.1.

1. Open `FomonitorApp.xcodeproj`.
2. Put a free [Finnhub](https://finnhub.io) API key into `FomonitorApp/Services/FinnhubService.swift`.
3. Choose a simulator and press Run, or press Cmd+U to run the tests.

## Privacy

Moods, behaviour and holdings are stored on the device. The price services only receive the symbols the app asks about.

## Licence

© 2025 Ilia Rakin. The code is published for reading; please ask before reusing it.
