import SwiftUI
import UIKit

struct ContentView: View {
    @StateObject private var speedManager = SpeedManager()

    // HUD preferences persisted across launches
    @AppStorage("hud_mirrored") private var isMirrored: Bool = true
    @AppStorage("hud_color_index") private var colorIndex: Int = 0
    @AppStorage("hud_max_brightness") private var maxBrightness: Bool = true

    @State private var toastText: String? = nil
    @State private var toastWorkItem: DispatchWorkItem? = nil

    private let colors: [(name: String, color: Color)] = [
        ("Xanh lá", Color(red: 0.0, green: 1.0, blue: 0.42)),
        ("Trắng", Color.white),
        ("Xanh lơ", Color(red: 0.0, green: 0.90, blue: 1.0)),
        ("Hổ phách", Color(red: 1.0, green: 0.68, blue: 0.0))
    ]

    private var activeColor: Color {
        colors[colorIndex % colors.count].color
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.black
                    .ignoresSafeArea()

                // Speed number ONLY — giant, pure black background, mirrored for windshield HUD
                Text("\(speedManager.speedKmh)")
                    .font(.system(size: min(geo.size.width * 0.72, geo.size.height * 0.88), weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundColor(activeColor)
                    .minimumScaleFactor(0.25)
                    .lineLimit(1)
                    .padding(.horizontal, 12)
                    .scaleEffect(x: 1, y: isMirrored ? -1 : 1)

                // Brief invisible-by-default feedback ONLY when user taps to change HUD mode
                if let toast = toastText {
                    VStack {
                        Spacer()
                        Text(toast)
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(.white.opacity(0.85))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                            .background(Color.white.opacity(0.14))
                            .cornerRadius(10)
                            .padding(.bottom, 20)
                    }
                    .transition(.opacity)
                }

                // Only shown if user denied GPS permission
                if speedManager.authorizationStatus == .denied || speedManager.authorizationStatus == .restricted {
                    VStack {
                        Text("Bật quyền Vị trí trong Cài đặt")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.red.opacity(0.9))
                            .padding(.top, 20)
                        Spacer()
                    }
                }
            }
            .contentShape(Rectangle())
            .onTapGesture(count: 2) {
                colorIndex = (colorIndex + 1) % colors.count
                showToast("Màu: \(colors[colorIndex].name)")
            }
            .onTapGesture(count: 1) {
                isMirrored.toggle()
                showToast(isMirrored ? "HUD Kính lái: BẬT (Lật gương)" : "Chế độ thường")
            }
            .onLongPressGesture(minimumDuration: 0.8) {
                maxBrightness.toggle()
                if maxBrightness {
                    UIScreen.main.brightness = 1.0
                    showToast("Độ sáng tối đa: BẬT")
                } else {
                    showToast("Độ sáng tối đa: TẮT")
                }
            }
        }
        .ignoresSafeArea()
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
            if maxBrightness {
                UIScreen.main.brightness = 1.0
            }
            speedManager.start()
        }
    }

    private func showToast(_ text: String) {
        toastWorkItem?.cancel()
        withAnimation(.easeInOut(duration: 0.15)) {
            toastText = text
        }
        let item = DispatchWorkItem {
            withAnimation(.easeOut(duration: 0.35)) {
                toastText = nil
            }
        }
        toastWorkItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4, execute: item)
    }
}
