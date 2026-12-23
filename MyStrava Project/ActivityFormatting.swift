import Foundation

enum ActivityFormatting {
    private static let seoul = TimeZone(identifier: "Asia/Seoul") ?? .current

    static func dateText(_ activity: StravaActivity) -> String {
        let raw = activity.startDateLocal ?? activity.startDate
        guard let date = parseDate(raw) else { return raw }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.timeZone = activity.startDateLocal == nil ? seoul : TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "M월 d일 (E) HH:mm"
        return formatter.string(from: date)
    }

    static func distanceText(_ meters: Double) -> String {
        if meters >= 1000 {
            return String(format: "%.2f km", meters / 1000)
        }
        return String(format: "%.0f m", meters)
    }

    static func durationText(_ seconds: Int) -> String {
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        let remain = seconds % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, remain)
        }
        return String(format: "%d:%02d", minutes, remain)
    }

    static func paceOrSpeedText(_ activity: StravaActivity) -> String? {
        guard activity.distance > 0, activity.movingTime > 0 else { return nil }
        if isRide(activity.resolvedSportType) {
            let kmh = (activity.distance / 1000) / (Double(activity.movingTime) / 3600)
            return String(format: "%.1f km/h", kmh)
        }
        let secondsPerKm = Double(activity.movingTime) / (activity.distance / 1000)
        let minutes = Int(secondsPerKm) / 60
        let seconds = Int(secondsPerKm) % 60
        return String(format: "%d:%02d /km", minutes, seconds)
    }

    static func elevationText(_ meters: Double) -> String {
        String(format: "%.0f m", meters)
    }

    static func heartRateText(_ bpm: Double) -> String {
        "\(Int(bpm.rounded())) bpm"
    }

    static func sportName(_ sportType: String) -> String {
        switch sportType {
        case "Run": return "러닝"
        case "TrailRun": return "트레일 러닝"
        case "VirtualRun": return "가상 러닝"
        case "TrackRun": return "트랙 러닝"
        case "Walk": return "걷기"
        case "Hike": return "하이킹"
        case "Ride": return "라이딩"
        case "MountainBikeRide": return "MTB"
        case "GravelRide": return "그래블"
        case "VirtualRide": return "가상 라이딩"
        case "EBikeRide": return "전기 자전거"
        case "Swim": return "수영"
        case "Workout": return "워크아웃"
        case "WeightTraining": return "웨이트"
        case "Yoga": return "요가"
        default: return sportType
        }
    }

    static func sportSymbol(_ sportType: String) -> String {
        switch sportType {
        case "Run", "TrailRun", "VirtualRun", "TrackRun": return "figure.run"
        case "Walk": return "figure.walk"
        case "Hike": return "figure.hiking"
        case "Ride", "MountainBikeRide", "GravelRide", "VirtualRide", "EBikeRide": return "bicycle"
        case "Swim": return "figure.pool.swim"
        case "Yoga": return "figure.yoga"
        case "WeightTraining": return "dumbbell"
        default: return "figure.mixed.cardio"
        }
    }

    static func isRide(_ sportType: String) -> Bool {
        ["Ride", "MountainBikeRide", "GravelRide", "VirtualRide", "EBikeRide"].contains(sportType)
    }

    private static func parseDate(_ raw: String) -> Date? {
        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withInternetDateTime]
        if let date = iso.date(from: raw) { return date }
        iso.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return iso.date(from: raw)
    }
}
