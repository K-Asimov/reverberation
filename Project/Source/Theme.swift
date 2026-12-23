import Cocoa

struct Theme: Decodable {
  let order: Int
  let title, image, track, song, icon: String
  let titleEn, songEn: String?
  var displayTitle: String { L10n.korean ? title : (titleEn ?? title) }
  var displaySong: String { L10n.korean ? song : (songEn ?? song) }
  let video: String?
  var videoURL: URL? {
    video.flatMap { Bundle.main.url(forResource: $0, withExtension: "mp4") }
  }
  let waves, wide: Bool
  let canvasHeight: CGFloat?
  var canvasSize: CGSize {
    wide ? CGSize(width: 1920, height: 1080) : CGSize(width: 1440, height: canvasHeight ?? 2560)
  }
  let objects: [Effect]

  static func load() throws -> [Theme] {
    let files = Bundle.main.urls(forResourcesWithExtension: "json", subdirectory: "Scenes") ?? []
    guard !files.isEmpty else { throw CocoaError(.fileNoSuchFile) }
    return try files.map { url in
      do {
        let t = try JSONDecoder().decode(Theme.self, from: Data(contentsOf: url))
        guard t.canvasSize.height > 0, t.video == nil || t.videoURL != nil,
          Bundle.main.url(forResource: t.track, withExtension: "m4a") != nil,
          ["jpg", "png"].contains(where: {
            Bundle.main.url(forResource: t.image, withExtension: $0) != nil
          })
        else { throw CocoaError(.fileNoSuchFile) }
        for (index, o) in t.objects.enumerated() where !o.valid {
          throw NSError(domain: "objects[\(index)] \(o.type)", code: 1)
        }
        guard let titleEn = t.titleEn, !titleEn.isEmpty, let songEn = t.songEn, !songEn.isEmpty
        else { throw NSError(domain: "\(t.image) English title/song", code: 1) }
        return t
      } catch {
        NSLog("%@: %@", url.lastPathComponent, String(describing: error))
        throw error
      }
    }.sorted { $0.order < $1.order }
  }

  func render() -> CALayer {
    let scene = CALayer()
    scene.bounds.size = canvasSize
    scene.anchorPoint = .zero
    scene.contents = NSImage(named: image)?.cgImage(forProposedRect: nil, context: nil, hints: nil)
    scene.minificationFilter = .trilinear
    for o in objects where o.enabled != false {
      let layer = CALayer()
      layer.name = o.type.rawValue
      layer.speed = Float(o.speed ?? 1)
      layer.opacity = Float(o.opacity ?? 1)
      layer.position = o.offset ?? .zero
      scene.addSublayer(layer)
      o.draw(layer)
    }
    return scene
  }
}

struct Effect: Decodable {
  enum Kind: String, Decodable {
    case windmill, airship, skywhale, skydragon, wisp, cascade
    case balloon, lanterns, sailboat, fireflies, snow, smoke, train, contrail, surf, clouds, tide
    case light, transit, meteor, convoy, aurora, flecks, water, motes, ripples
    case seaStars, waves, sparkle, breeze, butterfly, stream, rings, beacon, patch, bird, swallow
  }
  enum Tint: String, Decodable {
    case white, cyan, gold, ice, mint, red, sun, amber, pink, yellow
    case ivory, honey, blush, seafoam
    var ns: NSColor {
      switch self {
      case .white: return .white
      case .ivory: return NSColor(srgbRed: 1, green: 0.97, blue: 0.86, alpha: 1)
      case .honey: return NSColor(srgbRed: 1, green: 0.76, blue: 0.34, alpha: 1)
      case .blush: return NSColor(srgbRed: 1, green: 0.68, blue: 0.65, alpha: 1)
      case .seafoam: return NSColor(srgbRed: 0.45, green: 0.98, blue: 0.87, alpha: 1)
      case .cyan: return NSColor(srgbRed:0,green:0.78,blue:1,alpha:1)
      case .red: return .red
      case .yellow: return .systemYellow
      case .mint: return .systemMint
      case .gold: return NSColor(srgbRed: 1, green: 0.79, blue: 0.48, alpha: 1)
      case .ice: return NSColor(srgbRed: 0.62, green: 0.92, blue: 1, alpha: 1)
      case .sun: return NSColor(red: 1, green: 0.81, blue: 0.5, alpha: 1)
      case .amber: return NSColor(red: 1, green: 0.86, blue: 0.5, alpha: 1)
      case .pink: return NSColor(red: 1, green: 0.84, blue: 0.9, alpha: 1)
      }
    }
  }
  let type: Kind
  let enabled: Bool?
  let at, delta, offset: CGPoint?
  let size: CGSize?
  let path, reflection: [CGPoint]?
  let color: Tint?
  let count: Int?
  let speed, opacity, period, maxPeriod, phase, flap: Double?
  let scale, stroke, alpha, swing, angle, amplitude, frequency, width: CGFloat?
  let fade, dash: [Double]?

  var valid: Bool {
    guard (1...1000).contains(count ?? 1), (0...1).contains(opacity ?? 1),
      (speed ?? 1) > 0, (speed ?? 1) <= 100, (period ?? 1) > 0,
      (maxPeriod ?? period ?? 1) >= (period ?? 1), (flap ?? 1) > 0,
      (fade?.count ?? 2) >= 2, (reflection?.count ?? 2) == 2,
      (size?.width ?? 1) > 0, (size?.height ?? 1) > 0,
      dash.map({ !$0.isEmpty && $0.allSatisfy { $0 > 0 } }) ?? true
    else { return false }
    let n = path?.count ?? 0
    switch type {
    case .cascade: return n == 3 && (width ?? 1) > 0
    case .windmill: return at != nil && (width ?? 1) > 0
    case .wisp: return at != nil && (scale ?? 1) > 0
    case .airship, .skywhale, .skydragon: return n == 2 && width != nil && (width ?? 0) > 0
    case .balloon, .lanterns, .sailboat: return n == 2 && (scale ?? 1) > 0
    case .train, .contrail: return n == 4 && (scale ?? 1) > 0
    case .surf: return n == 2 && (width ?? 1) > 0 && (count ?? 1) <= 8
    case .tide: return n >= 2 && (width ?? 1) > 0 && (count ?? 1) <= 8
    case .smoke: return at != nil && delta != nil
    case .aurora: return n == 2 && (count ?? 1) >= 2
    case .convoy, .meteor: return n == 2 && period != nil
    case .stream: return n == 3
    case .swallow: return n >= 4 && n % 3 == 1
    case .bird, .transit: return n >= 2
    case .beacon, .butterfly: return at != nil
    default: return at != nil && size != nil
    }
  }
}
