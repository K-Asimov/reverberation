import Cocoa

extension Effect {
  func particles(in scene: CALayer, region: CGRect, count: Int) {
    let breeze = delta ?? .zero
    let hue =
      color?.ns
      ?? (type == .fireflies ? NSColor(srgbRed: 0.74, green: 1, blue: 0.28, alpha: 1) : .white)
    for i in 0..<count {
      let phase = Double(i) / Double(count)
      let z = CGFloat.random(in: 0...1)
      let radius = (scale ?? 1) * (1.5 + z * z * 4)
      let p = CAGradientLayer()
      p.type = .radial
      p.startPoint = CGPoint(x: 0.5, y: 0.5)
      p.endPoint = CGPoint(x: 1, y: 1)
      scene.addSublayer(p)
      let clear = hue.withAlphaComponent(0).cgColor
      p.colors = [hue.cgColor, clear]
      let d = period ?? 10
      let x = CGFloat.random(in: region.minX...region.maxX)
      let y = CGFloat.random(in: region.minY...region.maxY)
      let wander = CGFloat.random(in: -1...1)
      switch type {
      case .fireflies:
        p.bounds.size = CGSize(width: radius * 12, height: radius * 12)
        p.colors = [NSColor.white.cgColor, hue.cgColor, hue.withAlphaComponent(0.3).cgColor, clear]
        p.locations = [0, 0.09, 0.19, 1]
        let dx = breeze.x * (0.45 + z)
        let dy = breeze.y * (0.5 + z)
        let drift = d * Double.random(in: 0.85...1.4)
        loop(
          p, "position.x", [x, x + dx * 0.4, x + dx, x + dx * 0.67, x, x - dx * 0.6, x], drift,
          phase)
        loop(p, "position.y", [y, y - dy, y + dy * wander, y + dy, y], drift * 0.71, phase)
        loop(
          p, "opacity", [0.03, 0.16, 1, 0.62, 0.07, 0.38, 0.03], Double.random(in: 2.5...6.5), phase
        )
      case .snow:
        let fall = d / (0.65 + z * 1.6)
        p.bounds.size = CGSize(width: radius * 2.8, height: radius * 3.2)
        p.colors = [hue.cgColor, hue.withAlphaComponent(0.8).cgColor, clear]
        p.locations = [0, 0.29, 1]
        p.opacity = Float(0.3 + z * 0.63)
        loop(p, "position.y", [region.minY, region.maxY], fall, phase)
        loop(
          p, "position.x",
          [x, x + breeze.x * 0.4 + 42 * wander, x + breeze.x * 0.6 - 36 * wander, x + breeze.x],
          fall, phase)
      case .smoke:
        let w = width ?? 50
        p.bounds.size = CGSize(width: w, height: w)
        let a = region.origin
        loop(
          p, "position.x",
          [
            a.x, a.x + breeze.x * 0.1, a.x + breeze.x * 0.47 + 18 * wander,
            a.x + breeze.x + 45 * wander,
          ], d, phase)
        loop(p, "position.y", [a.y, a.y + breeze.y], d, phase)
        loop(p, "transform.scale", [0.32, 1.3, 2.2, 3.5], d, phase)
        loop(p, "opacity", [0, 0.19, 0.11, 0.04, 0], d, phase)
      default: break
      }
    }
  }

