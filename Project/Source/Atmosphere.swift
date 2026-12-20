import Cocoa

func auroraCurtains(_ scene: CALayer, _ o: Effect, _ a: CGPoint, _ b: CGPoint, _ count: Int) {
  // Sample a folded curtain along its lower edge. Adjacent rays share a travelling phase.
  let mint = NSColor(srgbRed: 0.39, green: 1, blue: 0.78, alpha: 1)
  let blue = NSColor(srgbRed: 0.14, green: 0.88, blue: 1, alpha: 1)
  let period = o.period ?? 10
  for i in 0..<count {
    let u = CGFloat(i) / CGFloat(count - 1)
    let x = a.x + (b.x - a.x) * u
    let y = a.y + (b.y - a.y) * u - (o.amplitude ?? 35) * sin((o.frequency ?? 7) * u)
    let phase = Double(1 - u) + (o.phase ?? 0)
    let h = 260 + 95 * sin(u * 21) + 42 * cos(u * 63)
    let ray = CAGradientLayer()
    let tint = i % 5 == 0 ? blue : mint
    ray.colors = [
      tint.withAlphaComponent(0).cgColor, tint.withAlphaComponent(0.52).cgColor, tint.cgColor,
      tint.withAlphaComponent(0).cgColor,
    ]
    ray.locations = [0, 0.68, 0.86, 1]
    ray.startPoint = CGPoint(x: 0.5, y: 0)
    ray.endPoint = CGPoint(x: 0.5, y: 1)
    ray.anchorPoint = CGPoint(x: 0.5, y: 0.86)
    ray.bounds = CGRect(x: 0, y: 0, width: o.width ?? 14, height: h)
    ray.position = CGPoint(x: x, y: y)
    scene.addSublayer(ray)
    let strength = (0.18 + 0.16 * pow(sin(u * 38), 2)) * sin(.pi * u)
    loop(
      ray, "opacity", [0.015, strength * 0.3, strength, 0.02, strength * 0.5, 0.015], period, phase)
    loop(ray, "position.y", [y, y + 43, y - 32, y], 14, phase)
    loop(ray, "transform.scale.y", [0.6, 1.28, 0.85, 0.6], 8, phase)
    if let r = o.reflection {
      let reflection = CAGradientLayer()
      reflection.type = .radial
      reflection.startPoint = CGPoint(x: 0.5, y: 0.5)
      reflection.endPoint = CGPoint(x: 1, y: 1)
      reflection.colors = [tint.cgColor, tint.withAlphaComponent(0).cgColor]
      reflection.frame = CGRect(
        x: r[0].x + u * (r[1].x - r[0].x), y: r[0].y + u * (r[1].y - r[0].y), width: 110,
        height: 100)
      scene.addSublayer(reflection)
      loop(reflection, "opacity", [0, 0.04, 0.18, 0.01, 0.1, 0], period, phase)
      loop(reflection, "transform.scale.y", [0.35, 1, 0.35], 4, phase)
    }
  }
}

func meteor(_ scene: CALayer, from: CGPoint, to: CGPoint, period: Double) {
  let trail = CAGradientLayer()
  trail.bounds = CGRect(x: 0, y: 0, width: 196, height: 4)
  trail.colors = [NSColor.clear.cgColor, NSColor.white.cgColor]
  trail.startPoint = CGPoint(x: 0, y: 0.5)
  trail.endPoint = CGPoint(x: 1, y: 0.5)
  trail.setAffineTransform(CGAffineTransform(rotationAngle: atan2(to.y - from.y, to.x - from.x)))
  trail.shadowColor = NSColor.cyan.cgColor
  trail.shadowOpacity = 0.75
  trail.shadowRadius = 6
  scene.addSublayer(trail)
  let flight = CAKeyframeAnimation(keyPath: "position")
  flight.values = [NSValue(point: from), NSValue(point: to), NSValue(point: to)]
  flight.keyTimes = [0, 0.09, 1]
  let fade = CAKeyframeAnimation(keyPath: "opacity")
  fade.values = [0, 1, 0, 0]
  fade.keyTimes = [0, 0.035, 0.09, 1]
  flight.duration = period
  fade.duration = period
  let group = CAAnimationGroup()
  group.animations = [flight, fade]
  group.duration = period
  group.repeatCount = .infinity
  group.timeOffset = period - 3
  trail.add(group, forKey: "meteor")
}

