import SwiftUI

@main
struct HalfwayApp: App {
  @State private var model: AppModel? = {
    #if DEBUG
    // Hosted unit tests inject their own services and must not initialize the live account.
    if UIExploration.isActive || NSClassFromString("XCTestCase") != nil { return nil }
    #endif
    return AppModel()
  }()

  @StateObject private var updater = AppUpdater()
  #if DEBUG
  @State private var exploration = UIExploration()
  #endif

  var body: some Scene {
    MenuBarExtra {
      if let model {
        MenuContent(model: model, updater: updater)
      } else {
        #if DEBUG
        ExplorationMenu(state: exploration, showsControls: true)
        #endif
      }
    } label: {
      Image(nsImage: MenuBarIcon.image(for: model?.menuBarIcon ?? .idle))
        .accessibilityLabel(MenuBarIcon.description(of: model?.menuBarIcon ?? .idle))
    }
    .menuBarExtraStyle(.window)

    Window("Welcome to Halfway", id: WelcomeView.windowID) {
      if let model { WelcomeView(model: model) }
    }
    .windowStyle(.hiddenTitleBar)
    .windowResizability(.contentSize)
    .windowBackgroundDragBehavior(.enabled)
    .restorationBehavior(.disabled)
    .defaultPosition(.center)
    .defaultLaunchBehavior(model?.hasCompletedSetup != false ? .suppressed : .presented)

    Settings {
      if let model {
        SettingsView(model: model, updater: updater)
      } else {
        #if DEBUG
        ExplorationSettings(state: exploration)
        #endif
      }
    }

    #if DEBUG
    Window("Halfway · UI comparison", id: UIExploration.windowID) {
      ExplorationWindow(state: exploration)
    }
    .windowResizability(.contentSize)
    .restorationBehavior(.disabled)
    .defaultPosition(.center)
    .defaultLaunchBehavior(UIExploration.isActive ? .presented : .suppressed)
    #endif
  }
}
