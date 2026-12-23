import Cocoa
import AVFoundation
import IOKit.pwr_mgt

let prefs = UserDefaults.standard
func volumeLevel(_ value: Float) -> Int {
    min(5, max(0, Int((value * 5).rounded())))
}
func volumeValue(_ level: Int) -> Float { Float(min(5, max(0, level))) / 5 }
// Previous surf step 1 was gain 0.2. That loudness is now step 3.
func surfVolume(_ level: Int) -> Float { Float(min(5, max(0, level))) / 15 }

class LevelSteps: NSView {
    var level = 0 { didSet { needsDisplay = true } }
    var onChange: ((Int) -> Void)?
    override var mouseDownCanMoveWindow: Bool { false }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override var intrinsicContentSize: NSSize { NSSize(width: 78, height: 23) }
    private func choose(_ event: NSEvent) {
        let x = convert(event.locationInWindow, from: nil).x
        let next = min(5, max(0, Int((x / max(1, bounds.width) * 5).rounded())))
        guard next != level else { return }
        level = next
        onChange?(level)
    }
    override func mouseDown(with event: NSEvent) { choose(event) }
    override func mouseDragged(with event: NSEvent) { choose(event) }
    override func draw(_ dirtyRect: NSRect) {
        let gap: CGFloat = 3
        let width = (bounds.width - gap * 4) / 5
        for i in 0..<5 {
            let rect = NSRect(x: CGFloat(i) * (width + gap), y: bounds.midY - 4, width: width, height: 8)
            (i < level ? NSColor(srgbRed: 0.43, green: 0.94, blue: 0.94, alpha: 1) : NSColor.white.withAlphaComponent(0.33)).setFill()
            NSBezierPath(roundedRect: rect, xRadius: 2, yRadius: 2).fill()
        }
    }
}
class Landscape: NSView {
    override var isFlipped: Bool { true }
    override var mouseDownCanMoveWindow: Bool { true }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    var scene = CALayer()
    var twoRows = false { didSet { needsLayout = true } }
    let volumeControls = NSStackView()
    let actionControls = NSStackView()
    var tracker: NSTrackingArea?
    var hoverTimer: Timer?
    var controlsVisible = false
    override init(frame: NSRect) {
        super.init(frame:frame)
        wantsLayer = true
        layer!.cornerRadius = 18
        layer!.cornerCurve = .continuous
        layer!.masksToBounds = true
        layer!.addSublayer(scene)
        for bar in [volumeControls, actionControls] {
            bar.wantsLayer = true
            bar.layer!.backgroundColor = NSColor(srgbRed:0.025,green:0.065,blue:0.13,alpha:0.84).cgColor
            bar.layer!.zPosition = 10
            bar.layer!.cornerRadius = 16
            bar.layer!.cornerCurve = .continuous
            bar.layer!.borderColor = NSColor.white.withAlphaComponent(0.28).cgColor
            bar.layer!.borderWidth = 0.8
            bar.appearance = NSAppearance(named:.darkAqua)
            bar.edgeInsets = NSEdgeInsets(top:5,left:6,bottom:5,right:6)
            bar.orientation = .horizontal
            bar.spacing = 3
            bar.alignment = .centerY
            addSubview(bar)
            bar.alphaValue = 0
        }
    }
    required init?(coder:NSCoder){ fatalError() }
    override func layout(){
        super.layout()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        let scale = bounds.width/max(1,scene.bounds.width)
        scene.setAffineTransform(CGAffineTransform(scaleX:scale,y:scale))
        volumeControls.layoutSubtreeIfNeeded()
        let width = min(bounds.width-16, max(132, volumeControls.fittingSize.width))
        volumeControls.frame = CGRect(x:bounds.width-width-8,y:8,width:width,height:twoRows ? 62 : 40)
        actionControls.frame = CGRect(x:8,y:bounds.height-48,width:bounds.width-16,height:40)
        CATransaction.commit()
    }
    override func updateTrackingAreas(){
        super.updateTrackingAreas()
        if let t = tracker { removeTrackingArea(t) }
        let t = NSTrackingArea(rect:.zero,options:[.activeAlways,.mouseMoved,.mouseEnteredAndExited,.inVisibleRect],owner:self)
        addTrackingArea(t)
        tracker = t
    }
    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        hoverTimer?.invalidate()
        hoverTimer = nil
        guard window != nil else { return }
        hoverTimer = Timer.scheduledTimer(withTimeInterval:0.12,repeats:true){ [weak self] _ in
            self?.syncHover()
        }
        syncHover()
    }
    func syncHover(){
        reveal(window?.frame.contains(NSEvent.mouseLocation) == true)
    }
    func reveal(_ show:Bool){
        guard show != controlsVisible else { return }
        controlsVisible = show
        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration = 0.22
            volumeControls.animator().alphaValue = show ? 1 : 0
            actionControls.animator().alphaValue = show ? 1 : 0
        }
    }
    override func mouseEntered(with event:NSEvent){syncHover()}
    override func mouseExited(with event:NSEvent){syncHover()}
    override func mouseMoved(with event:NSEvent){syncHover()}
    override func mouseDown(with event:NSEvent){
        syncHover()
        window?.performDrag(with:event)
    }
}
class Panel:NSPanel {
    override var canBecomeKey:Bool {true}
    var onTrackStep: ((Int) -> Void)?
    var onVolumeStep: ((Int) -> Void)?

