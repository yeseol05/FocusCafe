import SwiftUI
import UniformTypeIdentifiers
import PDFKit

struct QuizItem: Identifiable {
    let id = UUID()
    let question: String
    let options: [String]
    let answer: Int
    let explanation: String
}

enum LocalQuizGenerator {
    static let sampleOS = """
    페이징은 논리 주소 공간을 고정 크기 블록인 페이지로 나누고 물리 메모리를 같은 크기의 프레임으로 나누어 매핑하는 기법이다. 외부 단편화를 줄일 수 있지만 페이지 테이블 메모리 오버헤드가 발생한다.
    스레드는 프로세스 내에서 실행되는 제어의 흐름으로, 코드와 데이터, 열린 파일 등 자원을 공유하면서 스택과 레지스터를 독립적으로 가진다. 문맥 교환 비용이 프로세스보다 적다.
    교착상태는 상호 배제, 점유와 대기, 비선점, 환형 대기 네 가지 조건이 동시에 성립할 때 발생할 수 있다. 예방이나 회피, 탐지 및 회복 기법으로 다룬다.
    세마포어는 공유 자원에 대한 접근을 제어하기 위한 동기화 도구로, wait와 signal 연산을 통해 임계 구역 진입을 조절한다. 바쁜 대기를 줄이기 위해 대기 큐를 함께 쓰기도 한다.
    가상 메모리는 실제 물리 메모리 크기보다 큰 주소 공간을 프로세스에 제공하는 기법으로, 요구 페이징을 통해 필요한 페이지만 메모리에 적재한다. 스래싱이 발생하면 페이지 부재율이 급격히 높아진다.
    """

    static let sampleArch = """
    캐시 메모리는 CPU와 주메모리 사이의 속도 차이를 줄이기 위해 자주 참조되는 명령어와 데이터를 임시 저장하는 고속 메모리이다. 지역성 원리에 기반해 적중률을 높인다.
    파이프라이닝은 명령어 실행을 인출, 해독, 실행, 메모리 접근, 쓰기 단계로 나누어 여러 명령어를 겹쳐 처리함으로써 처리량을 높이는 기법이다. 데이터 해저드와 제어 해저드를 고려해야 한다.
    인터럽트는 입출력 장치나 예외 상황 발생 시 CPU가 현재 실행 중이던 작업을 잠시 멈추고 인터럽트 서비스 루틴을 먼저 처리하도록 하는 메커니즘이다.
    레지스터는 CPU 내부에 위치한 가장 빠른 소형 저장 공간으로, 프로그램 카운터와 명령어 레지스터 등이 연산 속도를 높인다.
    """

    static func generate(from rawText: String, maxCount: Int = 3, roundOffset: Int = 0) -> [QuizItem] {
        let cleaned = rawText
            .replacingOccurrences(of: "\r\n", with: "\n")
            .components(separatedBy: "\n")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: " ")

