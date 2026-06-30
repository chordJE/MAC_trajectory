import UIKit

protocol DrawingViewDelegate: AnyObject {
    func drawingView(_ view: DrawingView, didCollect point: StrokePoint)
}

class DrawingView: UIView {
    weak var delegate: DrawingViewDelegate?
    var recordingStartTime: CFTimeInterval = 0
    var isCollecting: Bool = false

    private var path = UIBezierPath()
    private var lastPoint: CGPoint = .zero

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        backgroundColor = .white
        isMultipleTouchEnabled = false
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, touch.type == .pencil else { return }
        let point = touch.location(in: self)
        path.move(to: point)
        lastPoint = point
        collect(touch: touch, in: self, phase: "began")
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, touch.type == .pencil else { return }

        // coalescedTouches로 중간 포인트까지 수집 (고밀도)
        let coalesced = event?.coalescedTouches(for: touch) ?? [touch]
        for t in coalesced {
            let point = t.location(in: self)
            path.addLine(to: point)
            lastPoint = point
            collect(touch: t, in: self, phase: "moved")
        }
        setNeedsDisplay()
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, touch.type == .pencil else { return }
        collect(touch: touch, in: self, phase: "ended")
    }

    override func draw(_ rect: CGRect) {
        UIColor.black.setStroke()
        path.lineWidth = 1.5
        path.lineCapStyle = .round
        path.stroke()
    }

    func clear() {
        path = UIBezierPath()
        setNeedsDisplay()
    }

    private func collect(touch: UITouch, in view: UIView, phase: String) {
        guard isCollecting else { return }
        let loc = touch.location(in: view)
        let t = CACurrentMediaTime() - recordingStartTime
        let maxForce = touch.maximumPossibleForce > 0 ? touch.maximumPossibleForce : 1.0
        let point = StrokePoint(
            timestamp: t,
            x: Float(loc.x),
            y: Float(loc.y),
            force: Float(touch.force / maxForce),
            altitude: Float(touch.altitudeAngle),
            azimuth: Float(touch.azimuthAngle(in: view)),
            phase: phase
        )
        delegate?.drawingView(self, didCollect: point)
    }
}
