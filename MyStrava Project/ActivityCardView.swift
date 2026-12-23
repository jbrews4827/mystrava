import SwiftUI

struct ActivityCardView: View {
    let activity: StravaActivity

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center, spacing: 10) {
                Image(systemName: ActivityFormatting.sportSymbol(activity.resolvedSportType))
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Color(red: 0.60, green: 0.20, blue: 0.07))
                    .frame(width: 36, height: 36)
                    .background(Color(red: 0.96, green: 0.90, blue: 0.82), in: Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text(ActivityFormatting.sportName(activity.resolvedSportType))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color(red: 0.29, green: 0.26, blue: 0.23))
                    Text(ActivityFormatting.dateText(activity))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 0)
            }

            Text(activity.name)
                .font(.title3.weight(.semibold))
                .foregroundStyle(Color(red: 0.11, green: 0.10, blue: 0.09))
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 0) {
                stat(title: "거리", value: ActivityFormatting.distanceText(activity.distance))
                stat(title: "시간", value: ActivityFormatting.durationText(activity.movingTime))
                if let pace = ActivityFormatting.paceOrSpeedText(activity) {
                    stat(title: ActivityFormatting.isRide(activity.resolvedSportType) ? "속도" : "페이스", value: pace)
                }
            }

            HStack(spacing: 12) {
                Label(ActivityFormatting.elevationText(activity.totalElevationGain), systemImage: "mountain.2")
                if let heartRate = activity.averageHeartrate {
                    Label(ActivityFormatting.heartRateText(heartRate), systemImage: "heart")
                }
                if let watts = activity.averageWatts {
                    Label("\(Int(watts.rounded())) W", systemImage: "bolt")
                }
            }
            .font(.caption)
            .foregroundStyle(Color(red: 0.29, green: 0.26, blue: 0.23))
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(red: 1.0, green: 0.99, blue: 0.97), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color(red: 0.89, green: 0.85, blue: 0.78), lineWidth: 1)
        }
    }

    private func stat(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.headline.monospacedDigit())
                .foregroundStyle(Color(red: 0.11, green: 0.10, blue: 0.09))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    ActivityCardView(
        activity: StravaActivity(
            id: 1,
            name: "아침 한강 러닝",
            description: "훈련부하 82\n오늘은 초반을 참고 후반 페이스를 유지했습니다.",
            distance: 9920,
            movingTime: 2967,
            elapsedTime: 3100,
            totalElevationGain: 42,
            type: "Run",
            sportType: "Run",
            startDate: "2026-12-22T21:10:00Z",
            startDateLocal: "2026-12-23T06:10:00Z",
            averageHeartrate: 154,
            maxHeartrate: 171,
            averageSpeed: 3.34,
            averageWatts: nil,
            map: nil
        )
    )
    .padding()
    .background(Color(red: 0.95, green: 0.94, blue: 0.90))
}
