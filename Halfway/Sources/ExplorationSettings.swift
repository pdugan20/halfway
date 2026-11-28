#if DEBUG
import SwiftUI

struct ExplorationGeneral: View {
  @Bindable var state: UIExploration

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      if state.companion {
        HStack(spacing: 12) {
          Image(nsImage: NSApp.applicationIconImage).resizable().frame(width: 44, height: 44)
          VStack(alignment: .leading, spacing: 3) {
            Text("A little app for your listening history.").font(.headline)
            Text("Apple Music → Last.fm").font(.callout).foregroundStyle(.secondary)
          }
        }
        .padding(.horizontal, 24).padding(.top, 20).padding(.bottom, 4)
      }
      Form {
        Section {
          Toggle("Open at Login", isOn: $state.opensAtLogin)
          Toggle("Scrobble to Last.fm", isOn: $state.scrobbling)
        } header: {
          Text("Listening")
        } footer: {
          Text("""
          Songs count after half their length or four minutes, whichever comes first. \
          Songs must be over 30 seconds.
          """)
          .font(.footnote).foregroundStyle(.secondary)
        }
        Section {
          Toggle("Automatically install updates", isOn: $state.automaticUpdates)
          HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
              Text("Halfway 0.1.1").font(.callout)
              Text(state.updateMessage).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            if state.checking { ProgressView().controlSize(.small) }
            Button("Check for Updates…", action: state.checkUpdates)
              .disabled(state.checking)
          }
          .padding(.vertical, 3)
        } header: {
          Text("Updates")
        } footer: {
          Text("Updates download in the background and install when you quit.")
            .font(.footnote).foregroundStyle(.secondary)
        }
      }
      .formStyle(.grouped)
      .scrollDisabled(true)
      .frame(height: 380)
    }
    .frame(width: 480)
  }
}

struct ExplorationAccount: View {
  @Bindable var state: UIExploration

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      if state.scenario.signedIn {
        HStack(spacing: state.companion ? 16 : 12) {
          ExplorationAvatar(size: state.companion ? 64 : 40)
          VStack(alignment: .leading, spacing: 4) {
            Text("river.radio").font(state.companion ? .title2.weight(.semibold) : .headline)
            Label("Connected to Last.fm", systemImage: "checkmark.circle")
              .font(.callout).foregroundStyle(.secondary)
          }
        }
        .padding(state.companion ? 28 : 24)
        Form {
          Section {
            LabeledContent("Music source", value: "Apple Music")
            Button("View Profile on Last.fm ↗") { state.notice = "Sample profile: river.radio. No website is opened." }
          }
          Section {
            Button("Sign Out…") { state.scenario = .signedOut }
          } footer: {
            Text("Waiting scrobbles stay on this Mac and can be sent when you reconnect the same account.")
              .font(.footnote).foregroundStyle(.secondary)
          }
        }
        .formStyle(.grouped).scrollDisabled(true).frame(height: 210)
      } else {
        VStack(alignment: state.companion ? .center : .leading, spacing: 12) {
          if state.companion {
            Image(systemName: "person.crop.circle").font(.system(size: 48, weight: .ultraLight))
              .foregroundStyle(.secondary)
          }
          Text("Your Last.fm account").font(.title2.weight(.semibold))
          Text("Connect your account to save what you listen to in Apple Music.")
            .font(.callout).foregroundStyle(.secondary)
            .multilineTextAlignment(state.companion ? .center : .leading)
          if state.scenario == .approval {
            ProgressView("Waiting for browser approval…").controlSize(.small)
            Button("Cancel") { state.scenario = .signedOut }
          } else {
            if state.scenario == .error {
              Text("Couldn’t connect. Your account is still signed out.")
                .font(.callout).foregroundStyle(.red)
            }
            Button("Connect Last.fm…", action: state.connect).buttonStyle(.borderedProminent)
          }
        }
        .frame(maxWidth: .infinity, alignment: state.companion ? .center : .leading)
        .padding(28)
      }
    }
    .frame(width: 480, alignment: .topLeading)
  }
}

struct ExplorationWelcome: View {
  @Bindable var state: UIExploration

