import Cocoa
import WebKit

// `--icon <path>` draws the app icon to a PNG and exits; build.sh uses it.
func writeIcon(to path: String) {
    let size = 1024
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size, bitsPerSample: 8,
                               samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                               colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    func fill(_ c: NSColor, _ p: NSBezierPath) { c.setFill(); p.fill() }
    func dot(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) -> NSBezierPath {
        NSBezierPath(ovalIn: NSRect(x: x - r, y: y - r, width: r * 2, height: r * 2))
    }
    let orange = NSColor(red: 1, green: 0.54, blue: 0.17, alpha: 1)
    let blue = NSColor(red: 0.21, green: 0.63, blue: 1, alpha: 1)
    fill(NSColor(red: 0.09, green: 0.10, blue: 0.15, alpha: 1),
         NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: 185, yRadius: 185))
    for (x, color, look) in [(CGFloat(335), orange, CGFloat(1)), (CGFloat(689), blue, CGFloat(-1))] {
        fill(color, dot(x, 512, 160))
        for side in [CGFloat(-1), CGFloat(1)] {
            let ex = x + look * 45 + side * 46
            fill(.white, dot(ex, 540, 38))
            fill(.black, dot(ex + look * 14, 540, 20))
        }
    }
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
}

if CommandLine.arguments.count == 3, CommandLine.arguments[1] == "--icon" {
    writeIcon(to: CommandLine.arguments[2])
    exit(0)
}

// macOS uses Control + arrows for Mission Control and for switching desktops, but Control is blue's block key.
// These shortcuts are paused only while ROUNDS is the front app. The saved settings are never touched.
// The calls are private to macOS (public API has no equivalent), so they are looked up and skipped if missing.
enum SystemShortcuts {
    private static let key = "pausedShortcuts"
    // Mission Control, app windows, desktop left and right; each followed by its Shift variant where it has one
    private static let ids: [Int32] = [32, 34, 33, 35, 79, 80, 81, 82]
    private typealias IsOn = @convention(c) (Int32) -> Bool
    private typealias SetOn = @convention(c) (Int32, Bool) -> Int32
    private static func find(_ name: String) -> UnsafeMutableRawPointer? { dlsym(UnsafeMutableRawPointer(bitPattern: -2), name) }
    private static let isOn = find("CGSIsSymbolicHotKeyEnabled").map { unsafeBitCast($0, to: IsOn.self) }
    private static let setOn = find("CGSSetSymbolicHotKeyEnabled").map { unsafeBitCast($0, to: SetOn.self) }

    static func pause() {
        guard let isOn = isOn, let setOn = setOn else { return }
        resume() // also puts back anything left paused by a crash
        let on = ids.filter { isOn($0) } // ones already off stay the user's business
        UserDefaults.standard.set(on.map { Int($0) }, forKey: key)
        UserDefaults.standard.synchronize()
        for id in on { _ = setOn(id, false) }
    }
    static func resume() {
        guard let setOn = setOn, let paused = UserDefaults.standard.array(forKey: key) as? [Int] else { return }
        for id in paused { _ = setOn(Int32(id), true) }
        UserDefaults.standard.removeObject(forKey: key)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    var window: NSWindow!
    var signals: [DispatchSourceSignal] = []

    func applicationDidBecomeActive(_ note: Notification) { SystemShortcuts.pause() }
    func applicationDidResignActive(_ note: Notification) { SystemShortcuts.resume() }
    func applicationWillTerminate(_ note: Notification) { SystemShortcuts.resume() }

    func applicationDidFinishLaunching(_ note: Notification) {
        for sig in [SIGTERM, SIGINT, SIGHUP] { // being killed politely also gives the shortcuts back
            signal(sig, SIG_IGN)
            let s = DispatchSource.makeSignalSource(signal: sig, queue: .main)
            s.setEventHandler { SystemShortcuts.resume(); exit(0) }
            s.resume(); signals.append(s)
        }
        let config = WKWebViewConfiguration()
        config.mediaTypesRequiringUserActionForPlayback = []
        let web = WKWebView(frame: NSRect(x: 0, y: 0, width: 1280, height: 720), configuration: config)

        window = NSWindow(contentRect: web.frame, styleMask: [.titled, .closable, .miniaturizable, .resizable],
                          backing: .buffered, defer: false)
        window.title = "ROUNDS"
        window.backgroundColor = NSColor(red: 0.07, green: 0.08, blue: 0.11, alpha: 1)
        window.titlebarAppearsTransparent = true
        window.appearance = NSAppearance(named: .darkAqua)
        window.collectionBehavior = .fullScreenPrimary
        window.contentMinSize = NSSize(width: 640, height: 360)
        window.contentView = web
        window.center()

        let page = Bundle.main.url(forResource: "game", withExtension: "html")!
        web.loadFileURL(page, allowingReadAccessTo: page.deletingLastPathComponent())
        window.makeKeyAndOrderFront(nil)
        window.makeFirstResponder(web)
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ app: NSApplication) -> Bool { true }
}

let app = NSApplication.shared
app.setActivationPolicy(.regular)

let menu = NSMenu()
let appItem = NSMenuItem()
let appMenu = NSMenu()
let full = NSMenuItem(title: "Toggle Full Screen", action: #selector(NSWindow.toggleFullScreen(_:)), keyEquivalent: "f")
full.keyEquivalentModifierMask = [.command, .control]
appMenu.addItem(full)
appMenu.addItem(.separator())
appMenu.addItem(NSMenuItem(title: "Quit ROUNDS", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
appItem.submenu = appMenu
menu.addItem(appItem)
app.mainMenu = menu

let delegate = AppDelegate()
app.delegate = delegate
app.run()
