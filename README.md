# FocusCafe
감성 카페 테마의 학습 집중 타이머 & 개념 퀴즈 앱 (iOS, SwiftUI) · 서예설

## 주요 기능
- **뽀모도로 타이머 & 순공 기록**: 집중/휴식 시간 커스텀 설정, 라떼아트 진행 애니메이션, 오늘 순공 시간 누적 기록
- **집중 중 앱 이탈 감지**: 학습 중 앱을 벗어나면 타이머 자동 일시정지, 이탈 알림 발송 및 누적 이탈 횟수 기록
- **카페 테마 3종 & 백색소음**: 비 오는 창가(`rain`), 우드 라이브러리(`wood`), 노을 테라스(`sunset`) 배경 이미지 및 앰비언트 사운드(`rain.wav`, `pages.wav`, `wind.wav`) 지원
- **강의자료 기반 개념 퀴즈**: PDF/TXT 파일 불러오기 및 텍스트 직접 입력을 통한 4지선다 객관식 문제 자동 생성, 정답·오답 해설 제공, 퀴즈 완료 및 추가 출제(더 풀기) 지원
- **최근 7일 학습 통계**: Swift Charts 기반 일별 순공 시간(분/시간 자동 단위 변환) 시각화 및 앱 이탈 횟수 확인

## 기술 스택 및 아키텍처
| 계층 | 기술 |
|---|---|
| UI / 차트 | SwiftUI, Swift Charts |
| 타이머 / 알림 | Combine, UserNotifications, AudioToolbox |
| 오디오 | AVFoundation (`AVAudioPlayer`) |
| 문서 파싱 | PDFKit, UniformTypeIdentifiers |
| 데이터 저장 | UserDefaults |

## 실행 방법
1. Xcode(iOS 16.0 이상)에서 `FocusCafe.xcodeproj`를 엽니다.
2. 시뮬레이터 또는 연결된 iPhone 기기를 선택한 뒤 실행(`Cmd + R`)합니다.
3. **타이머** 탭에서 카페 테마와 소리를 설정해 집중을 시작하고, **개념 퀴즈** 탭에서 샘플 자료나 PDF/TXT 강의자료로 문제를 풀어볼 수 있습니다.

## 폴더 구성
- `FocusCafe/` : SwiftUI 뷰, 타이머 모델, 오디오 및 이미지 에셋
- `FocusCafe_발표자료.pdf` : 프로젝트 발표자료
- `README.md` : 프로젝트 소개 및 실행 가이드
