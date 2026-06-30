import Foundation

struct StrokePoint: Codable {
    let timestamp: Double   // 녹음 시작 기준 경과 시간 (초)
    let x: Float
    let y: Float
    let force: Float        // 0.0 ~ 1.0 (maximumPossibleForce 대비)
    let altitude: Float     // 펜 기울기 (0=수평, π/2=수직)
    let azimuth: Float      // 펜 방향각 (0 ~ 2π)
    let phase: String       // "began" | "moved" | "ended"
}