  func travel(in scene: CALayer, points: [CGPoint], seconds: Double) {
    // Sample a single curve for the jet and both ends of its fading wake.
    func point(_ t: CGFloat) -> CGPoint {
      let q = 1 - t
      let weights = [q * q * q, 3 * t * q * q, 3 * t * t * q, t * t * t]
      var result = CGPoint.zero
      for i in 0..<4 {
        result.x += weights[i] * points[i].x
        result.y += weights[i] * points[i].y
      }
      return result
    }
    let route = CGMutablePath()
    route.move(to: points[0])
    route.addCurve(to: points[3], control1: points[1], control2: points[2])
    let jet = type == .contrail
    let duration = seconds * (jet ? 0.73 : 0.53)
    let start = (phase ?? 0) * seconds
    let vehicle = CALayer()
    scene.addSublayer(vehicle)
    if jet {
      let line = CAShapeLayer()
      line.path = route
      line.fillColor = nil
      line.strokeColor = (color?.ns ?? NSColor.systemPink).cgColor
      line.lineWidth = width ?? 6
      line.lineCap = .round
      line.shadowColor = NSColor.systemPink.cgColor
      line.shadowOpacity = 0.95
      line.shadowRadius = 8
      scene.insertSublayer(line, at: 0)
      let steps = 96
      var trails = [CGPath]()
      var centers = [NSValue]()
      var headings = [CGFloat]()
      for i in 0...steps {
        let time = CGFloat(i) / CGFloat(steps)
        let head = min(1, time / 0.73)
        let tail = max(0, (time - 0.27) / 0.73)
        let curve = CGMutablePath()
        curve.move(to: point(tail))
        for j in 1...48 {
          curve.addLine(to: point(tail + (head - tail) * CGFloat(j) / 48))
        }
        trails.append(curve)
        let p = point(head)
        let before = point(head - 0.001)
        centers.append(NSValue(point: p))
        headings.append(atan2(p.y - before.y, p.x - before.x))
      }
      loop(line, "path", trails, seconds, phase ?? 0)
      loop(vehicle, "position", centers, seconds, phase ?? 0)
      loop(vehicle, "transform.rotation.z", headings, seconds, phase ?? 0)
      loop(line, "opacity", [0, 0.65, 0.93, 0.92, 0.78, 0.28, 0], seconds, phase ?? 0)
      let wing = CGMutablePath()
      wing.addLines(between: [
        CGPoint(x: 19, y: 0), CGPoint(x: 14, y: -2), CGPoint(x: 5, y: -2), CGPoint(x: -5, y: -20),
        CGPoint(x: -8, y: -20), CGPoint(x: -2, y: -2), CGPoint(x: -13, y: -1.6),
        CGPoint(x: -18, y: -7), CGPoint(x: -20, y: -7), CGPoint(x: -18, y: 0),
        CGPoint(x: -20, y: 7), CGPoint(x: -18, y: 7), CGPoint(x: -13, y: 1.6), CGPoint(x: -2, y: 2),
        CGPoint(x: -8, y: 20), CGPoint(x: -5, y: 20), CGPoint(x: 5, y: 2), CGPoint(x: 14, y: 2),
      ])
      wing.closeSubpath()
      let body = CAShapeLayer()
      body.path = wing
      body.fillColor = NSColor.white.cgColor
      vehicle.addSublayer(body)
    } else {
      // Local +x follows the track to the left. Keep the wheels on its upper edge.
      for car in 0..<3 {
        let body = CALayer()
        body.frame = CGRect(x: -CGFloat(car) * 86 - 82, y: 0, width: 84, height: 25)
        body.cornerRadius = car == 0 ? 11 : 5
        body.backgroundColor = NSColor(white: 0.96, alpha: 1).cgColor
        body.masksToBounds = true
        vehicle.addSublayer(body)
        let stripe = CALayer()
        stripe.frame = CGRect(x: 0, y: 4, width: 84, height: 4)
        stripe.backgroundColor = NSColor.systemBlue.cgColor
        body.addSublayer(stripe)
        for i in 0..<6 {
          let window = CALayer()
          window.frame = CGRect(x: CGFloat(i) * 14 + 2, y: 10, width: 12, height: 10)
          window.cornerRadius = 2
          window.backgroundColor = NSColor(srgbRed: 0.09, green: 0.21, blue: 0.38, alpha: 1).cgColor
          body.addSublayer(window)
        }
      }
    }
    let move = CAKeyframeAnimation(keyPath: "position")
    move.path = route
    move.calculationMode = .paced
    move.rotationMode = .rotateAuto
    move.duration = duration
    let fade = CAKeyframeAnimation(keyPath: "opacity")
    fade.values = [0, 1, 1, 0]
    fade.keyTimes = jet ? [0, 0.04, 0.97, 1] : [0, 0.08, 0.62, 1]
    fade.duration = duration
    let size = CABasicAnimation(keyPath: "transform.scale")
    size.fromValue = (scale ?? 1) * (jet ? 0.5 : 1.15)
    size.toValue = (scale ?? 1) * (jet ? 1.42 : 0.46)
    size.duration = duration
    let g = CAAnimationGroup()
    vehicle.opacity = 0
    g.animations = jet ? [fade, size] : [move, fade, size]
    g.duration = seconds
    g.repeatCount = .infinity
    g.timeOffset = start
    vehicle.add(g, forKey: "journey")
  }
}

