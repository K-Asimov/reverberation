import Cocoa

func addFlight(to scene: CALayer, object: Effect, points: [CGPoint]) {
  let duration = object.period ?? 12
  let scale = Double(object.scale ?? 1)
  func animate(
    _ layer: CALayer, _ key: String, _ values: [Any], _ duration: Double, _ phase: Double = 0
  ) {
    let a = CAKeyframeAnimation(keyPath: key)
    a.duration = duration
    a.values = values
    a.calculationMode = key == "path" ? .linear : .cubic
    a.timeOffset = phase * duration
    a.repeatCount = .infinity
    layer.add(a, forKey: key)
  }
  func wing(_ side: CGFloat, _ raised: CGFloat) -> CGPath {
    let p = CGMutablePath()
    let elbow = -9 - raised * 12
    let tip = -3 - raised * 34
    p.move(to: CGPoint(x: 0, y: -3))
    p.addCurve(
      to: CGPoint(x: side * 55, y: tip), control1: CGPoint(x: side * 16, y: elbow - 5),
      control2: CGPoint(x: side * 30, y: tip - 10))
    p.addCurve(
      to: CGPoint(x: 0, y: 5), control1: CGPoint(x: side * 33, y: tip + 2),
      control2: CGPoint(x: side * 27, y: elbow + 6))
    p.closeSubpath()
    return p
  }
  if object.type == .swallow {
    // The swallow faces along the tangent of a closed flight path.
    let swallow = CALayer()
    scene.addSublayer(swallow)
    let navy = NSColor(red: 0.035, green: 0.12, blue: 0.22, alpha: 1).cgColor
    func feather(_ path: CGPath) -> CAShapeLayer {
      let layer = CAShapeLayer()
      layer.path = path
      layer.fillColor = navy
      swallow.addSublayer(layer)
      return layer
    }
    let tail = CGMutablePath()
    tail.addLines(between: [
      CGPoint(x: -5, y: -4), CGPoint(x: -31, y: -12), CGPoint(x: -15, y: 0),
      CGPoint(x: -31, y: 12), CGPoint(x: -5, y: 4),
    ])
    tail.closeSubpath()
    _ = feather(tail)
    _ = feather(CGPath(ellipseIn: CGRect(x: -13, y: -5, width: 30, height: 10), transform: nil))
    for side: CGFloat in [-1, 1] {
      func sweptWing(_ reach: CGFloat) -> CGPath {
        let path = CGMutablePath()
        let y = side * reach
        path.move(to: CGPoint(x: 8, y: 0))
        path.addQuadCurve(to: CGPoint(x: -16, y: y), control: CGPoint(x: 14, y: y * 0.58))
        path.addQuadCurve(to: CGPoint(x: -8, y: 0), control: CGPoint(x: -3, y: y * 0.38))
        path.closeSubpath()
        return path
      }
      let poses: [CGFloat] = [
        34, 22, 7, 21, 34, 24, 9, 22, 34, 21, 8, 24, 34, 33, 32, 32, 33, 34, 34, 34, 34,
      ]
      let wing = feather(sweptWing(34))
      animate(wing, "path", poses.map(sweptWing), object.flap ?? 1.65)
    }
    let flight = CGMutablePath()
    flight.move(to: points[0])
    for i in stride(from: 1, to: points.count, by: 3) {
      flight.addCurve(to: points[i + 2], control1: points[i], control2: points[i + 1])
    }
    let glide = CAKeyframeAnimation(keyPath: "position")
    glide.path = flight
    glide.rotationMode = .rotateAuto
    glide.calculationMode = .paced
    glide.duration = duration
    glide.repeatCount = .infinity
    swallow.add(glide, forKey: "flight")
    animate(swallow, "transform.scale", [1, 0.85, 0.74, 0.88, 1].map { $0 * scale }, duration)

  } else {
    let bird = CALayer()
    scene.addSublayer(bird)
    let silhouette = scale < 0.6
    let plumage = CALayer()
    plumage.setAffineTransform(CGAffineTransform(scaleX: scale, y: scale))
    bird.addSublayer(plumage)
    let ink = object.color?.ns.cgColor ?? NSColor(red: 0.04, green: 0.15, blue: 0.26, alpha: 0.95).cgColor
    for side: CGFloat in [-1, 1] {
      let l = CAShapeLayer()
      l.fillColor = silhouette ? ink : NSColor.white.cgColor
      l.strokeColor = ink
      l.lineWidth = 3.2
      l.lineJoin = .round
      plumage.addSublayer(l)
      let poses: [CGFloat] = [
        0.88, 0.52, -0.58, -0.78, -0.15, 0.6, 0.88, 0.45, -0.65, -0.72, 0.1, 0.75, 0.91, 0.5, 0.18,
        0.12, 0.16, 0.21, 0.23, 0.32, 0.88,
      ]
      animate(l, "path", poses.map { wing(side, $0) }, object.flap ?? 3.1, object.phase ?? 0)
    }
    let body = CAShapeLayer()
    body.path = CGPath(ellipseIn: CGRect(x: -6, y: -5, width: 12, height: 14), transform: nil)
    body.fillColor = ink
    plumage.addSublayer(body)
    animate(bird, "position", points.map { NSValue(point: $0) }, duration)
    animate(
      bird, "transform.rotation.z", [0.05, 0.48, 0.25, -0.2, -0.44, -0.26, 0.13, 0.05], duration)
    animate(
      bird, "transform.scale", [1, 0.92, 0.8, 0.72, 0.77, 0.86, 0.98, 1],
      duration)
  }
}

