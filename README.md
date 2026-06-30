# RecoveryTrajectory

필기 마찰음 + 궤적/필압 동기화 수집 앱

## 수집 데이터
- **CSV**: timestamp, x, y, force, altitude, azimuth, phase
- **M4A**: 44100Hz 모노 오디오 (마찰음)
- timestamp 기준으로 두 파일 동기화됨

## Xcode 설정 방법

1. Xcode → File → New → Project → iOS → App
   - Product Name: `RecoveryTrajectory`
   - Interface: **Storyboard**
   - Language: **Swift**

2. 생성된 프로젝트의 Swift 파일들을 이 폴더의 파일로 교체
   (AppDelegate.swift, SceneDelegate.swift는 기본 생성된 것 유지)

3. Info.plist에 권한 추가:
   - `NSMicrophoneUsageDescription` : "마찰음 녹음을 위해 마이크가 필요합니다"

4. Signing & Capabilities → Team → 본인 Apple ID 선택

5. iPad 연결 후 Run

## Export 방법
녹음 중지 후 "↑ Export" 버튼 → AirDrop / 파일 앱으로 전송
파일명 예시: `session_20241215_143022.csv` + `session_20241215_143022.m4a`
