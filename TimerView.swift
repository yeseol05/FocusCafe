import SwiftUI
import Combine
import AVFoundation

enum Cafe: String, CaseIterable {
    case rain = "비 오는 창가", wood = "우드 라이브러리", sunset = "노을 테라스"
    var image: String {                       // Assets에 넣을 사진 이름
        switch self {
        case .rain: return "rain"
        case .wood: return "wood"
        case .sunset: return "sunset"
        }
    }
    var sound: String {                       // 소리 파일 이름
        switch self {
        case .rain: return "rain"
        case .wood: return "pages"
        case .sunset: return "wind"
        }
    }
}

final class SoundPlayer {
    private var player: AVAudioPlayer?
    func play(_ name: String) {
        stop()
        guard let url = Bundle.main.url(forResource: name, withExtension: "wav") else { return }
        try? AVAudioSession.sharedInstance().setCategory(.playback)
        player = try? AVAudioPlayer(contentsOf: url)
        player?.numberOfLoops = -1
        player?.play()
    }
    func stop() { player?.stop() }
}

struct Heart: Shape {
    func path(in r: CGRect) -> Path {
        let w = r.width, h = r.height
        var p = Path()
        p.move(to: CGPoint(x: w / 2, y: h))
        p.addCurve(to: CGPoint(x: w / 2, y: h * 0.22),
                   control1: CGPoint(x: -w * 0.3, y: h * 0.45), control2: CGPoint(x: w * 0.15, y: -h * 0.25))
        p.addCurve(to: CGPoint(x: w / 2, y: h),
                   control1: CGPoint(x: w * 0.85, y: -h * 0.25), control2: CGPoint(x: w * 1.3, y: h * 0.45))
        return p
    }
}

// 위에서 본 컵: 시간이 지날수록 튤립 라떼아트가 완성됨
struct LatteCup: View {
    let progress: Double
    let pouring: Bool
    let milk = Color(red: 0.98, green: 0.93, blue: 0.83)

    func grow(_ start: Double) -> Double { min(max((progress - start) / 0.25, 0), 1) }
    func leaf(_ size: CGFloat, _ y: CGFloat, _ start: Double) -> some View {
        Heart().fill(milk)
            .overlay(Heart().stroke(Color.brown, lineWidth: 2))
            .frame(width: size, height: size * 0.8)
            .scaleEffect(grow(start))
            .offset(y: y)
    }

    var body: some View {
        ZStack {
            Circle().fill(Color(white: 0.85)).frame(width: 240, height: 240)
            Capsule().stroke(Color.white, lineWidth: 16).frame(width: 70, height: 36).offset(x: 108)
            Circle().fill(Color.white).frame(width: 200, height: 200).shadow(radius: 8)
            Circle().fill(RadialGradient(colors: [Color(red: 0.72, green: 0.45, blue: 0.22),
                                                  Color(red: 0.34, green: 0.17, blue: 0.07)],
                                         center: .center, startRadius: 10, endRadius: 90))
                .frame(width: 176, height: 176)
            leaf(110, 24, 0)
            leaf(82, -8, 0.25)
            leaf(54, -38, 0.5)
            Capsule().fill(milk).frame(width: 4, height: 130 * grow(0.75))
            if pouring {
                TimelineView(.animation) { time in
                    let wave = sin(time.date.timeIntervalSinceReferenceDate * 6)
                    ZStack {
                        Capsule().fill(milk).frame(width: 7 + wave * 2, height: 100).offset(y: -55)
                        Circle().stroke(milk.opacity(0.7), lineWidth: 2)
                            .frame(width: 24 + wave * 8, height: 24 + wave * 8)
                    }
                }
                // 우유 피처
                RoundedRectangle(cornerRadius: 12).fill(Color(white: 0.72))
                    .frame(width: 52, height: 62)
                    .rotationEffect(.degrees(-55)).offset(x: -24, y: -118)
            }
        }
        .frame(width: 270, height: 270)
    }
}

struct TimerView: View {
    @EnvironmentObject var m: TimerModel
    @Environment(\.scenePhase) private var phase
    @AppStorage("cafe") private var cafe = Cafe.rain
    @State private var sound = false
    @State private var player = SoundPlayer()
    private let clock = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()

    func time(_ s: Double) -> String {
        let n = Int(s.rounded(.up))
        return String(format: "%02d:%02d", n / 60, n % 60)
    }

    var background: some View {
        Color(red: 0.2, green: 0.15, blue: 0.12)   // 사진이 없을 때 보이는 색
            .overlay {
                if let photo = UIImage(named: cafe.image) {
                    Image(uiImage: photo).resizable().scaledToFill()
                }
            }
            .overlay(Color.black.opacity(0.35))
            .clipped()
            .ignoresSafeArea(edges: .top)
    }

    var body: some View {
        VStack(spacing: 12) {
            Picker("카페", selection: $cafe) {
                ForEach(Cafe.allCases, id: \.self) { Text($0.rawValue) }
            }.pickerStyle(.segmented)
            Text(m.isFocus ? "집중 시간" : "휴식 시간").font(.headline)
            Text(time(m.left))
                .font(.system(size: 56, weight: .light, design: .serif).monospacedDigit())
            LatteCup(progress: m.isFocus ? 1 - m.left / m.total : 1,
                     pouring: m.running && m.isFocus)
            Text("오늘 순공 \(Int(m.today) / 3600)시간 \(Int(m.today) / 60 % 60)분")
            HStack {
                Button(m.running ? "잠시 멈춤" : "집중 시작") { m.toggle() }
                Button("처음으로") { m.reset() }
                Button(sound ? "소리 끄기" : "소리 켜기") {
                    sound.toggle()
                    sound ? player.play(cafe.sound) : player.stop()
                }
            }.buttonStyle(.borderedProminent).tint(.black.opacity(0.55))
            Stepper("집중 \(m.focusMin)분", value: $m.focusMin, in: 1...90)
            Stepper("휴식 \(m.restMin)분", value: $m.restMin, in: 1...30)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(background)
        .foregroundStyle(.white)
        .environment(\.colorScheme, .dark)
        .onReceive(clock) { _ in m.tick() }
        .onChange(of: cafe) { new in if sound { player.play(new.sound) } }
        .onChange(of: phase) { new in if new == .background { m.leftApp() } }
    }
}