extension Effect {
  // Shared wave fronts. Perspective makes each crest spread out toward the viewer.
  func shoreline(in scene: CALayer, from a: CGPoint, to b: CGPoint, seconds: Double) {
    let hue = color?.ns ?? .cyan
    let n = count ?? 3
    let reach = amplitude ?? 360
    let thickness = width ?? 9
    let frames = 36
    for wave in 0..<n {
      let paths: [CGPath] = (0...frames).map { frame in
        let time = CGFloat(frame % frames) * 2 * .pi / CGFloat(frames)
        let curve = CGMutablePath()
        for j in 0...128 {
          let z = CGFloat(j) / 128
          let swell = sin(time - 3 * z) + 0.18 * sin(3 * time - 13 * z)
          let foam =
            43 * sin(23 * z - 2 * time) + 24 * cos(41 * z + time) + 17 * sin(112 * z - 4 * time)
          let offset = (reach * swell + foam) * z
          let x = a.x + (b.x - a.x) * z + offset + CGFloat(wave) * z * 210
          let y = a.y + (b.y - a.y) * z
          let point = CGPoint(x: x, y: y)
          if j == 0 { curve.move(to: point) } else { curve.addLine(to: point) }
        }
        return curve
      }
      let wavePhase = Double(wave) * 0.043
      for (w, alpha) in [
        (thickness * 9, 0.14), (thickness * 3, 0.32), (thickness, 0.98), (thickness * 0.31, 1.0),
      ] {
        let crest = CAShapeLayer()
        crest.fillColor = nil
        crest.lineJoin = .round
        crest.strokeColor = w < thickness ? NSColor.white.cgColor : hue.cgColor
        crest.lineWidth = w
        crest.path = paths[0]
        if w == thickness { crest.lineDashPattern = [32, 2, 13, 1, 5, 3] }
        if w < thickness { crest.lineDashPattern = [18, 5, 7, 13, 3, 8] }
        scene.addSublayer(crest)
        loop(crest, "path", paths, seconds, wavePhase)
        let brightness = alpha / (1 + Double(wave) * 0.55)
        loop(
          crest, "opacity", [brightness * 0.75, brightness, brightness * 0.38, brightness * 0.75],
          seconds, wavePhase)
        if w <= thickness { loop(crest, "lineDashPhase", [0, w < thickness ? -54 : -56], 1.8) }
      }
    }
  }

