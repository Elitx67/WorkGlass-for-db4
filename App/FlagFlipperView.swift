import SwiftUI

// WorkGlass — space-themed UI. Presentation only: all flag logic lives in
// FlagStore / AccessController / FlagStorage and is untouched by this view.

private enum Space {
  static let deep = Color(red: 0.03, green: 0.02, blue: 0.10)
  static let navy = Color(red: 0.05, green: 0.06, blue: 0.22)
  static let violet = Color(red: 0.24, green: 0.10, blue: 0.45)
  static let magenta = Color(red: 0.45, green: 0.13, blue: 0.55)
  static let cyan = Color(red: 0.25, green: 0.75, blue: 1.0)
  static let card = Color.white.opacity(0.78)
  static let cardBorder = Color.white.opacity(0.65)
  static let ink = Color(red: 0.07, green: 0.07, blue: 0.14)
  static let subtext = Color(red: 0.32, green: 0.32, blue: 0.42)
  static let faint = Color(red: 0.48, green: 0.48, blue: 0.58)
  static let accent = Color(red: 0.35, green: 0.16, blue: 0.85)
}

private struct SpaceBackground: View {
  var body: some View {
    ZStack {
      LinearGradient(
        colors: [Space.deep, Space.navy, Space.violet, Space.deep],
        startPoint: .topLeading, endPoint: .bottomTrailing)
      RadialGradient(
        colors: [Space.magenta.opacity(0.45), .clear],
        center: UnitPoint(x: 0.85, y: 0.08), startRadius: 10, endRadius: 420)
      RadialGradient(
        colors: [Space.cyan.opacity(0.28), .clear],
        center: UnitPoint(x: 0.08, y: 0.30), startRadius: 10, endRadius: 380)
      GeometryReader { geo in
        ForEach(0..<90, id: \.self) { i in
          let seed = Double((i * 2654435761) % 10000) / 10000.0
          let seed2 = Double((i * 40503 + 12345) % 10000) / 10000.0
          Circle()
            .fill(Color.white.opacity(0.25 + seed * 0.65))
            .frame(width: seed > 0.9 ? 2.4 : 1.3, height: seed > 0.9 ? 2.4 : 1.3)
            .position(x: seed * geo.size.width, y: seed2 * geo.size.height)
        }
      }
    }
    .ignoresSafeArea()
  }
}

private struct GlassCard<Content: View>: View {
  @ViewBuilder var content: Content
  var body: some View {
    content
      .padding(16)
      .frame(maxWidth: .infinity, alignment: .leading)
      .background(
        RoundedRectangle(cornerRadius: 18, style: .continuous)
          .fill(.ultraThinMaterial)
          .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
              .fill(Space.card))
          .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
              .strokeBorder(Space.cardBorder, lineWidth: 1))
          .shadow(color: Color.black.opacity(0.18), radius: 12, y: 5))
  }
}

struct FlagFlipperView: View {
  @ObservedObject private var access = AccessController.shared
  @StateObject private var store = FlagStore()
  @State private var search = ""
  @State private var changedOnly = false
  @State private var showingAddFlag = false
  @State private var showingCredits = false
  @AppStorage("wgIntroducingDone") private var introducingDone = false
  @State private var showingIntroducing = false

  private var visible: [FlagRecord] {
    store.records.filter { record in
      (!changedOnly || record.override == .on || record.override == .off)
        && (search.isEmpty || record.key.domain.localizedCaseInsensitiveContains(search)
          || record.key.name.localizedCaseInsensitiveContains(search))
    }
  }

  private var forcedCount: Int {
    store.records.filter { $0.override == .on || $0.override == .off }.count
  }

