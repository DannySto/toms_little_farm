import SwiftUI
import UIKit

@main struct MijnKleineBoerderijApp: App {
    @UIApplicationDelegateAdaptor(FarmAppDelegate.self) private var appDelegate
    @Environment(\.scenePhase) private var phase
    var body: some Scene {
        WindowGroup {
#if DEBUG
            // Hosted tests configure their own StoreKit session before querying transactions.
            if ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil {
                Color.clear
            } else {
                mainMenu
            }
#else
            mainMenu
#endif
        }
    }

    private var mainMenu: some View {
        MainMenuView().onChange(of: phase, initial: true) { _, value in
            UIApplication.shared.isIdleTimerDisabled = value == .active
            if value == .active { AudioManager.shared.configure() } else { AudioManager.shared.stop() }
        }
    }
}

@MainActor
final class FarmAppDelegate: NSObject, UIApplicationDelegate {
    private static weak var purchaseScene: UIWindowScene?

    func application(_ application: UIApplication,
                     supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        if window?.traitCollection.userInterfaceIdiom == .pad || UIDevice.current.userInterfaceIdiom == .pad {
            return .all
        }
        if let scene = window?.windowScene, scene === Self.purchaseScene {
            return .portrait
        }
        return .landscape
    }

    static func setPurchaseOrientation(_ portrait: Bool, in scene: UIWindowScene) {
        purchaseScene = portrait ? scene : nil
        for window in scene.windows {
            var controller = window.rootViewController
            while let current = controller {
                current.setNeedsUpdateOfSupportedInterfaceOrientations()
                controller = current.presentedViewController
            }
        }
        scene.requestGeometryUpdate(.iOS(interfaceOrientations: portrait ? .portrait : .landscape))
    }
}