  // Soft multi-puff cloud banks drifting across the sky.
  func cloudDrift(in scene: CALayer, region: CGRect, count: Int) {
    let tint = color?.ns ?? .white
    let shade = color == .ice || color == .cyan
      ? NSColor(srgbRed: 0.08, green: 0.16, blue: 0.34, alpha: 1)
      : NSColor(srgbRed: 0.34, green: 0.22, blue: 0.42, alpha: 1)
    let move = delta ?? CGPoint(x: 440, y: 0)
    let seconds = period ?? 15
    let peak = Double(alpha ?? 0.52)
    let sizeScale = scale ?? 1
    let n = max(2, count)
    for i in 0..<n {
      let u = CGFloat(i) / CGFloat(n)
      let cw = region.width * (0.30 + 0.16 * sin(u * 9.3 + 1.1).magnitude) * sizeScale
      let ch = region.height * (0.20 + 0.12 * cos(u * 7.1 + 0.5).magnitude) * sizeScale
      let cloud = CALayer()
      cloud.bounds = CGRect(x: 0, y: 0, width: cw, height: ch)
      // Subtle under-shadow so clouds read cleanly against bright sunset skies too.
      let shadowPuffs: [(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)] = [
        (0.50, 0.66, 0.76, 0.58, 0.42),
        (0.32, 0.68, 0.54, 0.48, 0.34),
        (0.68, 0.68, 0.54, 0.48, 0.34),
      ]
      for (px, py, pw, ph, strength) in shadowPuffs {
        let puff = CAGradientLayer()
        puff.type = .radial
        puff.frame = CGRect(
          x: (px - pw / 2) * cw, y: (py - ph / 2) * ch,
          width: pw * cw, height: ph * ch)
        puff.startPoint = CGPoint(x: 0.5, y: 0.5)
        puff.endPoint = CGPoint(x: 1, y: 1)
        puff.colors = [
          shade.withAlphaComponent(strength).cgColor,
          shade.withAlphaComponent(strength * 0.35).cgColor,
          shade.withAlphaComponent(0).cgColor,
        ]
        puff.locations = [0, 0.48, 1]
        cloud.addSublayer(puff)
      }
      // Build a wispy horizontal cloud silhouette from overlapping radial puffs.
      let puffs: [(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)] = [
        (0.50, 0.48, 0.72, 0.72, 0.82),
        (0.31, 0.54, 0.56, 0.60, 0.68),
        (0.69, 0.52, 0.58, 0.62, 0.66),
        (0.45, 0.34, 0.48, 0.54, 0.64),
        (0.60, 0.38, 0.44, 0.50, 0.56),
        (0.18, 0.60, 0.42, 0.42, 0.44),
        (0.84, 0.58, 0.42, 0.42, 0.42),
      ]
      for (px, py, pw, ph, strength) in puffs {
        let puff = CAGradientLayer()
        puff.type = .radial
        puff.frame = CGRect(
          x: (px - pw / 2) * cw, y: (py - ph / 2) * ch,
          width: pw * cw, height: ph * ch)
        puff.startPoint = CGPoint(x: 0.5, y: 0.5)
        puff.endPoint = CGPoint(x: 1, y: 1)
        puff.colors = [
          tint.withAlphaComponent(strength).cgColor,
          tint.withAlphaComponent(strength * 0.45).cgColor,
          tint.withAlphaComponent(0).cgColor,
        ]
        puff.locations = [0, 0.44, 1]
        cloud.addSublayer(puff)
      }
      let baseX = region.minX + region.width * (0.14 + 0.72 * ((u * 1.618).truncatingRemainder(dividingBy: 1)))
      let baseY = region.minY + region.height * (0.16 + 0.68 * u)
      let from = CGPoint(x: baseX - move.x * 0.5, y: baseY - move.y * 0.5)
      let to = CGPoint(x: baseX + move.x * 0.5, y: baseY + move.y * 0.5)
      cloud.position = from
      scene.addSublayer(cloud)
      let p = (Double(i) / Double(n) + (phase ?? 0)).truncatingRemainder(dividingBy: 1)
      let d = seconds * (0.88 + 0.24 * Double((i * 3) % n) / Double(n))
      loop(cloud, "position", [NSValue(point: from), NSValue(point: to)], d, p)
      loop(cloud, "opacity", [0, peak * 0.85, peak, peak * 0.85, 0], d, p)
    }
  }