  var body: some View {
    ZStack {
      SpaceBackground()
      ScrollView {
        LazyVStack(alignment: .leading, spacing: 12) {
          headerCard
          sectionHeader("Access")
          statusCard
          sectionHeader("Search")
          controlsCard
          flagsHeader
          if visible.isEmpty {
            GlassCard {
              VStack(spacing: 6) {
                Image(systemName: "moon.stars")
                  .font(.title2)
                  .foregroundStyle(Space.accent)
                Text("No flags match")
                  .font(.headline)
                  .foregroundStyle(Space.ink)
                Text("Try a different search, or turn off the forced-only filter.")
                  .font(.caption)
                  .foregroundStyle(Space.subtext)
                  .multilineTextAlignment(.center)
              }
              .frame(maxWidth: .infinity)
            }
          } else {
            ForEach(visible) { record in
              flagCard(record)
            }
          }
          sectionHeader("About")
          creditsCard
          Text("Restart affected apps or the device after changing a flag.")
            .font(.caption2)
            .foregroundStyle(Color.white.opacity(0.65))
            .multilineTextAlignment(.center)
            .padding(.top, 2)
            .padding(.bottom, 24)
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
      }
    }
    .navigationTitle("WorkGlass")
    .navigationBarTitleDisplayMode(.inline)
    .toolbarColorScheme(.dark, for: .navigationBar)
    .toolbarBackground(.hidden, for: .navigationBar)
    .tint(Space.cyan)
    .toolbar {
      ToolbarItem(placement: .primaryAction) {
        Button("Add Flag", systemImage: "plus.circle.fill") { showingAddFlag = true }
          .disabled(!access.isReady || store.isBusy || store.needsOwnershipRepair)
          .accessibilityLabel("Add custom flag")
      }
      ToolbarItem(placement: .primaryAction) {
        Button("Refresh", systemImage: "arrow.clockwise") { store.refresh() }
          .accessibilityLabel("Refresh flags")
      }
    }
    .fullScreenCover(isPresented: $showingIntroducing) {
      IntroducingView { introducingDone = true; showingIntroducing = false }
        .interactiveDismissDisabled(true)
    }
    .sheet(isPresented: $showingAddFlag) {
      AddCustomFlagView(store: store)
    }
    .onAppear {
      store.refresh()
      if !introducingDone { showingIntroducing = true }
    }
    .onChange(of: access.isReady) { _, ready in if ready { store.refresh() } }
  }

  private func sectionHeader(_ title: String) -> some View {
    Text(title.uppercased())
      .font(.caption.weight(.bold))
      .tracking(1.2)
      .foregroundStyle(Color.white.opacity(0.75))
      .padding(.leading, 4)
      .padding(.top, 8)
  }

  // MARK: - Header

  private var headerCard: some View {
    GlassCard {
      HStack(spacing: 16) {
        Image("WGLogo")
          .resizable()
          .scaledToFit()
          .frame(width: 76, height: 76)
          .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
          .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
              .strokeBorder(Space.cardBorder, lineWidth: 1))
          .shadow(color: Space.violet.opacity(0.8), radius: 14, y: 6)
        VStack(alignment: .leading, spacing: 5) {
          Text("WorkGlass")
            .font(.system(size: 30, weight: .bold, design: .rounded))
            .foregroundStyle(Space.ink)
          Text("Feature Flags")
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Space.accent)
          HStack(spacing: 6) {
            Circle()
              .fill(access.isReady ? Color.green : Color.orange)
              .frame(width: 8, height: 8)
            Text(access.isReady ? "Access ready" : "Access not prepared")
              .font(.caption.weight(.medium))
              .foregroundStyle(Space.subtext)
          }
        }
        Spacer(minLength: 0)
      }
      HStack(spacing: 10) {
        statPill(value: "\(store.liveDomainCount)", label: "live domains")
        statPill(value: "\(store.records.count)", label: "flags")
        statPill(value: "\(forcedCount)", label: "forced")
      }
      .padding(.top, 14)
    }
  }

  private func statPill(value: String, label: String) -> some View {
    VStack(spacing: 1) {
      Text(value)
        .font(.headline)
        .foregroundStyle(Space.ink)
      Text(label)
        .font(.caption2)
        .foregroundStyle(Space.subtext)
    }
    .frame(maxWidth: .infinity)
    .padding(.vertical, 9)
    .background(
      RoundedRectangle(cornerRadius: 14, style: .continuous)
        .fill(Color.white.opacity(0.55))
        .overlay(
          RoundedRectangle(cornerRadius: 14, style: .continuous)
            .strokeBorder(Color.white.opacity(0.8), lineWidth: 1)))
  }

  // MARK: - Status / access

  private var statusCard: some View {
    GlassCard {
      VStack(alignment: .leading, spacing: 10) {
        Text(store.message)
          .font(.subheadline)
          .foregroundStyle(Space.ink)
        if !access.isReady {
          Button {
            access.prepare()
          } label: {
            HStack {
              if access.isWorking {
                ProgressView().tint(.white)
              } else {
                Image(systemName: "key.fill")
              }
              Text(access.isWorking ? "Preparing Access…" : "Prepare Access")
                .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
              RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(LinearGradient(
                  colors: [Space.violet, Space.magenta],
                  startPoint: .leading, endPoint: .trailing)))
            .foregroundStyle(.white)
          }
          .disabled(access.isWorking || !DeviceGate.isSupported)
          .opacity(access.isWorking || !DeviceGate.isSupported ? 0.55 : 1)
          if access.isWorking {
            ProgressView(value: access.progress)
              .tint(Space.accent)
          }
          Text(access.message)
            .font(.caption)
            .foregroundStyle(Space.subtext)
        }
        if store.needsOwnershipRepair {
          Button {
            store.repairOwnership()
          } label: {
            Label("Repair Directory Ownership", systemImage: "wrench.and.screwdriver.fill")
              .fontWeight(.semibold)
              .frame(maxWidth: .infinity)
              .padding(.vertical, 12)
              .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                  .fill(Color.orange.opacity(0.85)))
              .foregroundStyle(.white)
          }
          .disabled(!access.isReady)
          .opacity(access.isReady ? 1 : 0.55)
        }
        Text("System definitions: \(store.liveDomainCount) live domains. An unspecified default is not an effective-state reading.")
          .font(.caption2)
          .foregroundStyle(Space.faint)
      }
    }
  }

  // MARK: - Search / filter

  private var controlsCard: some View {
    GlassCard {
      VStack(spacing: 12) {
        HStack(spacing: 9) {
          Image(systemName: "magnifyingglass")
            .foregroundStyle(Space.subtext)
          TextField("Flag or domain", text: $search)
            .foregroundStyle(Space.ink)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
          if !search.isEmpty {
            Button {
              search = ""
            } label: {
              Image(systemName: "xmark.circle.fill")
                .foregroundStyle(Space.subtext)
            }
            .accessibilityLabel("Clear search")
          }
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 11)
        .background(
          RoundedRectangle(cornerRadius: 14, style: .continuous)
            .fill(Color.white.opacity(0.65))
            .overlay(
              RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color.white.opacity(0.8), lineWidth: 1)))
        Toggle(isOn: $changedOnly) {
          Label("Show forced values only", systemImage: "line.3.horizontal.decrease.circle")
            .font(.subheadline)
            .foregroundStyle(Space.ink)
        }
        .tint(Space.magenta)
      }
    }
  }

  private var flagsHeader: some View {
    HStack {
      Text("Flags")
        .font(.title3.weight(.bold))
        .foregroundStyle(.white)
      Text("\(visible.count)")
        .font(.caption.weight(.bold))
        .foregroundStyle(.white)
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(Capsule().fill(Space.violet))
      Spacer()
      if store.isBusy {
        ProgressView().tint(Space.accent)
      }
    }
    .padding(.top, 4)
  }

  // MARK: - Flag cards

  private func statusStyle(_ state: OverrideState) -> (text: String, color: Color, icon: String) {
    switch state {
    case .on: return ("Forced on", .green, "checkmark.circle.fill")
    case .off: return ("Forced off", .red, "xmark.circle.fill")
    case .inherited: return ("Use default", Space.cyan, "arrow.uturn.backward.circle.fill")
    case .unread: return ("Not read", .orange, "questionmark.circle.fill")
    }
  }

  @ViewBuilder
  private func flagCard(_ record: FlagRecord) -> some View {
    let style = statusStyle(record.override)
    GlassCard {
      HStack(alignment: .center, spacing: 12) {
        VStack(alignment: .leading, spacing: 5) {
          Text(record.key.name)
            .font(.body.weight(.semibold))
            .foregroundStyle(Space.ink)
            .textSelection(.enabled)
          Text(record.key.domain)
            .font(.caption)
            .foregroundStyle(Space.accent)
            .textSelection(.enabled)
          HStack(spacing: 6) {
            Label(style.text, systemImage: style.icon)
              .font(.caption2.weight(.bold))
              .foregroundStyle(.white)
              .padding(.horizontal, 8)
              .padding(.vertical, 3)
              .background(Capsule().fill(style.color.opacity(0.75)))
            Text("Definition: \(record.defaultLabel)")
              .font(.caption2)
              .foregroundStyle(Space.subtext)
          }
          if let phase = record.developmentPhase {
            Text("Phase: \(phase)")
              .font(.caption2)
              .foregroundStyle(Space.faint)
          }
        }
        Spacer(minLength: 0)
        Menu {
          Button("Force On", systemImage: "checkmark.circle") {
            store.set(record.key, enabled: true)
          }
          Button("Force Off", systemImage: "xmark.circle") {
            store.set(record.key, enabled: false)
          }
          Button("Use Default", systemImage: "arrow.uturn.backward") {
            store.set(record.key, enabled: nil)
          }
        } label: {
          Image(systemName: "ellipsis.circle.fill")
            .font(.title2)
            .foregroundStyle(Space.accent)
            .accessibilityLabel("Change \(record.key.domain) / \(record.key.name)")
        }
        .disabled(!access.isReady || store.isBusy || store.needsOwnershipRepair)
        .opacity(!access.isReady || store.isBusy || store.needsOwnershipRepair ? 0.35 : 1)
      }
    }
  }

  // MARK: - Credits

  private var creditsCard: some View {
    GlassCard {
      VStack(alignment: .leading, spacing: 10) {
        Button {
          withAnimation(.easeInOut(duration: 0.2)) { showingCredits.toggle() }
        } label: {
          HStack {
            Label("License & Credits", systemImage: "doc.text.fill")
              .font(.headline)
              .foregroundStyle(Space.ink)
            Spacer()
            Image(systemName: showingCredits ? "chevron.up" : "chevron.down")
              .foregroundStyle(Space.subtext)
          }
        }
        if showingCredits {
          creditRow("Original app", "ios-flagflipper")
          creditRow("Original author", "RomashkaTea")
          creditRow("License", "AGPL-3.0")
          creditRow("Informed by", "LSNguyen")
          Divider()
          Link(destination: URL(string: "https://www.tiktok.com/@adnan.120hz")!) {
            Label("TikTok @adnan.120hz", systemImage: "music.note")
              .font(.subheadline.weight(.semibold))
              .foregroundStyle(Space.accent)
          }
          Link(destination: URL(string: "https://github.com/adnan120hz")!) {
            Label("GitHub adnan120hz", systemImage: "chevron.left.forwardslash.chevron.right")
              .font(.subheadline.weight(.semibold))
              .foregroundStyle(Space.accent)
          }
          Link(destination: URL(string: "https://github.com/adnan120hz/WorkGlass")!) {
            Label("WorkGlass on GitHub", systemImage: "arrow.up.right.square")
              .font(.subheadline.weight(.semibold))
              .foregroundStyle(Space.accent)
          }
          Text("WorkGlass is a renamed fork of ios-flagflipper by RomashkaTea, used under the GNU Affero General Public License v3.0. The full license text is in the LICENSE file in the source repository. LSNguyen is credited for informing us about this app.")
            .font(.caption)
            .foregroundStyle(Space.subtext)
        }
      }
    }
  }

  private func creditRow(_ title: String, _ value: String) -> some View {
    HStack {
      Text(title)
        .font(.subheadline)
        .foregroundStyle(Space.subtext)
      Spacer()
      Text(value)
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(Space.ink)
    }
  }
}