extension Effect {
  func glide(in scene: CALayer, from a: CGPoint, to b: CGPoint, seconds: Double) {
    guard let image = NSImage(named: type.rawValue)?.cgImage(forProposedRect: nil, context: nil, hints: nil),
          let w = width else { return }
    let sprite = CALayer()
    sprite.contents = image
    sprite.minificationFilter = .trilinear
    sprite.bounds.size = CGSize(width: w, height: w * CGFloat(image.height) / CGFloat(image.width))
    scene.addSublayer(sprite)
    let p = phase ?? 0
    let lift = amplitude ?? 34
    let route = (0...48).map { index -> NSValue in
      let t = CGFloat(index) / 48
      return NSValue(point: CGPoint(x: a.x + (b.x - a.x) * t,
                                    y: a.y + (b.y - a.y) * t + lift * sin(4 * .pi * t)))
    }
    loop(sprite, "position", route, seconds, p)
    let bank = type == .airship ? 0.038 : 0.11
    loop(sprite, "transform.rotation.z", [bank, 0, -bank, 0, bank], seconds / 2, 2*p)
    loop(sprite, "opacity", [0, 1, 1, 1, 1, 1, 1, 0], seconds, p)
  }

  func wisp(in scene: CALayer, at origin: CGPoint, seconds: Double) {
    let spirit = CALayer()
    scene.addSublayer(spirit)
    let hue = color?.ns ?? .white
    let p = phase ?? 0
    let zoom = scale ?? 1
    spirit.setAffineTransform(CGAffineTransform(scaleX: zoom, y: zoom))
    for side: CGFloat in [-1, 1] {
      let wing = CAShapeLayer()
      let path = CGMutablePath()
      path.move(to: .zero)
      path.addQuadCurve(to: CGPoint(x: 30 * side, y: -24), control: CGPoint(x: 7 * side, y: -25))
      path.addQuadCurve(to: .zero, control: CGPoint(x: 26 * side, y: -1))
      wing.path = path
      wing.fillColor = hue.withAlphaComponent(0.85).cgColor
      wing.strokeColor = NSColor.white.cgColor
      spirit.addSublayer(wing)
      loop(wing, "transform.rotation.z", [0, side * 0.98, 0], flap ?? 0.48, p)
    }
    let core = CAGradientLayer()
    core.type = .radial
    core.startPoint = CGPoint(x: 0.5, y: 0.5)
    core.endPoint = CGPoint(x: 1, y: 1)
    core.frame = CGRect(x: -45, y: -45, width: 90, height: 90)
    core.colors = [NSColor.white.cgColor, NSColor.white.cgColor, hue.cgColor,
                   hue.withAlphaComponent(0).cgColor]
    core.locations = [0, 0.12, 0.19, 1]
    spirit.addSublayer(core)
    loop(core, "opacity", [0.68, 1, 0.68], 2.7, p)
    let drift = delta ?? CGPoint(x: 140, y: 60)
    let route = (0...64).map { k -> NSValue in
      let t = CGFloat(k) * .pi / 32
      return NSValue(point: CGPoint(x: origin.x + drift.x * sin(t),
                                    y: origin.y + drift.y * sin(2*t) + 12 * cos(5*t)))
    }
    loop(spirit, "position", route, seconds, p)
  }
}