    override func sendEvent(_ event: NSEvent) {
        // Handle plain arrows before a focused slider can change the volume.
        if isKeyWindow, event.type == .keyDown,
           event.modifierFlags.intersection([.command, .control, .option, .shift]).isEmpty,
           let key = event.specialKey {
            if key == .leftArrow || key == .rightArrow, let step = onTrackStep {
                if !event.isARepeat { step(key == .leftArrow ? -1 : 1) }
                return
            }
            if key == .upArrow || key == .downArrow, let step = onVolumeStep {
                step(key == .upArrow ? 1 : -1)
                return
            }
        }
        super.sendEvent(event)
    }
}
class App:NSObject, NSApplicationDelegate, NSWindowDelegate {
    let status = NSStatusBar.system.statusItem(withLength:NSStatusItem.squareLength)
    let menu = NSMenu()
    let view = Landscape(frame:.zero)
    let panel = Panel(contentRect:.zero,styleMask:[.borderless],backing:.buffered,defer:false)
    let mute = NSButton()
    let expand = NSButton()
    var players = [AVAudioPlayer]()
    var muted = false
    var musicLevel = 2
    var surfLevel = 2
    var muteItem:NSMenuItem!
    var motionItem:NSMenuItem!
    var sizeItems = [NSMenuItem]()
    let widths:[CGFloat] = [180,243,324,432]
    var pausedTime:CFTimeInterval = 0

