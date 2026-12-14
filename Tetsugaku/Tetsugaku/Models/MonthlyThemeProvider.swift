import Foundation

//今月のテーマ
enum MonthlyThemeProvider {
    static func theme(for ageMode: AgeMode, date: Date = Date(), defaults: UserDefaults = .standard) -> PhilosophyTheme {
        let candidates = SampleData.themes.filter { $0.ageMode == ageMode }
        guard !candidates.isEmpty else { return SampleData.todayTheme(for: ageMode) }
        
        let monthKey = monthKey(for: date)
        let suffix = ageMode.rawValue
        let monthDefaultsKey = "monthlyThemeMonthKey.\(suffix)"
        let idDefaultsKey = "monthlyThemeId.\(suffix)"
        
        if defaults.string(forKey: monthDefaultsKey) == monthKey,
           let savedID = defaults.string(forKey: idDefaultsKey),
           let theme = candidates.first(where: { $0.id.uuidString == savedID }) {
            return theme
        }
        
        //年月からテーマ
        let calendar = Calendar(identifier: .gregorian)
        let components = calendar.dateComponents([.year, .month], from: date)
        let serialMonth = (components.year ?? 0) * 12 + (components.month ?? 1) - 1
        let theme = candidates[abs(serialMonth) % candidates.count]
        defaults.set(monthKey, forKey: monthDefaultsKey)
        defaults.set(theme.id.uuidString, forKey: idDefaultsKey)
        return theme
    }
    
    //データ月ごと
    static func monthKey(for date: Date = Date()) -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = .current
        formatter.dateFormat = "yyyy-MM"
        return formatter.string(from: date)
    }
    
    //過去のテーマ
    static func theme(for ageMode: AgeMode, monthKey: String) -> PhilosophyTheme? {
        let candidates = SampleData.themes.filter { $0.ageMode == ageMode }
        guard !candidates.isEmpty else { return nil }
        let parts = monthKey.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 2 else { return nil }
        let serialMonth = parts[0] * 12 + parts[1] - 1
        return candidates[abs(serialMonth) % candidates.count]
    }
    
    static func displayMonth(_ monthKey: String, preschool: Bool = false) -> String {
        let parts = monthKey.split(separator: "-")
        guard parts.count == 2 else { return monthKey }
        if preschool { return "\(parts[0])ねん \(Int(parts[1]) ?? 0)がつ" }
        return "\(parts[0])年\(Int(parts[1]) ?? 0)月"
    }
}