  // Rolling shoreline waves: soft feathered water wash + organic foam puffs gliding continuously onto shore.
  func tide(in scene: CALayer, points: [CGPoint], seconds: Double) {
    let foam = color?.ns ?? NSColor(srgbRed: 1, green: 0.97, blue: 0.92, alpha: 1)
    let wash = color == .cyan || color == .ice
      ? NSColor(srgbRed: 0.26, green: 0.72, blue: 0.95, alpha: 1)
      : (color == .sun
        ? NSColor(srgbRed: 1.0, green: 0.80, blue: 0.54, alpha: 1)
        : NSColor(srgbRed: 0.45, green: 0.84, blue: 0.90, alpha: 1))
    let move = delta ?? CGPoint(x: 240, y: 80)
    let thickness = width ?? 20
    let peak = Double(alpha ?? 0.85)
    let n = max(2, count ?? 4)
    let moveLen = max(1, hypot(move.x, move.y))
    let nx = move.x / moveLen
    let ny = move.y / moveLen

    func point(at u: CGFloat) -> CGPoint {
      let scaled = u * CGFloat(points.count - 1)
      let idx = min(points.count - 2, max(0, Int(scaled)))
      let t = scaled - CGFloat(idx)
      let p0 = points[max(0, idx - 1)]
      let p1 = points[idx]
      let p2 = points[idx + 1]
      let p3 = points[min(points.count - 1, idx + 2)]
      let t2 = t * t
      let t3 = t2 * t
      let x = 0.5 * ((2 * p1.x) + (-p0.x + p2.x) * t
        + (2 * p0.x - 5 * p1.x + 4 * p2.x - p3.x) * t2
        + (-p0.x + 3 * p1.x - 3 * p2.x + p3.x) * t3)
      let y = 0.5 * ((2 * p1.y) + (-p0.y + p2.y) * t
        + (2 * p0.y - 5 * p1.y + 4 * p2.y - p3.y) * t2
        + (-p0.y + 3 * p1.y - 3 * p2.y + p3.y) * t3)
      return CGPoint(x: x, y: y)
    }

    for wave in 0..<n {
      let holder = CALayer()
      scene.addSublayer(holder)
      let seed = Double(wave) * 1.91

      // 1) Soft trailing water sheen behind the breaking foam (no hard stroke edge).
      let washCount = 16
      for j in 0...washCount {
        let u = CGFloat(j) / CGFloat(washCount)
        let pt = point(at: u)
        let next = point(at: min(1, u + 0.03))
        let prev = point(at: max(0, u - 0.03))
        let ang = atan2(next.y - prev.y, next.x - prev.x)
        let depth = 0.42 + 0.58 * u
        let rw = thickness * (5.2 + 1.8 * sin(u * 13 + CGFloat(seed))) * depth
        let rh = thickness * (3.0 + 0.9 * cos(u * 17 + CGFloat(seed))) * depth
        let sheen = CAGradientLayer()
        sheen.type = .radial
        sheen.bounds = CGRect(x: 0, y: 0, width: rw, height: rh)
        sheen.position = CGPoint(
          x: pt.x - nx * thickness * 1.3 * depth,
          y: pt.y - ny * thickness * 1.3 * depth)
        sheen.setAffineTransform(CGAffineTransform(rotationAngle: ang))
        sheen.startPoint = CGPoint(x: 0.5, y: 0.5)
        sheen.endPoint = CGPoint(x: 1, y: 1)
        sheen.colors = [
          wash.withAlphaComponent(0.36).cgColor,
          wash.withAlphaComponent(0.14).cgColor,
          wash.withAlphaComponent(0).cgColor,
        ]
        sheen.locations = [0, 0.5, 1]
        holder.addSublayer(sheen)
      }

      // 2) Organic foaming crest made of soft overlapping radial foam puffs.
      let foamCount = 34
      for j in 0...foamCount {
        let u = CGFloat(j) / CGFloat(foamCount)
        let pt = point(at: u)
        let next = point(at: min(1, u + 0.025))
        let prev = point(at: max(0, u - 0.025))
        let ang = atan2(next.y - prev.y, next.x - prev.x)
        let depth = 0.38 + 0.62 * u
        let wobble = (8 * sin(u * 23 + CGFloat(seed)) + 5 * cos(u * 41 - CGFloat(seed))) * depth
        let fw = thickness * (2.6 + 1.4 * abs(sin(u * 19 + CGFloat(seed)))) * depth
        let fh = thickness * (0.95 + 0.65 * abs(cos(u * 31 + CGFloat(seed)))) * depth
        let puff = CAGradientLayer()
        puff.type = .radial
        puff.bounds = CGRect(x: 0, y: 0, width: fw, height: fh)
        puff.position = CGPoint(x: pt.x + nx * wobble, y: pt.y + ny * wobble)
        puff.setAffineTransform(CGAffineTransform(rotationAngle: ang))
        puff.startPoint = CGPoint(x: 0.5, y: 0.5)
        puff.endPoint = CGPoint(x: 1, y: 1)
        let edgeFade = sin(u * .pi)
        let strength = (0.58 + 0.34 * edgeFade)
        puff.colors = [
          NSColor.white.withAlphaComponent(strength).cgColor,
          foam.withAlphaComponent(strength * 0.52).cgColor,
          foam.withAlphaComponent(0).cgColor,
        ]
        puff.locations = [0, 0.42, 1]
        holder.addSublayer(puff)
      }

      // Continuous one-way wash from sea onto shore, slowing as it dissolves into the sand.
      let wavePhase = (Double(wave) / Double(n) + (phase ?? 0)).truncatingRemainder(dividingBy: 1)
      let p0 = CGPoint(x: -move.x * 0.55, y: -move.y * 0.55)
      let p1 = CGPoint(x: -move.x * 0.08, y: -move.y * 0.08)
      let p2 = CGPoint(x: move.x * 0.28, y: move.y * 0.28)
      let p3 = CGPoint(x: move.x * 0.45, y: move.y * 0.45)
      loop(holder, "position", [
        NSValue(point: p0), NSValue(point: p1), NSValue(point: p2), NSValue(point: p3),
      ], seconds, wavePhase)
      loop(holder, "opacity", [0, 0.55 * peak, 0.95 * peak, 0.78 * peak, 0], seconds, wavePhase)
    }
  }
}

