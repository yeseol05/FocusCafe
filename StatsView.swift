import SwiftUI
import Charts

struct StatsView: View {
    @EnvironmentObject var m: TimerModel

    private func formatAxisLabel(minutes: Double) -> String {
        let totalMin = Int(minutes.rounded())
        if totalMin < 60 {
            return "\(totalMin)분"
        }
        let hours = totalMin / 60
        let remMin = totalMin % 60
        return remMin == 0 ? "\(hours)시간" : "\(hours)시간 \(remMin)분"
    }

    var body: some View {
        let days = (0..<7).reversed().map { Calendar.current.date(byAdding: .day, value: -$0, to: Date())! }
        VStack(alignment: .leading, spacing: 20) {
            Text("최근 7일 순공").font(.title2.bold())
            Chart(days, id: \.self) { d in
                let minutes = (m.study[TimerModel.key(d)] ?? 0) / 60
                BarMark(
                    x: .value("날짜", d, unit: .day),
                    y: .value("순공 시간", minutes)
                )
            }
            .chartYAxis {
                AxisMarks { value in
                    AxisGridLine()
                    AxisTick()
                    AxisValueLabel {
                        if let v = value.as(Double.self) {
                            Text(formatAxisLabel(minutes: v))
                        }
                    }
                }
            }
            .frame(height: 260)
            Text("집중 중 앱 이탈: 누적 \(m.leaves)회")
            Spacer()
        }.padding()
    }
}
