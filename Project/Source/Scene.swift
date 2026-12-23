import Cocoa
import QuartzCore

func loop(_ layer: CALayer, _ key: String, _ values: [Any], _ seconds: Double, _ phase: Double = 0)
{
  let a = CAKeyframeAnimation(keyPath: key)
  a.values = values
  a.duration = seconds
  a.timeOffset = phase * seconds
  a.repeatCount = .infinity
  layer.add(a, forKey: key)
}

extension Effect {
  func draw(_ scene: CALayer) {
    let origin = at ?? .zero
    let region = CGRect(origin: origin, size: size ?? .zero)
    let tint = color?.ns ?? .white
    let drift = delta ?? .zero
    let points = path ?? []
    let total = count ?? 1
    let seconds = period ?? 10
    let start = phase ?? 0
    func sample() -> CGPoint {
      CGPoint(
        x: CGFloat.random(in: region.minX...region.maxX),
        y: CGFloat.random(in: region.minY...region.maxY))
    }
    let white = NSColor.white.cgColor
    func shape(_ path: CGPath, at point: CGPoint, stroke: CGFloat = 0) -> CAShapeLayer {
      let l = CAShapeLayer()
      l.path = path
      l.position = point
      l.fillColor = stroke > 0 ? nil : white
      l.strokeColor = stroke > 0 ? white : nil
      l.lineWidth = stroke
      l.lineCap = .round
      scene.addSublayer(l)
      return l
    }
    func glow(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ color: NSColor) -> CALayer {
      let g = CAGradientLayer()
      g.frame = CGRect(x: x - w / 2, y: y - h / 2, width: w, height: h)
      g.type = .radial
      g.startPoint = CGPoint(x: 0.5, y: 0.5)
      g.endPoint = CGPoint(x: 1, y: 1)
      g.colors = [color.cgColor, color.withAlphaComponent(0).cgColor]
      scene.addSublayer(g)
      return g
    }
    func ellipse(_ w: CGFloat, _ h: CGFloat, _ color: NSColor = .white) -> CAShapeLayer {
      let l = CAShapeLayer()
      l.path = CGPath(ellipseIn: CGRect(x: -w / 2, y: -h / 2, width: w, height: h), transform: nil)
      l.fillColor = color.cgColor
      scene.addSublayer(l)
      return l
    }

    switch type {
    case .fireflies, .snow, .smoke: particles(in: scene, region: region, count: total)
    case .train, .contrail: travel(in: scene, points: points, seconds: seconds)
    case .surf: shoreline(in: scene, from: points[0], to: points[1], seconds: seconds)
    case .clouds: cloudDrift(in: scene, region: region, count: total)
    case .tide: tide(in: scene, points: points, seconds: seconds)
    case .light:
      let g = glow(origin.x, origin.y, region.width, region.height, tint)
      loop(
        g, "opacity", fade ?? [0.02, 0.15, 0.35, 0.15, 0.02],
        Double.random(in: seconds...(maxPeriod ?? seconds)), start)
      if let d = swing {
        loop(g, "position.x", [origin.x - d, origin.x + d, origin.x - d], seconds + 7)
      }
    case .transit:
      for i in 0..<total {
        let g = glow(0, 0, size?.width ?? 25, size?.height ?? 16, tint)
        let p = Double(i) / Double(total)
        loop(g, "position", points.map { NSValue(point: $0) }, seconds, p)
        loop(g, "opacity", fade ?? [0, 1, 0.7, 1, 0], seconds, p)
        g.setAffineTransform(CGAffineTransform(rotationAngle: angle ?? 0))
      }
    case .meteor: meteor(scene, from: points[0], to: points[1], period: seconds)
    case .convoy:
      convoy(
        scene, from: points[0], to: points[1], count: total, duration: seconds, scale: scale ?? 1)
    case .aurora: auroraCurtains(scene, self, points[0], points[1], total)
    case .windmill: windmill(in: scene, at: origin, seconds: seconds)
    case .wisp: wisp(in: scene, at: origin, seconds: seconds)
    case .airship, .skywhale, .skydragon: glide(in: scene, from: points[0], to: points[1], seconds: seconds)
    case .cascade: cascade(in: scene, points: points, count: total, seconds: seconds)
    case .balloon:
      guard let image = NSImage(named: "balloon")?.cgImage(forProposedRect: nil, context: nil, hints: nil)
      else { return }
      let balloon = CALayer()
      balloon.contents = image
      balloon.minificationFilter = .trilinear
      let w = 100 * (scale ?? 1)
      balloon.bounds.size = CGSize(width: w, height: w * CGFloat(image.height) / CGFloat(image.width))
      scene.addSublayer(balloon)
      let a = points[0], b = points[1]
      let route = (0...32).map { i -> NSValue in
        let t = CGFloat(i) / 32
        let lift = (amplitude ?? 28) * sin(t * 4 * .pi)
        return NSValue(point: CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t + lift))
      }
      loop(balloon, "position", route, seconds, start)
      loop(balloon, "transform.rotation.z", [-0.045, 0.035, -0.045], 9, start)
      loop(balloon, "opacity", [0, 1, 1, 1, 1, 1, 1, 0], seconds, start)
    case .lanterns:
      skyLanterns(scene, self, points[0], points[1], total)
    case .sailboat:
      sailboats(in: scene, from: points[0], to: points[1], count: total, seconds: seconds)
    case .swallow, .bird: addFlight(to: scene, object: self, points: points)
    case .patch:
      guard let parent = scene.superlayer else { return }
      let sky = CALayer()
      sky.contents = parent.contents
      sky.frame = region
      let w = parent.bounds.width
      let h = parent.bounds.height
      sky.contentsRect = CGRect(
        x: (origin.x + drift.x) / w, y: (origin.y + drift.y) / h, width: region.width / w,
        height: region.height / h)
      sky.cornerRadius = 11
      sky.masksToBounds = true
      scene.addSublayer(sky)
    case .flecks, .water, .motes, .ripples:
      for i in 0..<total {
        let pos = sample()
        let water = type == .water
        let mote = type == .motes
        let ripple = type == .ripples
        let r = CGFloat.random(in: (mote ? 5 : 6)...16) * (scale ?? 1)
        let w = ripple ? CGFloat.random(in: 55...190) : (water ? r * 4 : r)
        let g = glow(pos.x, pos.y, w, ripple ? 5 : (water ? 6 : r), tint)
        let p = mote ? Double.random(in: 0...1) : Double(i) / Double(total)
        let range: ClosedRange<Double> = ripple ? 3...7 : (water ? 2...5 : (mote ? 3...9 : 4...10))
        let t = period.map { Double.random(in: $0...(maxPeriod ?? $0)) } ?? Double.random(in: range)
        let values: [Double] = ripple ? [0, 0.36, 0] : [0, 0.4, mote ? 1 : 0.95, 0.35, 0]
        loop(g, "opacity", values, t, p)
        if drift.x != 0 { loop(g, "position.x", [pos.x, pos.x + drift.x], t, p) }
        let dy = delta?.y ?? (ripple ? 25 : 0)
        if dy != 0 { loop(g, "position.y", [pos.y, pos.y + dy], t, p) }
      }
    case .rings:
      for i in 0..<total {
        let rect = CGRect(
          x: -region.width / 2, y: -region.height / 2, width: region.width, height: region.height)
        let ring = shape(CGPath(ellipseIn: rect, transform: nil), at: origin, stroke: stroke ?? 4)
        let p = Double(i) / Double(total)
        loop(ring, "transform.scale", [0.1, scale ?? 1], seconds, p)
        loop(ring, "opacity", [0, alpha ?? 0.9, 0], seconds, p)
      }
    case .stream:
      let path = CGMutablePath()
      path.move(to: points[0])
      path.addQuadCurve(to: points[2], control: points[1])
      let pattern = dash ?? [12, 33, 38, 29]
      for i in 0..<total {
        let line = shape(
          path, at: CGPoint(x: CGFloat(2 * i - total + 1) * 2, y: 0), stroke: stroke ?? 3)
        line.opacity = Float(alpha ?? 0.52)
        line.lineDashPattern = pattern.map { NSNumber(value: $0) }
        loop(
          line, "lineDashPhase", [0, -pattern.reduce(0, +)], seconds + Double(i) * 0.05,
          Double(i) / Double(total))
      }
    case .seaStars:
      for i in 0..<total {
        let y = sample().y
        let x = CGFloat.random(
          in: (origin.x + (i % 3 == 0 ? 0 : region.width * 560 / 1190))...region.maxX)
        let star = CGMutablePath()
        let r = CGFloat.random(in: 7...24)
        let h = i % 4 == 0 ? r * 1.4 : 2.8
        star.addLines(between: [
          CGPoint(x: -r, y: 0), CGPoint(x: -2, y: -2), CGPoint(x: 0, y: -h), CGPoint(x: 2, y: -2),
          CGPoint(x: r, y: 0), CGPoint(x: 2, y: 2), CGPoint(x: 0, y: h), CGPoint(x: -2, y: 2),
        ])
        let l = shape(star, at: CGPoint(x: x, y: y))
        let d = Double.random(in: 1.7...5.4)
        let p = Double.random(in: 0...1)
        loop(l, "opacity", [0, 0, 0.28, 1, 0.24, 0, 0, 0], d, p)
        loop(l, "transform.scale", [0.2, 1.3, 0.2], d, p)
        loop(l, "position.x", [x - 15, x + 15], d, p)
      }

    case .waves:
      for i in 0..<total {
        let pos = sample()
        let x = pos.x
        let y = pos.y
        let path = CGMutablePath()
        path.move(to: .zero)
        path.addCurve(
          to: CGPoint(x: 130, y: 0), control1: CGPoint(x: 50, y: -9), control2: CGPoint(x: 85, y: 8)
        )
        let line = shape(path, at: CGPoint(x: x, y: y), stroke: 3.5)
        let d = Double.random(in: 3...6)
        let p = Double(i) / Double(total)
        loop(line, "position.y", [y, y + 32], d, p)
        loop(line, "opacity", [0, 0.42, 0], d, p)
        loop(line, "transform.scale.x", [0.3, 1, 0.7], d, p)
      }

    case .sparkle:
      for i in 0..<total {
        let x = CGFloat.random(in: region.minX...region.maxX)
        let y = CGFloat.random(in: region.minY...region.maxY)
        let d = Double.random(in: 1.8...4.6)
        let p = Double.random(in: 0...1)
        let glint = ellipse(CGFloat.random(in: 12...48), 4)
        if i % 4 == 0 {
          let star = ellipse(3, 31)
          glint.addSublayer(star)
        }
        glint.position = CGPoint(x: x, y: y)
        loop(glint, "position.x", [x - 15, x + 15], d, p)
        loop(glint, "opacity", [0, 0.25, 1, 0.3, 0, 0, 0], d, p)
        loop(glint, "transform.scale", [0.3, 1.15, 0.3, 0.1], d, p)
      }

    case .breeze:
      for i in 0..<total {
        let x = CGFloat.random(in: region.minX...region.maxX)
        let y = CGFloat.random(in: region.minY...region.maxY)
        let d = Double.random(in: 4...10)
        let p = Double(i) / Double(total)
        let leaf = ellipse(CGFloat.random(in: 10...25), 6, tint)
        loop(leaf, "opacity", [0, 0.95, 0.84, 0], d, p)
        loop(leaf, "position.x", [x, x + 172, x + 410], d, p)
        loop(leaf, "position.y", [y, y - 70, y - 28, y - 105], d, p)
        loop(leaf, "transform.rotation.z", [0.2, 2.3, 3.7, 6.5], d, p)
        loop(leaf, "transform.scale.y", [1, 0.25, 1, 0.18, 1], d, p)
      }

    case .butterfly:
      let butterfly = CALayer()
      scene.addSublayer(butterfly)
      let wings = CALayer()
      butterfly.addSublayer(wings)
      for side: CGFloat in [-1, 1] {
        let upper = ellipse(19, 29, tint)
        upper.position = CGPoint(x: side * 11, y: -7)
        upper.setAffineTransform(CGAffineTransform(rotationAngle: side * 0.62))
        let lower = ellipse(15, 17, tint)
        lower.position = CGPoint(x: side * 8, y: 8)
        for wing in [upper, lower] {
          wing.strokeColor = NSColor.brown.cgColor
          wing.lineWidth = 1.6
          wings.addSublayer(wing)
        }
      }
      butterfly.addSublayer(ellipse(4, 22, .brown))
      loop(wings, "transform.scale.x", [0.12, 1, 0.12], flap ?? 0.31, start)
      loop(butterfly, "transform.rotation.z", [0.38, -0.24, -0.55, 0.14, 0.38], seconds, start)
      let route = (0...40).map { i -> NSValue in
        let t = CGFloat(i) * .pi / 20
        return NSValue(point: CGPoint(x: origin.x + 139 * sin(t),
                                      y: origin.y - 65 * sin(2 * t) + 18 * sin(5 * t)))
      }
      loop(butterfly, "position", route, seconds, start)
    case .beacon:
      let light = ellipse(15, 10, .yellow)
      light.position = origin
      light.shadowColor = NSColor.yellow.cgColor
      light.shadowOpacity = 1
      light.shadowRadius = 15
      loop(light, "opacity", [0, 0, 0, 1, 0, 0, 0, 0], seconds)
    }
  }
}
