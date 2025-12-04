//
//  NetWorthChart.swift
//  FomonitorApp

import SwiftUI
import Charts

struct NetWorthChart: View {
    let data: [NetWorthChartData]
    @Binding var selectedPeriod: ChartTimePeriod
    
    var filteredData: [NetWorthChartData] {
        guard !data.isEmpty else { return [] }
        
        let filtered: [NetWorthChartData]
        if let startDate = selectedPeriod.startDate {
            filtered = data.filter { $0.date >= startDate }
        } else {
            filtered = data
        }
        
        // Sort by date and remove duplicates (keep latest for same date)
        let sorted = filtered.sorted { $0.date < $1.date }
        var unique: [NetWorthChartData] = []
        var seenDates: Set<Date> = []
        
        for item in sorted.reversed() {
            // Round to day to avoid duplicates from same day
            let day = Calendar.current.startOfDay(for: item.date)
            if !seenDates.contains(day) {
                unique.append(item)
                seenDates.insert(day)
            }
        }
        
        return unique.reversed().sorted { $0.date < $1.date }
    }
    
    private var yAxisRange: ClosedRange<Double>? {
        guard !filteredData.isEmpty else { return nil }
        let values = filteredData.map { $0.value }
        guard let minValue = values.min(), let maxValue = values.max() else { return nil }
        
        // Handle case where all values are the same
        if minValue == maxValue {
            let padding = Swift.max(1.0, minValue * 0.1) // At least $1 or 10% padding
            return (minValue - padding)...(maxValue + padding)
        }
        
        // Add some padding (10% on each side)
        let padding = (maxValue - minValue) * 0.1
        let minAxisValue = Swift.max(0, minValue - padding) // Don't go below 0
        return minAxisValue...(maxValue + padding)
    }
    
    var body: some View {
        if data.isEmpty {
            VStack(spacing: 12) {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.largeTitle)
                    .foregroundColor(.gray)
                Text("No net worth data yet")
                    .foregroundColor(.secondary)
                Text("Add assets to your portfolio to start tracking")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(height: 220)
        } else if filteredData.isEmpty {
            VStack(spacing: 12) {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.largeTitle)
                    .foregroundColor(.gray)
                Text("No data for selected period")
                    .foregroundColor(.secondary)
            }
            .frame(height: 220)
        } else if filteredData.count == 1 {
            // Single data point - show as a point
            VStack(spacing: 12) {
                Chart(filteredData) { point in
                    PointMark(
                        x: .value("Date", point.date),
                        y: .value("Value", point.value)
                    )
                    .foregroundStyle(Color.blue)
                    .symbolSize(100)
                }
                .frame(height: 180)
                .chartXAxis {
                    AxisMarks { value in
                        AxisGridLine()
                            .foregroundStyle(Color.secondary.opacity(0.2))
                        if let date = value.as(Date.self) {
                            AxisValueLabel(format: chartXAxisFormat)
                                .foregroundStyle(Color.secondary)
                        }
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading) { value in
                        AxisGridLine()
                            .foregroundStyle(Color.secondary.opacity(0.2))
                        AxisValueLabel {
                            if let doubleValue = value.as(Double.self) {
                                Text(formatValue(doubleValue))
                                    .foregroundStyle(Color.secondary)
                            }
                        }
                    }
                }
                .chartYScale(domain: yAxisRange ?? 0...100000)
                
                Text("Add more data points to see trends")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(height: 220)
        } else {
            // Multiple data points - show line and area chart
            Chart {
                ForEach(filteredData) { point in
                    AreaMark(
                        x: .value("Date", point.date),
                        y: .value("Value", point.value)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.blue.opacity(0.2), Color.blue.opacity(0.0)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .interpolationMethod(.catmullRom)
                    
                    LineMark(
                        x: .value("Date", point.date),
                        y: .value("Value", point.value)
                    )
                    .foregroundStyle(Color.blue.opacity(0.8))
                    .interpolationMethod(.catmullRom)
                    .lineStyle(StrokeStyle(lineWidth: 2.5))
                }
                
                // Only show points if we have few data points (for clarity)
                if filteredData.count <= 20 {
                    ForEach(filteredData) { point in
                        PointMark(
                            x: .value("Date", point.date),
                            y: .value("Value", point.value)
                        )
                        .foregroundStyle(Color.blue)
                        .symbolSize(60)
                    }
                }
            }
            .frame(height: 220)
            .chartXAxis {
                AxisMarks(values: chartXAxisStride) { value in
                    AxisGridLine()
                        .foregroundStyle(Color.secondary.opacity(0.2))
                    if let date = value.as(Date.self) {
                        AxisValueLabel(format: chartXAxisFormat)
                            .foregroundStyle(Color.secondary)
                    }
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading) { value in
                    AxisGridLine()
                        .foregroundStyle(Color.secondary.opacity(0.2))
                    AxisValueLabel {
                        if let doubleValue = value.as(Double.self) {
                            Text(formatValue(doubleValue))
                                .foregroundStyle(Color.secondary)
                        }
                    }
                }
            }
            .chartYScale(domain: yAxisRange ?? 0...100000)
        }
    }
    
    private func formatValue(_ value: Double) -> String {
        if value >= 1_000_000 {
            return String(format: "$%.1fM", value / 1_000_000)
        } else if value >= 1_000 {
            return String(format: "$%.1fK", value / 1_000)
        } else {
            return String(format: "$%.0f", value)
        }
    }
    
    private var chartXAxisStride: AxisMarkValues {
        switch selectedPeriod {
        case .oneHour:
            return .stride(by: .minute)
        case .oneDay:
            return .stride(by: .hour)
        case .oneMonth:
            return .stride(by: .day)
        case .sixMonths:
            return .stride(by: .weekOfYear)
        case .ytd, .oneYear:
            return .stride(by: .month)
        case .fiveYears, .allTime:
            return .stride(by: .year)
        }
    }
    
    private var chartXAxisFormat: Date.FormatStyle {
        switch selectedPeriod {
        case .oneHour:
            return .dateTime.hour().minute()
        case .oneDay:
            return .dateTime.hour()
        case .oneMonth:
            return .dateTime.month().day()
        case .sixMonths:
            return .dateTime.month().day()
        case .ytd, .oneYear:
            return .dateTime.month()
        case .fiveYears, .allTime:
            return .dateTime.year()
        }
    }
}

#Preview {
    NetWorthChart(
        data: [
            NetWorthChartData(date: Date().addingTimeInterval(-7 * 24 * 3600), value: 10000),
            NetWorthChartData(date: Date().addingTimeInterval(-6 * 24 * 3600), value: 10500),
            NetWorthChartData(date: Date().addingTimeInterval(-5 * 24 * 3600), value: 10200),
            NetWorthChartData(date: Date().addingTimeInterval(-4 * 24 * 3600), value: 10800),
            NetWorthChartData(date: Date().addingTimeInterval(-3 * 24 * 3600), value: 11000),
            NetWorthChartData(date: Date().addingTimeInterval(-2 * 24 * 3600), value: 11200),
            NetWorthChartData(date: Date().addingTimeInterval(-1 * 24 * 3600), value: 11500),
            NetWorthChartData(date: Date(), value: 12000)
        ],
        selectedPeriod: .constant(.oneMonth)
    )
    .padding()
}