  var body: some View {
    VStack(alignment: state.companion ? .center : .leading, spacing: 22) {
      introduction
      if state.scenario.signedIn {
        connected
      } else if state.scenario == .approval {
        approval
      } else {
        signIn
      }
    }
    .padding(28)
    .frame(width: 440, alignment: state.companion ? .center : .leading)
    .background(Color(nsColor: .windowBackgroundColor), in: RoundedRectangle(cornerRadius: 16))
    .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(.primary.opacity(0.08)))
  }

  private var introduction: some View {
    VStack(alignment: state.companion ? .center : .leading, spacing: 12) {
      Image(nsImage: NSApp.applicationIconImage)
        .resizable().frame(width: state.companion ? 80 : 48, height: state.companion ? 80 : 48)
        .accessibilityHidden(true)
      Text(state.scenario.signedIn ? "You’re connected." : "Make your listening count.")
        .font(.system(size: state.companion ? 26 : 23, weight: .semibold))
      Text("Halfway saves what you play in Apple Music to your Last.fm listening history.")
        .font(.callout).foregroundStyle(.secondary)
        .multilineTextAlignment(state.companion ? .center : .leading)
    }
  }

  private var signIn: some View {
    VStack(alignment: state.companion ? .center : .leading, spacing: 12) {
      if state.scenario == .error {
        Label("Couldn’t connect to Last.fm. Please try again.", systemImage: "exclamationmark.circle")
          .font(.callout).foregroundStyle(.red)
          .fixedSize(horizontal: false, vertical: true)
      }
      Button("Connect Last.fm…", action: state.connect)
        .buttonStyle(.borderedProminent).controlSize(.large)
      Text("You’ll sign in and approve Halfway in your browser.")
        .font(.caption).foregroundStyle(.secondary)
      Button("New to Last.fm? Create an account ↗") {
        state.notice = "The selected design will open Last.fm’s account creation page in your browser."
      }
      .buttonStyle(.link).font(.callout)
      Button("Set Up Later") { state.surface = .menu
        state.scenario = .signedOut
      }
      .buttonStyle(.borderless).foregroundStyle(.secondary).padding(.top, 4)
    }
    .frame(maxWidth: .infinity, alignment: state.companion ? .center : .leading)
  }

  private var approval: some View {
    VStack(alignment: state.companion ? .center : .leading, spacing: 12) {
      ProgressView().controlSize(.small)
      Text("Finish connecting in your browser").font(.headline)
      Text("Approve Halfway on Last.fm. This window will update when you’re connected.")
        .font(.callout).foregroundStyle(.secondary)
        .multilineTextAlignment(state.companion ? .center : .leading)
      HStack {
        Button("Reopen Browser") {
          state.notice = "The browser approval page would reopen. Use Simulate Approval below."
        }
        Button("Cancel") { state.scenario = .signedOut }
      }
    }
    .frame(maxWidth: .infinity, alignment: state.companion ? .center : .leading)
  }

  private var connected: some View {
    VStack(alignment: .leading, spacing: 18) {
      HStack(spacing: 12) {
        ExplorationAvatar(size: state.companion ? 48 : 32)
        VStack(alignment: .leading, spacing: 3) {
          Text("river.radio").font(.headline)
          Text("Connected to Last.fm").font(.callout).foregroundStyle(.secondary)
        }
        Spacer()
        Image(systemName: "checkmark.circle").foregroundStyle(.secondary)
      }
      Divider()
      HStack(alignment: .top, spacing: 12) {
        Image(nsImage: MenuBarIcon.image(for: .idle)).frame(width: 24, height: 24)
        VStack(alignment: .leading, spacing: 5) {
          Text("Find Halfway in your menu bar").font(.headline)
          Text("Play something in Music, then click this icon to see your scrobble progress.")
            .font(.callout).foregroundStyle(.secondary)
        }
      }
      Toggle("Open Halfway when I log in", isOn: $state.opensAtLogin)
        .toggleStyle(.checkbox)
      HStack {
        Button("Open Music") {
          state.scenario = .playing
          state.surface = .menu
        }
        .buttonStyle(.borderedProminent)
        Button("Done") { state.surface = .menu
          state.scenario = .idle
        }
      }
    }
    .padding(state.companion ? 18 : 0)
    .background {
      if state.companion {
        RoundedRectangle(cornerRadius: 12).fill(.quaternary.opacity(0.4))
      }
    }
  }
}
#endif