    var themes = [Theme]()
    var scenes = [NSMenuItem]()
    var surfRow:NSStackView?
    var musicSteps:LevelSteps?
    var current = -1
    var visibilityItem:NSMenuItem!
    func randomTheme(excluding last:Int) -> Int {
        themes.indices.filter { $0 != last }.randomElement() ?? 0
    }
    @objc func changeRandom(_ sender:NSMenuItem) {
        let enabled = !prefs.bool(forKey:"randomPlayback")
        prefs.set(enabled,forKey:"randomPlayback")
        sender.state = enabled ? .on : .off
    }
    func library(){
        for (i,t) in themes.enumerated(){
            if i > 0 && t.wide != themes[i-1].wide {
                menu.addItem(.separator())
                let heading = t.wide ? L10n.t("파노라마","Panorama") : L10n.t("판타지","Fantasy")
                menu.addItem(withTitle:heading,action:nil,keyEquivalent:"")
            }
            let entry = item(t.displayTitle,#selector(selectTheme(_:)))
            entry.tag = i
            entry.toolTip = t.displaySong
            entry.image = NSImage(systemSymbolName:t.icon,accessibilityDescription:nil)
            scenes.append(entry)
        }
        menu.addItem(.separator())
    }
    private var video: BackgroundVideo?
    private func updateVideo() {
        video?.update(visible: panel.isVisible && !NSApp.isHidden, moving: view.scene.speed != 0)
    }
    func applicationDidHide(_ notification: Notification) { updateVideo() }
    func applicationDidUnhide(_ notification: Notification) { updateVideo() }

    func displayTheme(_ i:Int){
        let stopped = view.scene.speed == 0
        let next = themes[i].render()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        view.layer!.replaceSublayer(view.scene,with:next)
        view.scene = next
        video = themes[i].videoURL.map { BackgroundVideo(url: $0, scene: next) }
        current = i
        setSize(prefs.integer(forKey:"size"))
        view.needsLayout = true
        view.layoutSubtreeIfNeeded()
        CATransaction.commit()
        if stopped {motion()} else {updateVideo()}
        for item in scenes {item.state = item.tag == i ? .on : .off}
        prefs.set(i,forKey:"theme")
        prefs.set(themes[i].image,forKey:"themeImage")
        status.button?.toolTip = L10n.appName + "  ·  " + themes[i].displayTitle + " — " + themes[i].displaySong
        surfRow?.isHidden = !themes[i].waves
        view.twoRows = themes[i].waves
        if players.count == 2 {
            if muted || !themes[i].waves { players[1].pause() }
            else {
                players[1].volume = surfVolume(surfLevel)
                players[1].play()
            }
        }
    }
    @objc func selectTheme(_ sender:NSMenuItem){
        switchTheme(sender.tag)
    }
    private func stepTrack(_ step: Int) {
        guard themes.indices.contains(current), !players.isEmpty else { return }
        switchTheme((current + step + themes.count) % themes.count)
    }
    @objc func previousTrack() { stepTrack(-1) }
    @objc func nextTrack() { stepTrack(1) }

    @objc func shuffle(){
        switchTheme(randomTheme(excluding:current))
    }
    func switchTheme(_ i:Int){
        guard i != current else {return}
        do {
            let next = try player(themes[i].track,volumeKey:"keys")
            let previous = players[0]
            players[0] = next
            displayTheme(i)
            if muted {
                next.pause()
            } else {
                next.volume = 0
                next.play()
                next.setVolume(volumeValue(musicLevel),fadeDuration:0.8)
                previous.setVolume(0,fadeDuration:0.45)
                DispatchQueue.main.asyncAfter(deadline:.now()+0.5){previous.stop()}
            }
        } catch { NSAlert(error:error).runModal() }
    }
    func player(_ name:String,volumeKey:String) throws -> AVAudioPlayer {
        guard let url = Bundle.main.url(forResource:name,withExtension:"m4a") else {throw CocoaError(.fileNoSuchFile)}
        let p = try AVAudioPlayer(contentsOf:url)
        p.numberOfLoops = -1
        let level = volumeLevel(prefs.float(forKey:volumeKey))
        p.volume = muted ? 0 : (volumeKey == "surf" ? surfVolume(level) : volumeValue(level))
        p.prepareToPlay()
        return p
    }
    private var displayAssertion: IOPMAssertionID?

    private func keepDisplayAwake() {
        guard displayAssertion == nil else { return }
        var id: IOPMAssertionID = 0
        let result = IOPMAssertionCreateWithName(
            kIOPMAssertionTypePreventUserIdleDisplaySleep as CFString,
            IOPMAssertionLevel(kIOPMAssertionLevelOn),
            "Janhyang - Keep display awake" as CFString, &id)
        if result == kIOReturnSuccess {
            displayAssertion = id
        } else {
            NSLog("%@", L10n.t("화면 자동 잠자기 방지 실패", "Failed to keep the display awake") + " (\(result))")
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        if let id = displayAssertion {
            IOPMAssertionRelease(id)
            displayAssertion = nil
        }
    }

    func applicationDidFinishLaunching(_ notification:Notification){
        do { themes = try Theme.load() }
        catch { NSAlert(error:error).runModal(); NSApp.terminate(nil); return }
        prefs.register(defaults:["size":1,"keys":0.4,"surf":0.4,"theme":1,"randomPlayback":true,"expanded":false])
        musicLevel = volumeLevel(prefs.float(forKey:"keys"))
        surfLevel = volumeLevel(prefs.float(forKey:"surf"))
        prefs.set(volumeValue(musicLevel), forKey:"keys")
        prefs.set(volumeValue(surfLevel), forKey:"surf")
        keepDisplayAwake()
        panel.backgroundColor = .clear
        panel.acceptsMouseMovedEvents = true
        panel.isOpaque = false
        panel.hasShadow = true
        panel.level = .floating
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces,.fullScreenAuxiliary,.stationary,.ignoresCycle]
        panel.contentView = view
        panel.onTrackStep = { [weak self] step in self?.stepTrack(step) }
        panel.onVolumeStep = { [weak self] delta in self?.stepVolume(delta) }

        panel.title = L10n.appName
        let last = themes.firstIndex { $0.image == prefs.string(forKey:"themeImage") }
            ?? themes.firstIndex { $0.order == prefs.integer(forKey:"theme") }
            ?? themes.firstIndex { $0.image == "platform" } ?? 0
        current = themes.indices.contains(last) ? last : 0
        setSize(prefs.integer(forKey:"size"))
        positionAtCorner()
        if let pos = prefs.string(forKey:"windowOrigin"){
            let origin = NSPointFromString(pos)
            if NSScreen.screens.contains(where:{$0.visibleFrame.contains(CGRect(origin:origin,size:panel.frame.size))}){
                panel.setFrameOrigin(origin)
            }
        }
        panel.delegate = self
        status.button?.image = NSImage(systemSymbolName:"sun.horizon.fill",accessibilityDescription:L10n.appName)
        status.button?.toolTip = L10n.appName
        status.menu = menu
        view.menu = menu
        menu.addItem(withTitle:L10n.appName + L10n.t("  ·  풍경과 음악", "  ·  Landscape and Music"),action:nil,keyEquivalent:"")
        library()
        item(L10n.t("랜덤 선택","Shuffle"),#selector(shuffle)).image = NSImage(systemSymbolName:"shuffle",accessibilityDescription:nil)
        let random = item(L10n.t("앱 시작 시 랜덤","Shuffle on Launch"),#selector(changeRandom(_:)))
        let enabled = prefs.bool(forKey:"randomPlayback")
        random.state = enabled ? .on : .off
        let requested = CommandLine.arguments.dropFirst().first { $0.hasPrefix("--scene=") }
        let selected = requested.flatMap { arg in themes.firstIndex { $0.image == String(arg.dropFirst(8)) } }
        let theme = selected ?? (enabled ? randomTheme(excluding:current) : current)
        muteItem = item(L10n.t("음소거","Mute"),#selector(toggleMute))
        motionItem = item(L10n.t("움직임 멈추기","Pause Motion"),#selector(motion))
        menu.addItem(.separator())
        for (i,name) in [L10n.t("아주 작게","Extra Small"), L10n.t("작게","Small"), L10n.t("보통","Medium"), L10n.t("크게","Large")].enumerated(){
            let button = item(name,#selector(resize(_:)))
            button.tag = i
            sizeItems.append(button)
        }
        markSize()
        menu.addItem(.separator())
        item(L10n.t("오른쪽 아래로 이동","Move to Bottom Right"),#selector(reset))
        visibilityItem = item(L10n.t("창 숨기기","Hide Window"),#selector(hidePanel))
        let quitItem = item(L10n.t("잔향 종료","Quit Janhyang"),#selector(quit))
        quitItem.keyEquivalent = "q"
        quitItem.keyEquivalentModifierMask = .command
        // AppKit resolves shortcuts through the main menu even when the status menu is closed.
        let mainMenu = NSMenu()
        let appMenu = NSMenu(title:L10n.appName)
        mainMenu.addItem(withTitle:L10n.appName,action:nil,keyEquivalent:"").submenu = appMenu
        appMenu.addItem(withTitle:L10n.t("잔향 창 보기","Show Janhyang Window"),action:#selector(showPanel),keyEquivalent:"0").target = self
        appMenu.addItem(.separator())
        appMenu.addItem(quitItem.copy() as! NSMenuItem)
        let playbackMenu = NSMenu(title:L10n.t("재생","Playback"))
        mainMenu.addItem(withTitle:L10n.t("재생","Playback"),action:nil,keyEquivalent:"").submenu = playbackMenu
        playbackMenu.addItem(withTitle:L10n.t("이전 곡  ←","Previous Track  ←"),action:#selector(previousTrack),keyEquivalent:"").target = self
        playbackMenu.addItem(withTitle:L10n.t("다음 곡  →","Next Track  →"),action:#selector(nextTrack),keyEquivalent:"").target = self
        playbackMenu.addItem(withTitle:L10n.t("음소거","Mute"),action:#selector(toggleMute),keyEquivalent:"").target = self
        playbackMenu.addItem(withTitle:L10n.t("음량 높이기  ↑","Volume Up  ↑"),action:#selector(volumeUp),keyEquivalent:"").target = self
        playbackMenu.addItem(withTitle:L10n.t("음량 낮추기  ↓","Volume Down  ↓"),action:#selector(volumeDown),keyEquivalent:"").target = self
        NSApp.mainMenu = mainMenu
        button(mute,"speaker.wave.2.fill",L10n.t("음소거","Mute"),#selector(toggleMute),in:view.volumeControls)
        let stack = NSStackView()
        stack.orientation = .vertical
        stack.alignment = .trailing
        stack.spacing = 4
        view.volumeControls.addArrangedSubview(stack)
        do {
            for (i,name) in ["keys","surf"].enumerated(){
                let audio = try player(i == 0 ? themes[theme].track : "surf",volumeKey:name)
                players.append(audio)
                let label = i==0 ? L10n.t("음악","Music") : L10n.t("파도","Waves")
                let steps = LevelSteps(frame:.zero)
                steps.level = i == 0 ? musicLevel : surfLevel
                steps.toolTip = label + L10n.t(" 음량"," Volume")
                steps.setAccessibilityLabel(label + L10n.t(" 음량"," Volume"))
                steps.onChange = { [weak self] level in self?.setLevel(level, music:i == 0) }
                if i == 0 { musicSteps = steps }
                steps.heightAnchor.constraint(equalToConstant:23).isActive = true
                steps.widthAnchor.constraint(equalToConstant:78).isActive = true
                let icon = NSImageView(image:NSImage(systemSymbolName:i==0 ? "music.note" : "water.waves",accessibilityDescription:label)!)
                icon.widthAnchor.constraint(equalToConstant:16).isActive = true
                icon.contentTintColor = .white
                let row = NSStackView(views:[icon,steps])
                row.spacing = 4
                if i == 1 {surfRow = row}
                stack.addArrangedSubview(row)
            }
            displayTheme(theme)
            setMuted(false)
        } catch {
            NSAlert(error:error).runModal()
            NSApp.terminate(nil)
            return
        }
        button(NSButton(),"shuffle",L10n.t("랜덤 선택","Shuffle"),#selector(shuffle),in:view.actionControls)
        button(NSButton(),"forward.end.fill",L10n.t("다음 곡","Next Track"),#selector(nextTrack),in:view.actionControls)
        button(expand,"arrow.up.left.and.arrow.down.right",L10n.t("2배로 늘리기","Double Size"),#selector(toggleExpand),in:view.actionControls)
        let spacer = NSView()
        spacer.setContentHuggingPriority(.defaultLow, for: .horizontal)
        view.actionControls.addArrangedSubview(spacer)
        button(NSButton(),"ellipsis.circle",L10n.t("풍경과 음악 선택 · 설정","Choose Landscape and Music · Settings"),#selector(options(_:)),in:view.actionControls)
        view.volumeControls.distribution = .fill
        view.actionControls.distribution = .fill
        panel.makeKeyAndOrderFront(nil)
        updateVideo()
        view.syncHover()
    }
    func button(_ b:NSButton,_ symbol:String,_ title:String,_ action:Selector,in bar:NSStackView){
        b.image = NSImage(systemSymbolName:symbol,accessibilityDescription:title)
        b.imagePosition = .imageOnly
        b.contentTintColor = .white
        b.isBordered = false
        b.focusRingType = .none
        b.symbolConfiguration = NSImage.SymbolConfiguration(pointSize:16,weight:.semibold)
        b.heightAnchor.constraint(equalToConstant:26).isActive = true
        b.toolTip = title
        b.target = self
        b.action = action
        b.widthAnchor.constraint(equalToConstant:23).isActive = true
        bar.addArrangedSubview(b)
    }
    @discardableResult func item(_ name:String,_ action:Selector)->NSMenuItem{
        let entry = menu.addItem(withTitle:name,action:action,keyEquivalent:"")
        entry.target = self
        return entry
    }
    @objc func toggleMute(){ setMuted(!muted) }
    func setMuted(_ value:Bool){
        muted = value
        applyAudio()
        let title = muted ? L10n.t("소리 켜기","Unmute") : L10n.t("음소거","Mute")
        muteItem.title = title
        mute.toolTip = title
        mute.image = NSImage(systemSymbolName: muted ? "speaker.slash.fill" : "speaker.wave.2.fill", accessibilityDescription: title)
    }
    func applyAudio(){
        guard players.count == 2, themes.indices.contains(current) else { return }
        players[0].volume = muted ? 0 : volumeValue(musicLevel)
        players[1].volume = muted ? 0 : surfVolume(surfLevel)
        if muted {
            players[0].pause()
            players[1].pause()
        } else {
            players[0].play()
            if themes[current].waves { players[1].play() } else { players[1].pause() }
        }
    }
    private func setLevel(_ level:Int, music:Bool){
        if music { musicLevel = level } else { surfLevel = level }
        prefs.set(volumeValue(level), forKey: music ? "keys" : "surf")
        if muted { setMuted(false) } else { applyAudio() }
    }
    @objc func volumeUp(){ stepVolume(1) }
    @objc func volumeDown(){ stepVolume(-1) }
    private func stepVolume(_ delta:Int){
        guard let steps = musicSteps else { return }
        let next = min(5, max(0, musicLevel + delta))
        steps.level = next
        setLevel(next, music:true)
    }
    @objc func motion(){
        let s = view.scene
        if s.speed == 1 {
            pausedTime = s.convertTime(CACurrentMediaTime(),from:nil)
            s.speed = 0
            s.timeOffset = pausedTime
            motionItem.title = L10n.t("움직임 재개","Resume Motion")
        } else {
            s.speed = 1
            s.timeOffset = 0
            s.beginTime = 0
            s.beginTime = s.convertTime(CACurrentMediaTime(),from:nil)-pausedTime
            motionItem.title = L10n.t("움직임 멈추기","Pause Motion")
        }
        updateVideo()
    }
    @objc func options(_ sender:NSButton){menu.popUp(positioning:nil,at:NSPoint(x:sender.bounds.width,y:sender.bounds.height+6),in:sender)}
    @objc func hidePanel(){
        if panel.isVisible && !NSApp.isHidden {
            panel.orderOut(nil)
            updateVideo()
            visibilityItem.title = L10n.t("창 보기","Show Window")
        } else { showPanel() }
    }
    @objc func showPanel(){
        if NSApp.isHidden { NSApp.unhide(nil) }
        if !NSScreen.screens.contains(where:{$0.visibleFrame.intersects(panel.frame)}) {
            positionAtCorner()
        }
        NSApp.activate()
        panel.makeKeyAndOrderFront(nil)
        updateVideo()
        visibilityItem.title = L10n.t("창 숨기기","Hide Window")
        view.syncHover()
    }
    func applicationShouldHandleReopen(_ sender:NSApplication,hasVisibleWindows flag:Bool) -> Bool {
        showPanel()
        return false
    }
    func applicationDockMenu(_ sender:NSApplication) -> NSMenu? {
        let dock = NSMenu()
        dock.addItem(withTitle:L10n.t("잔향 창 보기","Show Janhyang Window"),action:#selector(showPanel),keyEquivalent:"").target = self
        return dock
    }
    @objc func reset(){
        positionAtCorner()
        showPanel()
    }
    func positionAtCorner(){
        let r = NSScreen.main!.visibleFrame
        panel.setFrameOrigin(NSPoint(x:r.maxX-panel.frame.width-18,y:r.minY+18))
    }
    func screenFrame() -> CGRect {
        (panel.screen ?? NSScreen.main!).visibleFrame
    }
    func baseSize(_ index:Int) -> CGSize {
        let r = screenFrame()
        let canvas = themes[current].canvasSize
        let requested = widths[min(max(index,0),widths.count-1)]
        let scale = min(requested / min(canvas.width,canvas.height),
                        (min(r.width,r.height)-36) / max(canvas.width,canvas.height))
        return CGSize(width:canvas.width*scale, height:canvas.height*scale)
    }
    func expandedSize(_ index:Int) -> CGSize {
        let base = baseSize(index)
        return CGSize(width:base.width*2, height:base.height*2)
    }
    func canExpand() -> Bool {
        let r = screenFrame()
        let size = expandedSize(prefs.integer(forKey:"size"))
        return size.width <= r.width-36 && size.height <= r.height-36
    }
    func setSize(_ index:Int){
        if prefs.bool(forKey:"expanded") && !canExpand() { prefs.set(false,forKey:"expanded") }
        let expanded = prefs.bool(forKey:"expanded") && canExpand()
        let size = expanded ? expandedSize(index) : baseSize(index)
        let w = size.width, h = size.height
        expand.isHidden = !canExpand() && !expanded
        let expandTitle = expanded ? L10n.t("1배로 돌리기","Return to 1x") : L10n.t("2배로 늘리기","Double Size")
        expand.toolTip = expandTitle
        expand.image = NSImage(systemSymbolName:expanded ? "arrow.down.right.and.arrow.up.left" : "arrow.up.left.and.arrow.down.right", accessibilityDescription:expandTitle)
        let r = screenFrame()
        let old = panel.frame
        // Anchor to the closest corner so orientation changes keep the window in place.
        let x = old.midX < r.midX ? old.minX : old.maxX-w
        let y = old.midY < r.midY ? old.minY : old.maxY-h
        let frame = CGRect(x:max(r.minX,min(x,r.maxX-w)),y:max(r.minY,min(y,r.maxY-h)),width:w,height:h)
        if frame != old { panel.setFrame(frame,display:true) }
    }
    func markSize(){
        for i in sizeItems {i.state = i.tag == prefs.integer(forKey:"size") ? .on : .off}
    }
    @objc func resize(_ sender:NSMenuItem){
        prefs.set(sender.tag,forKey:"size")
        setSize(sender.tag)
        markSize()
    }
    @objc func toggleExpand(){
        guard canExpand() || prefs.bool(forKey:"expanded") else { return }
        prefs.set(!prefs.bool(forKey:"expanded"),forKey:"expanded")
        setSize(prefs.integer(forKey:"size"))
    }
    func windowDidChangeScreen(_ notification: Notification){
        setSize(prefs.integer(forKey:"size"))
    }
    func windowDidMove(_ notification: Notification){
        prefs.set(NSStringFromPoint(panel.frame.origin),forKey:"windowOrigin")
    }
    @objc func quit(){NSApp.terminate(nil)}
}
if CommandLine.arguments.contains("--validate-scenes") || CommandLine.arguments.contains("--render-scenes") {
    do {
        let themes = try Theme.load()
        print(themes.count, "scenes,",themes.flatMap(\.objects).count,"objects")
        if !CommandLine.arguments.contains("--render-scenes") { exit(0) }
        for t in themes {
            let scene = t.render()
            guard scene.contents != nil, (scene.sublayers ?? []).allSatisfy({ $0.sublayers?.isEmpty == false })
            else { throw NSError(domain:t.image,code:1) }
            print(t.image,scene.sublayers?.count ?? 0)
        }
        exit(0)
    } catch { NSLog("%@",String(describing:error)); exit(1) }
}
let app = NSApplication.shared
app.setActivationPolicy(.regular)
let delegate = App()
app.delegate = delegate
app.run()