private struct AddCustomFlagView: View {
  @Environment(\.dismiss) private var dismiss
  @ObservedObject var store: FlagStore
  @ObservedObject private var access = AccessController.shared
  @State private var domain = ""
  @State private var name = ""
  @State private var enabled = true
  @State private var errorText: String?

  private var trimmedDomain: String {
    domain.trimmingCharacters(in: .whitespacesAndNewlines)
  }

  private var trimmedName: String {
    name.trimmingCharacters(in: .whitespacesAndNewlines)
  }

  private var canAdd: Bool {
    access.isReady && !store.isBusy && !store.needsOwnershipRepair
      && !trimmedDomain.isEmpty && !trimmedName.isEmpty
  }

  var body: some View {
    NavigationStack {
      ZStack {
        SpaceBackground()
        ScrollView {
          VStack(spacing: 14) {
            GlassCard {
              VStack(alignment: .leading, spacing: 14) {
                Text("Custom Flag")
                  .font(.headline)
                  .foregroundStyle(Space.ink)
                field("Domain (for example: Global)", text: $domain)
                field("Flag name", text: $name)
                Picker("Initial override", selection: $enabled) {
                  Text("Force On").tag(true)
                  Text("Force Off").tag(false)
                }
                .pickerStyle(.segmented)
              }
            }
            GlassCard {
              VStack(alignment: .leading, spacing: 8) {
                Text("Writes an override entry to FeatureFlags/Domain/\(trimmedDomain.isEmpty ? "<domain>" : trimmedDomain).plist. The flag does not need an existing system definition.")
                  .font(.caption)
                  .foregroundStyle(Space.subtext)
                if let errorText {
                  Text(errorText)
                    .font(.caption)
                    .foregroundStyle(.red)
                }
              }
            }
          }
          .padding(16)
        }
      }
      .navigationTitle("Add Custom Flag")
      .navigationBarTitleDisplayMode(.inline)
      .toolbarColorScheme(.dark, for: .navigationBar)
      .toolbarBackground(.hidden, for: .navigationBar)
      .tint(Space.accent)
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button("Cancel") { dismiss() }
        }
        ToolbarItem(placement: .confirmationAction) {
          Button("Add") {
            guard store.addCustomFlag(
              domain: trimmedDomain, name: trimmedName, enabled: enabled
            ) else {
              errorText = store.message
              return
            }
            dismiss()
          }
          .disabled(!canAdd)
        }
      }
    }
  }

  private func field(_ placeholder: String, text: Binding<String>) -> some View {
    TextField(placeholder, text: text)
      .foregroundStyle(Space.ink)
      .textInputAutocapitalization(.never)
      .autocorrectionDisabled()
      .padding(.horizontal, 13)
      .padding(.vertical, 11)
      .background(
        RoundedRectangle(cornerRadius: 14, style: .continuous)
          .fill(Color.white.opacity(0.65))
          .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
              .strokeBorder(Color.white.opacity(0.8), lineWidth: 1)))
  }
}


