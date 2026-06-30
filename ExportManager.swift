import UIKit

class ExportManager {
    static func saveCSV(points: [StrokePoint], sessionID: String) -> URL? {
        var csv = "timestamp,x,y,force,altitude,azimuth,phase\n"
        for p in points {
            csv += "\(p.timestamp),\(p.x),\(p.y),\(p.force),\(p.altitude),\(p.azimuth),\(p.phase)\n"
        }
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let url = dir.appendingPathComponent("\(sessionID).csv")
        do {
            try csv.write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            print("CSV 저장 실패: \(error)")
            return nil
        }
    }

    static func share(urls: [URL], from viewController: UIViewController) {
        let ac = UIActivityViewController(activityItems: urls, applicationActivities: nil)
        // iPad에서 팝오버 위치 설정
        ac.popoverPresentationController?.sourceView = viewController.view
        ac.popoverPresentationController?.sourceRect = CGRect(
            x: viewController.view.bounds.midX,
            y: viewController.view.bounds.midY,
            width: 0, height: 0
        )
        viewController.present(ac, animated: true)
    }
}