func convoy(
  _ scene: CALayer, from: CGPoint, to: CGPoint, count: Int, duration: Double, scale: CGFloat
) {
  let dark = NSColor(srgbRed: 0.055, green: 0.085, blue: 0.13, alpha: 1)
  let metal = NSColor(srgbRed: 0.28, green: 0.36, blue: 0.45, alpha: 1)

  for i in 0..<count {
    let rover = CALayer()
    scene.addSublayer(rover)
    func part(
      _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ radius: CGFloat, _ color: NSColor
    ) -> CALayer {
      let layer = CALayer()
      layer.frame = CGRect(x: x, y: y, width: w, height: h)
      layer.cornerRadius = radius
      layer.backgroundColor = color.cgColor
      rover.addSublayer(layer)
      return layer
    }
    let shadow = part(-92, -6, 122, 10, 5, dark.withAlphaComponent(0.42))
    shadow.setAffineTransform(CGAffineTransform(rotationAngle: -0.07))
    _ = part(-31, -15, 64, 15, 7, dark)
    _ = part(-36, -35, 74, 24, 9, metal)
    _ = part(-31, -41, 49, 10, 4, dark)
    _ = part(-24, -44, 19, 4, 1, metal)
    _ = part(-18, -56, 2, 16, 1, dark)
    _ = part(-33, -33, 62, 12, 4, dark)
    _ = part(17, -31, 13, 7, 2, NSColor.lightGray)
    _ = part(-29, -37, 51, 2, 1, NSColor.white.withAlphaComponent(0.65))
    _ = part(-34, -22, 6, 4, 2, .systemOrange)
    let lamp = part(31, -22, 7, 5, 2, .white)
    lamp.shadowColor = NSColor.white.cgColor
    lamp.shadowOpacity = 1
    lamp.shadowRadius = 6
    let blink = part(-19, -57, 4, 4, 2, .systemRed)
    loop(blink, "opacity", [0, 1, 0, 0, 0], 3, Double(i) / 7)
    // Perspective projection of a constant speed traverse toward the vanishing point.
    var positions = [NSValue]()
    var scales = [CGFloat]()
    for k in 0...32 {
      let f = 1 / (1 + CGFloat(k) / 8)
      let x = to.x * (1 - f) + from.x * f
      let y = to.y * (1 - f) + from.y * f
      positions.append(NSValue(point: CGPoint(x: x, y: y)))
      scales.append(f * scale)
    }
    let phase = Double(i) / Double(count)

    loop(rover, "position", positions, duration, phase)
    loop(rover, "transform.scale", scales, duration, phase)
    loop(rover, "opacity", [1, 1, 1, 1, 1, 0.86, 0.5, 0], duration, phase)
  }
}

func skyLanterns(_ scene: CALayer, _ o: Effect, _ a: CGPoint, _ b: CGPoint, _ count: Int) {
  let duration = o.period ?? 36
  for i in 0..<count {
    let phase = Double(i) / Double(count) + (o.phase ?? 0)
    let seed = CGFloat(i) * 2.4
    let lantern = CALayer()
    scene.addSublayer(lantern)
    let glow = CAGradientLayer()
    glow.type = .radial
    glow.startPoint = CGPoint(x: 0.5, y: 0.5)
    glow.endPoint = CGPoint(x: 1, y: 1)
    glow.frame = CGRect(x: -76, y: -69, width: 152, height: 152)
    glow.colors = [NSColor.yellow.cgColor, NSColor.orange.withAlphaComponent(0.48).cgColor,
                   NSColor.orange.withAlphaComponent(0).cgColor]
    glow.locations = [0, 0.24, 1]
    lantern.addSublayer(glow)
    loop(glow, "opacity", [0.48, 0.92, 0.75, 1, 0.48], 2.9 + phase, phase)

    let paper = CAGradientLayer()
    paper.frame = CGRect(x: -15, y: -21, width: 30, height: 42)
    paper.cornerRadius = 9
    paper.colors = [NSColor(srgbRed: 0.86, green: 0.19, blue: 0.06, alpha: 1).cgColor,
                    NSColor.orange.cgColor, NSColor.white.cgColor, NSColor.orange.cgColor]
    paper.locations = [0, 0.5, 0.85, 1]
    lantern.addSublayer(paper)
    loop(paper, "transform.rotation.z", [-0.14, 0.09, -0.14], 5.3 + phase, phase)

    // Let each lantern drift on a separate breeze and recede as it climbs.
    let route = (0...16).map { k -> NSValue in
      let t = CGFloat(k) / 16
      let wind = 90 * sin(seed + t * 5) + 44 * sin(seed + t * 11)
      return NSValue(point: CGPoint(x: a.x + (b.x - a.x) * t + wind,
                                    y: a.y + (b.y - a.y) * t))
    }
    let size = (o.scale ?? 1) * (0.86 + 0.16 * cos(seed))
    loop(lantern, "position", route, duration, phase)
    loop(lantern, "transform", [1.0, 0.84, 0.58, 0.36].map { f in
      NSValue(caTransform3D: CATransform3DMakeScale(size * f, size * f, 1))
    }, duration, phase)
    loop(lantern, "opacity", [0, 1, 1, 1, 1, 0.85, 0], duration, phase)
  }
}
