import Foundation

extension Int {
    /// gets Date by subtracting `n` hours from current time
    var hoursAgo: Date {
        return Calendar.current.date(byAdding: .hour, value: self * -1, to: .now) ?? .now.addingTimeInterval(self.hours * -1)
    }
    
    var hours: TimeInterval {
        Double(self) * 3600
    }
}
