import SwiftUI

@main
struct SchoolScheduleApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.blue.opacity(0.55), Color.purple.opacity(0.45), Color.black],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 16) {
                Text("Расписание")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)

                Text("Виджет уже содержит твоё расписание.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white.opacity(0.8))

                Text("Добавь виджет «School Schedule» на экран iPhone.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white.opacity(0.65))
                    .padding(.horizontal)
            }
            .padding()
        }
    }
}
