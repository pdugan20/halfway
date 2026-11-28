#if DEBUG
import Observation
import SwiftUI

/// Temporary comparison state. Deliberately independent of AppModel, storage, and Last.fm.
@Observable
final class UIExploration {
  enum Direction: String, CaseIterable, Identifiable {
    case quiet = "Quiet Utility"
    case companion = "Music Companion"
    var id: Self { self }
    var summary: String {
      self == .quiet
        ? "Compact text, native forms, and direct commands."
        : "Music first, with artwork, account identity, and quieter app controls."
    }
  }

  enum Surface: String, CaseIterable, Identifiable {
    case menu = "Menu Bar", general = "General", account = "Account", welcome = "First Run"
    var id: Self { self }
  }

  enum Appearance: String, CaseIterable, Identifiable {
    case system = "System", light = "Light", dark = "Dark"
    var id: Self { self }
    var scheme: ColorScheme? {
      switch self {
      case .system: nil
      case .light: .light
      case .dark: .dark
      }
    }
  }

  enum Scenario: String, CaseIterable, Identifiable {
    case playing = "Playing", idle = "Nothing playing", paused = "Paused", offline = "Offline"
    case signedOut = "Signed out", approval = "Browser approval", error = "Sign-in error"
    case longTrack = "Long track title"
    var id: Self { self }
    var signedIn: Bool { ![.signedOut, .approval, .error].contains(self) }
    var hasTrack: Bool { [.playing, .paused, .offline, .longTrack].contains(self) }
  }

  static let windowID = "ui-exploration"
  static var isActive: Bool { CommandLine.arguments.contains("--ui-exploration") }

  var direction = Direction.quiet
  var surface = Surface.menu
  var appearance = Appearance.system
  var scenario = Scenario.playing
  var opensAtLogin = false
  var scrobbling = true
  var automaticUpdates = true
  var updateMessage = "You’re up to date"
  var checking = false
  var loved = false
  var notice: String?

  var companion: Bool { direction == .companion }
  var title: String {
    scenario == .longTrack ? "A Song for the Quiet Hours (Live at the Observatory, Extended Version)" : "Soft Landing"
  }

  var artist: String { scenario == .longTrack ? "The Night Garden & The Northern Lights Ensemble" : "The Night Garden" }
  var status: String {
    if !scrobbling { return "Scrobbling is off" }
    if scenario == .offline { return "Offline · 2 plays waiting to send" }
    if scenario == .paused { return "Paused · 0:42 to scrobble" }
    return "Scrobbles in 0:42"
  }

  func connect() { scenario = .approval }

  func checkUpdates() {
    guard !checking else { return }
    checking = true
    updateMessage = "Checking for updates…"
    Task {
      try? await Task.sleep(for: .milliseconds(700))
      checking = false
      updateMessage = "You’re up to date"
    }
  }
}

struct ExplorationWindow: View {
  @Bindable var state: UIExploration

  var body: some View {
    VStack(spacing: 0) {
      VStack(alignment: .leading, spacing: 12) {
        HStack {
          Picker("Direction", selection: $state.direction) {
            ForEach(UIExploration.Direction.allCases) { Text($0.rawValue).tag($0) }
          }
          .pickerStyle(.segmented)
          Picker("Appearance", selection: $state.appearance) {
            ForEach(UIExploration.Appearance.allCases) { Text($0.rawValue).tag($0) }
          }
          .labelsHidden().frame(width: 90)
        }
        Text(state.direction.summary).font(.callout).foregroundStyle(.secondary)
        HStack {
          Picker("Surface", selection: $state.surface) {
            ForEach(UIExploration.Surface.allCases) { Text($0.rawValue).tag($0) }
          }
          .labelsHidden()
          .pickerStyle(.segmented)
          Picker("State", selection: $state.scenario) {
            ForEach(UIExploration.Scenario.allCases) { Text($0.rawValue).tag($0) }
          }
          .frame(width: 190)
        }
      }
      .padding(20)
      Divider()
      ScrollView {
        Group {
          switch state.surface {
          case .menu:
            ExplorationMenu(state: state)
              .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
              .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(.primary.opacity(0.08)))
              .shadow(color: .black.opacity(0.08), radius: 16, y: 6)
          case .general: ExplorationGeneral(state: state)
          case .account: ExplorationAccount(state: state)
          case .welcome: ExplorationWelcome(state: state)
          }
        }
        .padding(28)
        .frame(maxWidth: .infinity, minHeight: 470, alignment: .top)
      }
      .id(state.surface)
      Divider()
      HStack {
        Text("Sample data · local actions · 1 / 2 to switch")
          .font(.caption).foregroundStyle(.secondary)
        Spacer()
        if state.scenario == .approval {
          Button("Simulate Approval") { state.scenario = .idle }
        }
        Button("Reset") {
          state.scenario = state.surface == .welcome ? .signedOut : .playing
          state.scrobbling = true
          state.loved = false
        }
      }
      .padding(14)
      ForEach(Array(UIExploration.Direction.allCases.enumerated()), id: \.element) { index, direction in
        Button("") { state.direction = direction }
          .keyboardShortcut(KeyEquivalent(Character(String(index + 1))), modifiers: [])
          .hidden().frame(height: 0)
      }
    }
    .frame(width: 660, height: 720)
    .background(Color(nsColor: .windowBackgroundColor))
    .preferredColorScheme(state.appearance.scheme)
    .alert("Halfway preview", isPresented: Binding(
      get: { state.notice != nil }, set: { if !$0 { state.notice = nil } }
    )) {
      Button("OK") { state.notice = nil }
    } message: { Text(state.notice ?? "") }
    .onAppear { NSApp.activate() }
    .onChange(of: state.surface) { _, surface in
      if surface == .welcome { state.scenario = .signedOut }
    }
  }
}

struct ExplorationSettings: View {
  let state: UIExploration

  var body: some View {
    TabView {
      Tab("General", systemImage: "gearshape") { ExplorationGeneral(state: state) }
      Tab("Account", systemImage: "person.crop.circle") { ExplorationAccount(state: state) }
    }
    .frame(width: 480)
    .preferredColorScheme(state.appearance.scheme)
  }
}

/// Original fixture artwork, drawn locally so both directions stay deterministic and offline.
struct ExplorationArtwork: View {
  var size: CGFloat = 62

  var body: some View {
    ZStack {
      LinearGradient(
        colors: [Color(red: 0.32, green: 0.40, blue: 0.35), Color(red: 0.70, green: 0.73, blue: 0.55)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
      )
      Circle().fill(.black.opacity(0.14)).frame(width: size * 0.9).offset(x: size * 0.24, y: size * 0.24)
      Circle().stroke(.white.opacity(0.55), lineWidth: 1).padding(size * 0.23)
      Circle().fill(.white.opacity(0.7)).frame(width: size * 0.08)
    }
    .frame(width: size, height: size)
    .clipShape(RoundedRectangle(cornerRadius: size * 0.12))
    .accessibilityHidden(true)
  }
}

struct ExplorationAvatar: View {
  var size: CGFloat = 40

  var body: some View {
    Text("r")
      .font(.system(size: size * 0.52, weight: .medium, design: .serif))
      .foregroundStyle(Color(red: 0.24, green: 0.32, blue: 0.25))
      .frame(width: size, height: size)
      .background(Color(red: 0.85, green: 0.88, blue: 0.78), in: Circle())
      .accessibilityLabel("Sample account avatar")
  }
}
#endif