private struct IntroducingView: View {
  @Environment(\.openURL) private var openURL
  @State private var openedTikTok = false
  var onDone: () -> Void

  var body: some View {
    ZStack {
      SpaceBackground()
      ScrollView {
        VStack(spacing: 14) {
          GlassCard {
            VStack(spacing: 12) {
              Image("WGLogo")
                .resizable()
                .scaledToFit()
                .frame(width: 96, height: 96)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
              Text("Introducing WorkGlass")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(Space.ink)
                .multilineTextAlignment(.center)
              Text("Feature Flags for iOS. Browse system feature flags and force them on, off, or back to default. Restart affected apps or the device after changing a flag.")
                .font(.subheadline)
                .foregroundStyle(Space.subtext)
                .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
          }
          GlassCard {
            VStack(alignment: .leading, spacing: 12) {
              Text("BEFORE YOU START")
                .font(.caption.weight(.bold))
                .tracking(1.2)
                .foregroundStyle(Space.faint)
              Text("Open my TikTok first, then come back and tap Continue.")
                .font(.subheadline)
                .foregroundStyle(Space.subtext)
              Button {
                openedTikTok = true
                openURL(URL(string: "https://www.tiktok.com/@adnan.120hz")!)
              } label: {
                Label("Open TikTok @adnan.120hz", systemImage: "music.note")
                  .fontWeight(.semibold)
                  .frame(maxWidth: .infinity)
                  .padding(.vertical, 13)
                  .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                      .fill(Color.black))
                  .foregroundStyle(.white)
              }
              Button {
                openURL(URL(string: "https://github.com/adnan120hz")!)
              } label: {
                Label("GitHub adnan120hz", systemImage: "chevron.left.forwardslash.chevron.right")
                  .fontWeight(.semibold)
                  .frame(maxWidth: .infinity)
                  .padding(.vertical, 13)
                  .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                      .fill(Color.white.opacity(0.65))
                      .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                          .strokeBorder(Color.white.opacity(0.8), lineWidth: 1)))
                  .foregroundStyle(Space.ink)
              }
              Button {
                onDone()
              } label: {
                Text("Continue")
                  .fontWeight(.semibold)
                  .frame(maxWidth: .infinity)
                  .padding(.vertical, 13)
                  .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                      .fill(LinearGradient(
                        colors: [Space.violet, Space.magenta],
                        startPoint: .leading, endPoint: .trailing)))
                  .foregroundStyle(.white)
              }
              .disabled(!openedTikTok)
              .opacity(openedTikTok ? 1 : 0.45)
            }
          }
          GlassCard {
            VStack(alignment: .leading, spacing: 8) {
              Text("LICENSE & CREDITS")
                .font(.caption.weight(.bold))
                .tracking(1.2)
                .foregroundStyle(Space.faint)
              Text("WorkGlass is a renamed fork of ios-flagflipper by RomashkaTea, used under AGPL-3.0. Informed by: LSNguyen.")
                .font(.caption)
                .foregroundStyle(Space.subtext)
            }
          }
        }
        .padding(16)
      }
    }
  }
}
