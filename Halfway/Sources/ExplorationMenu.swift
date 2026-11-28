#if DEBUG
import SwiftUI

struct ExplorationMenu: View {
  @Bindable var state: UIExploration
  var showsControls = false
  @Environment(\.openWindow) private var openWindow
  @Environment(\.openSettings) private var openSettings

  var body: some View {
    VStack(alignment: .leading, spacing: state.companion ? 16 : 12) {
      if showsControls {
        Picker("Direction", selection: $state.direction) {
          ForEach(UIExploration.Direction.allCases) { Text($0.rawValue).tag($0) }
        }
        .pickerStyle(.segmented)
        .controlSize(.small)
        Text("Sample data").font(.caption).foregroundStyle(.secondary)
        Divider()
      }
      if state.companion {
        HStack(spacing: 6) {
          Image(systemName: "music.note")
          Text("Apple Music")
          Spacer()
          if !state.scrobbling { Text("Scrobbling off") }
        }
        .font(.caption).foregroundStyle(.secondary)
      }
      if !state.scenario.signedIn {
        connection
      } else if state.scenario.hasTrack {
        nowPlaying
      } else {
        idle
      }
      if state.scenario.signedIn {
        if state.scenario.hasTrack {
          Divider()
          recent
        }
        if !state.companion {
          Toggle("Scrobble to Last.fm", isOn: $state.scrobbling)
            .toggleStyle(.checkbox)
        }
      }
      Divider()
      if state.companion { companionFooter } else { quietCommands }
      if showsControls {
        Divider()
        Button("Open UI Comparison…") { openWindow(id: UIExploration.windowID)
          NSApp.activate()
        }
        .buttonStyle(.borderless).font(.caption)
      }
    }
    .padding(state.companion ? 18 : 14)
    .frame(width: 340)
    .preferredColorScheme(state.appearance.scheme)
  }