extension Effect {
  // The waterline is the local origin. Increase both speed and apparent size toward shore.
  func sailboats(in scene: CALayer, from a: CGPoint, to b: CGPoint, count: Int, seconds: Double) {
    guard let image = NSImage(named: "clipper")?.cgImage(forProposedRect: nil, context: nil, hints: nil)
    else { return }
    let width: CGFloat = 156
    let height = width * CGFloat(image.height) / CGFloat(image.width)
    for i in 0..<count {
      let p = Double(i) / Double(count) + (phase ?? 0)
      let boat = CALayer()
      scene.addSublayer(boat)

      // Foam fans out from the bow along the two sides of the hull.
      for side: CGFloat in [-1, 1] {
        for j in 0..<3 {
          let foam = CAShapeLayer()
          let path = CGMutablePath()
          path.move(to: CGPoint(x: 13, y: -2))
          path.addQuadCurve(to: CGPoint(x: -38 + side * 86, y: -58 - CGFloat(j * 4)),
                            control: CGPoint(x: 8 + side * 52, y: 1 - CGFloat(j * 3)))
          foam.path = path
          foam.fillColor = nil
          foam.strokeColor = (color?.ns ?? .white).cgColor
          foam.lineWidth = 2.4
          foam.lineCap = .round
          foam.lineDashPattern = [4, 3, 1, 2, 7, 3]
          boat.addSublayer(foam)
          let offset = p + Double(j) / 3
          loop(foam, "lineDashPhase", [20, 0], 1.3, offset)
          loop(foam, "opacity", [0.12, 0.66, 0.12], 2.1, offset)
        }
      }

      // Reflect horizontal strips of the actual hull and sails in the ripples.
      for j in 0..<12 {
        let strip = CALayer()
        strip.contents = image
        strip.minificationFilter = .trilinear
        strip.contentsRect = CGRect(x: 0, y: 1 - CGFloat(j + 1) / 12, width: 1, height: 1.0 / 12)
        strip.bounds.size = CGSize(width: width, height: 4.5)
        strip.position.y = CGFloat(j * 5) + 1
        strip.setAffineTransform(CGAffineTransform(scaleX: 1, y: -1))
        strip.opacity = Float(12 - j) * 0.036
        boat.addSublayer(strip)
        let dx = CGFloat(j + 1) * 0.78
        loop(strip, "position.x", [-dx, dx, -dx], 1.9, p + Double(j) * 0.27)
      }
      let ship = CALayer()
      ship.contents = image
      ship.minificationFilter = .trilinear
      ship.bounds.size = CGSize(width: width, height: height)
      ship.anchorPoint = CGPoint(x: 0.5, y: 0.98)
      boat.addSublayer(ship)
      loop(ship, "transform.rotation.z", [-0.024, 0.018, -0.024], 5.4, p)
      loop(ship, "position.y", [-1.5, 1.5, -1.5], 3.6, p)
      let depth: [CGFloat] = [0, 0.14, 0.33, 0.61, 1]
      loop(boat, "position", depth.map { t in
        NSValue(point: CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t))
      }, seconds, p)
      loop(boat, "transform", depth.map { t in
        let factor = (0.22 + t) * (scale ?? 1)
        return NSValue(caTransform3D: CATransform3DMakeScale(factor, factor, 1))
      }, seconds, p)
      loop(boat, "opacity", [0, 1, 1, 1, 1, 1, 1, 1, 0], seconds, p)
    }
  }
}

