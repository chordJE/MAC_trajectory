import UIKit

class ViewController: UIViewController {

    // MARK: - UI
    private let drawingView = DrawingView()
    private let recordButton = UIButton(type: .system)
    private let exportButton = UIButton(type: .system)
    private let clearButton = UIButton(type: .system)
    private let statusLabel = UILabel()

    // MARK: - Data
    private let audioRecorder = AudioRecorder()
    private var collectedPoints: [StrokePoint] = []
    private var currentSessionID: String = ""

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        drawingView.delegate = self
    }

    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = .systemBackground

        // 드로잉 캔버스
        drawingView.translatesAutoresizingMaskIntoConstraints = false
        drawingView.layer.borderColor = UIColor.systemGray4.cgColor
        drawingView.layer.borderWidth = 1
        view.addSubview(drawingView)

        // 버튼 스택
        recordButton.setTitle("● 녹음 시작", for: .normal)
        recordButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        recordButton.tintColor = .systemRed
        recordButton.addTarget(self, action: #selector(toggleRecording), for: .touchUpInside)

        exportButton.setTitle("↑ Export", for: .normal)
        exportButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        exportButton.isEnabled = false
        exportButton.addTarget(self, action: #selector(exportData), for: .touchUpInside)

        clearButton.setTitle("지우기", for: .normal)
        clearButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        clearButton.tintColor = .systemGray
        clearButton.addTarget(self, action: #selector(clearCanvas), for: .touchUpInside)

        statusLabel.text = "Apple Pencil로 필기하세요"
        statusLabel.textAlignment = .center
        statusLabel.font = .systemFont(ofSize: 14)
        statusLabel.textColor = .secondaryLabel

        let buttonStack = UIStackView(arrangedSubviews: [recordButton, exportButton, clearButton])
        buttonStack.axis = .horizontal
        buttonStack.distribution = .fillEqually
        buttonStack.spacing = 12
        buttonStack.translatesAutoresizingMaskIntoConstraints = false

        statusLabel.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(buttonStack)
        view.addSubview(statusLabel)

        NSLayoutConstraint.activate([
            buttonStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            buttonStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            buttonStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            buttonStack.heightAnchor.constraint(equalToConstant: 44),

            statusLabel.topAnchor.constraint(equalTo: buttonStack.bottomAnchor, constant: 8),
            statusLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            statusLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            drawingView.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 8),
            drawingView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            drawingView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            drawingView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }

    // MARK: - Actions
    @objc private func toggleRecording() {
        if audioRecorder.isRecording {
            stopRecording()
        } else {
            startRecording()
        }
    }

    private func startRecording() {
        currentSessionID = sessionID()
        collectedPoints = []

        do {
            try audioRecorder.start(sessionID: currentSessionID)
            drawingView.recordingStartTime = audioRecorder.recordingStartTime
            drawingView.isCollecting = true
            drawingView.clear()

            recordButton.setTitle("■ 녹음 중지", for: .normal)
            recordButton.tintColor = .systemGray
            exportButton.isEnabled = false
            statusLabel.text = "녹음 중... (\(currentSessionID))"
        } catch {
            statusLabel.text = "마이크 오류: \(error.localizedDescription)"
        }
    }

    private func stopRecording() {
        audioRecorder.stop()
        drawingView.isCollecting = false

        recordButton.setTitle("● 녹음 시작", for: .normal)
        recordButton.tintColor = .systemRed
        exportButton.isEnabled = !collectedPoints.isEmpty
        statusLabel.text = "완료 — \(collectedPoints.count)개 포인트 수집"
    }

    @objc private func exportData() {
        guard let csvURL = ExportManager.saveCSV(points: collectedPoints, sessionID: currentSessionID) else {
            statusLabel.text = "CSV 저장 실패"
            return
        }

        var urls: [URL] = [csvURL]
        if let audioURL = audioRecorder.currentFileURL,
           FileManager.default.fileExists(atPath: audioURL.path) {
            urls.append(audioURL)
        }

        ExportManager.share(urls: urls, from: self)
    }

    @objc private func clearCanvas() {
        guard !audioRecorder.isRecording else { return }
        drawingView.clear()
        collectedPoints = []
        exportButton.isEnabled = false
        statusLabel.text = "Apple Pencil로 필기하세요"
    }

    private func sessionID() -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyyMMdd_HHmmss"
        return "session_\(f.string(from: Date()))"
    }
}

// MARK: - DrawingViewDelegate
extension ViewController: DrawingViewDelegate {
    func drawingView(_ view: DrawingView, didCollect point: StrokePoint) {
        collectedPoints.append(point)
    }
}
