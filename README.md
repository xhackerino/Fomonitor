# FOMONITOR

An iOS application designed to help investors understand how their emotions influence financial decisions. It combines portfolio tracking with behavioral insights to reduce impulsive actions driven by FOMO (Fear of Missing Out) and similar emotional biases.

## Features

- **FOMO Index Calculation**: Tracks emotional risk based on check frequency, market volatility, and mood correlation
- **Portfolio Tracking**: Monitor your holdings with profit/loss calculations and allocation charts
- **Market Data**: Real-time crypto and stock prices from Finnhub API
- **Mood Tracking**: Log your emotional state and correlate with market activity
- **Behavioral Analytics**: Insights into your investment behavior patterns
- **Net Worth Tracking**: Historical tracking of portfolio value

## Requirements

- iOS 16.0+
- Xcode (latest version)
- Swift 5.9+
- Finnhub API key (free tier available)

## Setup

1. Clone the repository
2. Open `FomonitorApp.xcodeproj` in Xcode
3. Replace `YOUR_FINNHUB_API_KEY_HERE` in `FomonitorApp/Services/FinnhubService.swift` with your Finnhub API key
   - Get a free API key at [finnhub.io](https://finnhub.io)
4. Build and run the project

## Architecture

- **Pattern**: MVVM (Model-View-ViewModel)
- **UI Framework**: SwiftUI
- **Persistence**: CoreData
- **Concurrency**: Async/Await, Combine
- **Charts**: Swift Charts

## Project Structure

```
FomonitorApp/
├── Models/              # Data models and business logic
├── ViewModels/          # State management
├── Views/               # SwiftUI views
├── Services/            # API services and data persistence
└── CoreData/            # CoreData configuration
```

## API Services

- **Primary**: Finnhub (stock and crypto prices)
- **Fallback**: CoinGecko (crypto), Yahoo Finance (stocks)

## Privacy

All user data (mood entries, behaviors, portfolio) is stored locally on-device using CoreData. No user data is sent to external APIs.

## License

See LICENSE file for details.