        let sentences = cleaned
            .components(separatedBy: CharacterSet(charactersIn: ".!?。"))
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.count >= 15 }

        guard !sentences.isEmpty else { return [] }

        let orderedSentences: [String]
        if sentences.count > 1 {
            let start = (roundOffset * maxCount) % sentences.count
            orderedSentences = Array(sentences[start...]) + Array(sentences[..<start])
        } else {
            orderedSentences = sentences
        }

        let conceptPool: [String] = orderedSentences.compactMap { s in
            if let range = s.range(of: "은 ") ?? s.range(of: "는 ") ?? s.range(of: "이 ") ?? s.range(of: "가 ") {
                let term = String(s[..<range.lowerBound]).trimmingCharacters(in: .whitespaces)
                if (2...16).contains(term.count) { return term }
            }
            let words = s.split(separator: " ").prefix(2).joined(separator: " ")
            return words.isEmpty ? nil : String(words)
        }

        let fallbackDistractors = [
            "하드웨어 인터럽트 벡터 테이블 초기화",
            "디스크 섹터 배드블록 물리적 재배치",
            "네트워크 소켓 포트 번호 동적 할당",
            "그래픽 셰이더 정점 버퍼 색상 보간"
        ]

        let targetCount = min(maxCount, orderedSentences.count)
        var items: [QuizItem] = []

        for idx in 0..<targetCount {
            let answerText = orderedSentences[idx]
            var distractors: [String] = []

            for (otherIdx, other) in orderedSentences.enumerated() where otherIdx != idx {
                if !distractors.contains(other) {
                    distractors.append(other)
                }
                if distractors.count == 3 { break }
            }

            for fb in fallbackDistractors where distractors.count < 3 {
                if !distractors.contains(fb) && fb != answerText {
                    distractors.append(fb)
                }
            }

            var options = [answerText] + Array(distractors.prefix(3))
            let shift = (idx + roundOffset) % options.count
            if shift > 0 {
                options = Array(options[shift...]) + Array(options[..<shift])
            }
            let correctIndex = options.firstIndex(of: answerText) ?? 0

            let conceptHint = idx < conceptPool.count ? conceptPool[idx] : "핵심 개념 \(idx + 1)"
            let questionText = "[\(conceptHint)]에 대한 설명으로 가장 알맞은 것은?"
            let explanationText = "핵심 해설: \(answerText) 이(가) 해당 개념의 정확한 설명입니다."

            items.append(QuizItem(
                question: questionText,
                options: options,
                answer: correctIndex,
                explanation: explanationText
            ))
        }

        return items
    }
}

struct QuizView: View {
    @State private var sourceText = LocalQuizGenerator.sampleOS
    @State private var quizzes: [QuizItem] = []
    @State private var picked: [UUID: Int] = [:]
    @State private var roundCount = 0
    @State private var pickingFile = false
    @State private var statusMessage = "샘플 자료가 들어있어요. '객관식 퀴즈 만들기'를 눌러보세요!"

    private var allAnswered: Bool {
        !quizzes.isEmpty && quizzes.allSatisfy { picked[$0.id] != nil }
    }

