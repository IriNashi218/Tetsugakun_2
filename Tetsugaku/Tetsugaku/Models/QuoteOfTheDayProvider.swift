import Foundation

//日付ごとに今日の名言
enum QuoteOfTheDayProvider {
    static func quote(for date: Date = Date(), calendar: Calendar = .current) -> QuoteOfTheDay {
        precondition(!QuoteSampleData.quotes.isEmpty, "今日の名言データが必要です")
        let startOfDay = calendar.startOfDay(for: date)
        let referenceDate = calendar.startOfDay(for: Date(timeIntervalSince1970: 0))
        let day = calendar.dateComponents([.day], from: referenceDate, to: startOfDay).day ?? 0
        let index = ((day % QuoteSampleData.quotes.count) + QuoteSampleData.quotes.count) % QuoteSampleData.quotes.count
        return QuoteSampleData.quotes[index]
    }
}