extension Effect {
  // Tapered washes move along the painted fall. The lip and the spray stay in place.
  func cascade(in scene: CALayer, points: [CGPoint], count: Int, seconds: Double) {
    let span = width ?? 80
    let a = points[0], b = points[1], c = points[2]
    for i in 0..<count {
      let u = (CGFloat(i) + 0.5) / CGFloat(count)
      let p = (Double(i) * 0.618).truncatingRemainder(dividingBy: 1)
      let duration = seconds * (0.84 + p * 0.32)
      let w = min(span, max(6, span * 3.5 / CGFloat(count))) * (0.8 + p * 0.45)
      let wash = CAGradientLayer()
      wash.type = .radial
      wash.startPoint = CGPoint(x: 0.5, y: 0.5)
      wash.endPoint = CGPoint(x: 1, y: 1)
      wash.bounds.size = CGSize(width: w, height: min(88, w * 3.7))
      let hue = i % 4 == 0 ? NSColor(srgbRed: 0.18, green: 0.72, blue: 0.79, alpha: 1) : .white
      wash.colors = [hue.cgColor, hue.withAlphaComponent(0.45).cgColor,
                     hue.withAlphaComponent(0).cgColor]
      scene.addSublayer(wash)
      var positions = [NSValue]()
      var angles = [CGFloat]()
      for k in 0...12 {
        let time = CGFloat(k) / 12
        let t = 0.46 * time + 0.54 * time * time
        let q = 1 - t
        let x = q*q*a.x + 2*q*t*b.x + t*t*c.x + (u - 0.5) * span
        let y = q*q*a.y + 2*q*t*b.y + t*t*c.y
        positions.append(NSValue(point: CGPoint(x: x, y: y)))
        angles.append(-atan2(q*(b.x-a.x) + t*(c.x-b.x), q*(b.y-a.y) + t*(c.y-b.y)))
      }
      loop(wash, "position", positions, duration, p)
      loop(wash, "transform.rotation.z", angles, duration, p)
      loop(wash, "opacity", [0, 0.48, 0.32, 0.41, 0.19, 0], duration, p)
    }
  }

  func windmill(in scene: CALayer, at hub: CGPoint, seconds: Double) {
    let r = width ?? 68
    let rotor = CALayer()
    rotor.position = hub
    scene.addSublayer(rotor)
    let wood = NSColor(srgbRed: 0.29, green: 0.19, blue: 0.17, alpha: 1).cgColor
    for i in 0..<4 {
      let sail = CAShapeLayer()
      let cloth = CGMutablePath()
      cloth.addLines(between: [CGPoint(x: 0, y: 0), CGPoint(x: r, y: 0),
                               CGPoint(x: r - 2, y: -14), CGPoint(x: 17, y: -7),
                               CGPoint(x: 17, y: 0)])
      cloth.closeSubpath()
      sail.path = cloth
      sail.fillColor = NSColor(srgbRed: 1, green: 0.88, blue: 0.64, alpha: 1).cgColor
      sail.strokeColor = wood
      sail.lineWidth = 2.5
      sail.setAffineTransform(CGAffineTransform(rotationAngle: CGFloat(i) * .pi / 2))
      rotor.addSublayer(sail)
    }
    let axle = CAShapeLayer()
    axle.path = CGPath(ellipseIn: CGRect(x: -6, y: -6, width: 12, height: 12), transform: nil)
    axle.fillColor = wood
    rotor.addSublayer(axle)
    loop(rotor, "transform.rotation.z", [0, 2 * Double.pi], seconds)
  }
}