    var body: some View {
        NavigationStack {
            List {
                Section("학습 자료 입력 (직접 붙여넣기 또는 파일)") {
                    TextEditor(text: $sourceText)
                        .frame(minHeight: 120)
                        .font(.subheadline)

                    HStack {
                        Button("운영체제 샘플") {
                            sourceText = LocalQuizGenerator.sampleOS
                            roundCount = 0
                            statusMessage = "운영체제 개념 샘플을 불러왔어요."
                        }
                        .buttonStyle(.bordered)

                        Button("컴퓨터구조 샘플") {
                            sourceText = LocalQuizGenerator.sampleArch
                            roundCount = 0
                            statusMessage = "컴퓨터구조 개념 샘플을 불러왔어요."
                        }
                        .buttonStyle(.bordered)

                        Button("PDF/TXT") {
                            pickingFile = true
                        }
                        .buttonStyle(.bordered)
                    }

                    Button("객관식 퀴즈 만들기") {
                        roundCount = 0
                        buildQuiz(offset: 0)
                    }
                    .buttonStyle(.borderedProminent)
                    .frame(maxWidth: .infinity, alignment: .center)

                    Text(statusMessage)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                if !quizzes.isEmpty {
                    Section("개념 객관식 퀴즈 (\(picked.count)/\(quizzes.count) 완료)") {
                        ForEach(Array(quizzes.enumerated()), id: \.element.id) { qIndex, q in
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Q\(qIndex + 1). \(q.question)")
                                    .font(.headline)
                                    .fixedSize(horizontal: false, vertical: true)

                                ForEach(q.options.indices, id: \.self) { optIndex in
                                    let chosen = picked[q.id]
                                    Button {
                                        if chosen == nil {
                                            picked[q.id] = optIndex
                                        }
                                    } label: {
                                        HStack(alignment: .top, spacing: 8) {
                                            Text("\(["①", "②", "③", "④"][safe: optIndex] ?? "•")")
                                                .bold()
                                            Text(q.options[optIndex])
                                                .multilineTextAlignment(.leading)
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                                .fixedSize(horizontal: false, vertical: true)
                                        }
                                        .padding(8)
                                        .background(optionBackground(chosen: chosen, optIndex: optIndex, answer: q.answer))
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                    }
                                    .buttonStyle(.plain)
                                }

                                if let chosen = picked[q.id] {
                                    let isCorrect = chosen == q.answer
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(isCorrect ? "정답이에요!" : "오답이에요. 정답은 \(q.answer + 1)번입니다.")
                                            .font(.subheadline.bold())
                                            .foregroundStyle(isCorrect ? .green : .red)
                                            .fixedSize(horizontal: false, vertical: true)

                                        Text(q.explanation)
                                            .font(.footnote)
                                            .foregroundStyle(.primary)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                    .padding(10)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(Color(.tertiarySystemBackground))
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                }
                            }
                            .padding(.vertical, 6)
                        }
                    }

                    if allAnswered {
                        Section("퀴즈 종료") {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("모든 문제를 다 풀었어요! 어떻게 할까요?")
                                    .font(.subheadline.bold())
                                    .fixedSize(horizontal: false, vertical: true)

                                HStack(spacing: 12) {
                                    Button("완료") {
                                        finishQuiz()
                                    }
                                    .buttonStyle(.bordered)
                                    .frame(maxWidth: .infinity)

                                    Button("더 풀기") {
                                        moreQuiz()
                                    }
                                    .buttonStyle(.borderedProminent)
                                    .frame(maxWidth: .infinity)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            .navigationTitle("개념 퀴즈")
            .fileImporter(isPresented: $pickingFile, allowedContentTypes: [.pdf, .plainText]) { result in
                if case .success(let url) = result {
                    loadText(from: url)
                }
            }
        }
    }

    private func buildQuiz(offset: Int) {
        let generated = LocalQuizGenerator.generate(from: sourceText, maxCount: 3, roundOffset: offset)
        quizzes = generated
        picked = [:]
        if generated.isEmpty {
            statusMessage = "문장을 조금 더 길게(마침표 포함) 입력해 주세요."
        } else {
            statusMessage = "\(generated.count)개의 객관식 문제를 만들었어요."
        }
    }

    private func finishQuiz() {
        quizzes = []
        picked = [:]
        roundCount = 0
        statusMessage = "퀴즈를 완료했어요. 다시 풀려면 '객관식 퀴즈 만들기'를 눌러주세요."
    }

    private func moreQuiz() {
        roundCount += 1
        buildQuiz(offset: roundCount)
        statusMessage = "새로운 문제 \(quizzes.count)개를 준비했어요!"
    }

    private func loadText(from url: URL) {
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }

        if url.pathExtension.lowercased() == "pdf",
           let doc = PDFDocument(url: url) {
            var extracted = ""
            for pageIdx in 0..<doc.pageCount {
                if let pageText = doc.page(at: pageIdx)?.string {
                    extracted += pageText + "\n"
                }
            }
            if !extracted.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                sourceText = extracted
                roundCount = 0
                statusMessage = "PDF에서 텍스트를 불러왔어요."
                return
            }
        }

        if let plain = try? String(contentsOf: url, encoding: .utf8), !plain.isEmpty {
            sourceText = plain
            roundCount = 0
            statusMessage = "텍스트 파일을 불러왔어요."
        } else {
            statusMessage = "파일 내용을 읽지 못했어요. 텍스트를 직접 붙여넣어 보세요."
        }
    }

    private func optionBackground(chosen: Int?, optIndex: Int, answer: Int) -> Color {
        guard let chosen else { return Color(.secondarySystemBackground) }
        if optIndex == answer { return Color.green.opacity(0.2) }
        if optIndex == chosen { return Color.red.opacity(0.2) }
        return Color(.secondarySystemBackground)
    }
}

private extension Array {
    subscript(safe index: Index) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
