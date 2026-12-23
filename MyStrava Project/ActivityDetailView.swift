import CoreLocation
import SwiftUI

struct ActivityDetailView: View {
    let activity: StravaActivity

    @State private var detail: StravaActivity?
    @State private var isLoading = false
    @State private var errorMessage: String?

    private var displayed: StravaActivity {
        detail ?? activity
    }

    private var routeCoordinates: [CLLocationCoordinate2D] {
        guard let polyline = displayed.routePolyline else { return [] }
        return PolylineDecoder.decode(polyline)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                ActivityCardView(activity: displayed)

                if routeCoordinates.count >= 2 {
                    ActivityRouteMapView(coordinates: routeCoordinates)
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Description")
                        .font(.headline)
                        .foregroundStyle(Color(red: 0.11, green: 0.10, blue: 0.09))

                    if isLoading && displayed.trimmedDescription == nil {
                        ProgressView("설명을 불러오고 있습니다.")
                            .frame(maxWidth: .infinity, minHeight: 80)
                    } else if let errorMessage, displayed.trimmedDescription == nil {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(errorMessage)
                            Button("다시 불러오기") {
                                Task { await loadDetail() }
                            }
                        }
                    } else if let description = displayed.trimmedDescription {
                        Text(description)
                            .font(.body)
                            .foregroundStyle(Color(red: 0.18, green: 0.16, blue: 0.14))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .textSelection(.enabled)
                    } else {
                        Text("설명이 없습니다.")
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(red: 1.0, green: 0.99, blue: 0.97), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color(red: 0.89, green: 0.85, blue: 0.78), lineWidth: 1)
                }
            }
            .padding(20)
        }
        .background(Color(red: 0.95, green: 0.94, blue: 0.90).ignoresSafeArea())
        .navigationTitle(displayed.name)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .task {
            await loadDetail()
        }
    }

    private func loadDetail() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            detail = try await StravaClient.shared.activity(id: activity.id)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    NavigationStack {
        ActivityDetailView(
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
    }
}