  private var nowPlaying: some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack(alignment: .top, spacing: 12) {
        if state.companion { ExplorationArtwork() }
        VStack(alignment: .leading, spacing: 4) {
          Text(state.title)
            .font(state.companion ? .system(size: 17, weight: .semibold) : .headline)
            .lineLimit(2)
          Text(state.artist).font(.callout).foregroundStyle(.secondary).lineLimit(2)
        }
        Spacer(minLength: 0)
        Button { state.loved.toggle() } label: {
          Image(systemName: state.loved ? "heart.fill" : "heart")
            .foregroundStyle(state.loved ? AnyShapeStyle(.red) : AnyShapeStyle(.secondary))
        }
        .buttonStyle(.borderless)
        .help(state.loved ? "Unlove on Last.fm" : "Love on Last.fm")
        .accessibilityLabel(state.loved ? "Unlove on Last.fm" : "Love on Last.fm")
      }
      VStack(alignment: .leading, spacing: 6) {
        ProgressView(value: 0.64).tint(state.companion ? .secondary : .accentColor)
          .accessibilityLabel("64 percent to scrobble")
        HStack(spacing: 5) {
          if state.scenario == .offline { Image(systemName: "wifi.slash") }
          Text(state.status).monospacedDigit()
        }
        .font(.caption).foregroundStyle(.secondary)
      }
    }
  }

  private var idle: some View {
    VStack(alignment: state.companion ? .center : .leading, spacing: 6) {
      if state.companion {
        Image(systemName: "music.note")
          .font(.system(size: 25, weight: .light))
          .foregroundStyle(.secondary)
          .frame(width: 58, height: 58)
          .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 14))
          .padding(.bottom, 6)
      }
      Text("Nothing playing").font(.headline)
      Text("Play something in Music to start scrobbling.")
        .font(.callout).foregroundStyle(.secondary)
        .multilineTextAlignment(state.companion ? .center : .leading)
      Button("Open Music") {
        state.scenario = .playing
      }
      .padding(.top, state.companion ? 8 : 2)
    }
    .frame(maxWidth: .infinity, alignment: state.companion ? .center : .leading)
    .padding(.vertical, state.companion ? 12 : 2)
  }

  private var connection: some View {
    VStack(alignment: .leading, spacing: 10) {
      Text("Connect to Last.fm").font(.headline)
      Text("Keep a listening history of what you play in Apple Music.")
        .font(.callout).foregroundStyle(.secondary)
      if state.scenario == .approval {
        HStack(spacing: 8) {
          ProgressView().controlSize(.small)
          Text("Approve Halfway in your browser").font(.callout)
        }
        Button("Cancel") { state.scenario = .signedOut }
      } else {
        if state.scenario == .error {
          Text("Couldn’t connect. Try signing in again.")
            .font(.callout).foregroundStyle(.red)
        }
        Button("Connect Last.fm…", action: state.connect)
          .buttonStyle(.borderedProminent)
      }
    }
  }

  private var recent: some View {
    VStack(alignment: .leading, spacing: state.companion ? 12 : 8) {
      Text("Recently scrobbled").font(.caption).foregroundStyle(.secondary)
      ForEach(["Blue Hour", "Small Hours", "Almost Home"], id: \.self) { title in
        HStack(spacing: 10) {
          if state.companion { ExplorationArtwork(size: 30) }
          VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.callout)
            Text("The Night Garden").font(.caption).foregroundStyle(.secondary)
          }
          Spacer()
          Image(systemName: "checkmark").font(.caption).foregroundStyle(.secondary)
            .accessibilityLabel("Scrobbled")
        }
      }
    }
  }

  private var quietCommands: some View {
    VStack(alignment: .leading, spacing: 2) {
      command("Settings…", shortcut: "⌘,") { showSettings() }
      command("About Halfway") { NSApp.orderFrontStandardAboutPanel(nil)
        NSApp.activate()
      }
      Divider().padding(.vertical, 4)
      command("Quit Halfway", shortcut: "⌘Q") { quit() }
    }
  }

  private var companionFooter: some View {
    HStack(spacing: 8) {
      if state.scenario.signedIn {
        ExplorationAvatar(size: 24)
        Text("river.radio").font(.caption).foregroundStyle(.secondary)
      } else {
        Text("Halfway").font(.caption).foregroundStyle(.secondary)
      }
      Spacer()
      if state.scenario.signedIn {
        Button { state.scrobbling.toggle() } label: {
          Image(systemName: state.scrobbling ? "pause" : "play")
        }
        .help(state.scrobbling ? "Pause scrobbling" : "Resume scrobbling")
        .accessibilityLabel(state.scrobbling ? "Pause scrobbling" : "Resume scrobbling")
      }
      Menu {
        Button("Settings…") { showSettings() }.keyboardShortcut(",")
        Button("About Halfway") { NSApp.orderFrontStandardAboutPanel(nil)
          NSApp.activate()
        }
        Divider()
        Button("Quit Halfway") { quit() }.keyboardShortcut("q")
      } label: {
        Image(systemName: "gearshape")
      }
      .menuStyle(.borderlessButton)
      .menuIndicator(.hidden)
      .fixedSize()
      .help("Halfway settings and commands")
      .accessibilityLabel("Halfway settings and commands")
    }
    .buttonStyle(.borderless)
  }

  private func command(_ title: String, shortcut: String = "", action: @escaping () -> Void) -> some View {
    Button(action: action) {
      HStack {
        Text(title).foregroundStyle(.primary)
        Spacer()
        Text(shortcut).foregroundStyle(.tertiary)
      }
      .padding(.vertical, 5)
      .contentShape(Rectangle())
    }
    .buttonStyle(.borderless)
  }

  private func showSettings() {
    if showsControls { openSettings()
      NSApp.activate()
    } else { state.surface = .general }
  }

  private func quit() {
    if showsControls {
      NSApp.terminate(nil)
    } else {
      state.notice = "Quit Halfway stops scrobbling and closes the app."
    }
  }
}
#endif
