import SwiftUI

struct ContentView: View {
    @State private var store = ActivityStore()

    var body: some View {
        NavigationStack {
            Group {
                if store.isConnected {
                    activityList
                } else {
                    connectPane
                }
            }
            .background(Color(red: 0.95, green: 0.94, blue: 0.90).ignoresSafeArea())
            .navigationTitle("내 스트라바")
            .toolbar {
                if store.isConnected {
                    ToolbarItem(placement: .primaryAction) {
                        Button("새로고침") {
                            Task { await store.loadRecentActivities() }
                        }
                        .disabled(store.isLoading)
                    }
                    ToolbarItem(placement: .cancellationAction) {
                        Button("연결 해제") {
                            store.disconnect()
                        }
                    }
                }
            }
        }
        .task {
            await store.bootstrap()
        }
    }

    private var connectPane: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("최근 기록")
                .font(.largeTitle.weight(.semibold))
            Text("스트라바를 연결하면 최근 활동 10개를 카드로 보여 줍니다.")
                .foregroundStyle(Color(red: 0.29, green: 0.26, blue: 0.23))

            if let errorMessage = store.errorMessage {
                Text(errorMessage)
                    .foregroundStyle(Color(red: 0.60, green: 0.20, blue: 0.07))
            }

            Button {
                Task { await store.connect() }
            } label: {
                Text(store.isConnecting ? "연결 중..." : "스트라바 연결")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.borderedProminent)
            .tint(Color(red: 0.60, green: 0.20, blue: 0.07))
            .disabled(store.isConnecting || !StravaConfig.hasCredentials)

            if !StravaConfig.hasCredentials {
                Text("STRAVA_CLIENT_ID와 STRAVA_CLIENT_SECRET이 필요합니다.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(24)
        .frame(maxWidth: 560, alignment: .leading)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private var activityList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("최근 기록 10개")
                    .font(.title2.weight(.semibold))

                if store.isLoading && store.activities.isEmpty {
                    ProgressView("최근 기록을 불러오고 있습니다.")
                        .frame(maxWidth: .infinity, minHeight: 180)
                } else if let errorMessage = store.errorMessage, store.activities.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(errorMessage)
                        Button("다시 불러오기") {
                            Task { await store.loadRecentActivities() }
                        }
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(red: 1.0, green: 0.99, blue: 0.97), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                } else if store.activities.isEmpty {
                    Text("아직 기록이 없습니다.")
                        .foregroundStyle(.secondary)
                        .padding(.top, 24)
                } else {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 280), spacing: 16)], spacing: 16) {
                        ForEach(store.activities) { activity in
                            NavigationLink {
                                ActivityDetailView(activity: activity)
                            } label: {
                                ActivityCardView(activity: activity)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(20)
        }
        .refreshable {
            await store.loadRecentActivities()
        }
    }
}

#Preview {
    ContentView()
}
