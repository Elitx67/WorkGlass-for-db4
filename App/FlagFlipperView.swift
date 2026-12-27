import SwiftUI
import UIKit

// WorkGlass Home UI taken from WorkFile's Home screen (RootView.swift
// HomeView + WFTheme.swift), UI only, adapted for WorkGlass names/menus.
// All flag logic lives in FlagStore / AccessController / FlagStorage
// and is untouched by this view.

// MARK: - WorkFile design system, adapted (WG prefix)

private enum WGTheme {
  static let background = Color(uiColor: .systemGroupedBackground)
  static let cardStroke = Color(uiColor: .separator)
  static let inset = Color(uiColor: .tertiarySystemFill)
  static let secondaryText = Color.secondary
  static let faintText = Color(uiColor: .tertiaryLabel)
  static let accent = Color.primary
  static let onAccent = Color(uiColor: .systemBackground)
}

private struct WGBackground: View {
  var body: some View {
    ZStack {
      LinearGradient(
        colors: [WGTheme.background, Color(uiColor: .systemBackground)],
        startPoint: .top, endPoint: .bottom)
    }
    .ignoresSafeArea()
  }
}

private struct WGCard<Content: View>: View {
  var animated = true
  @ViewBuilder var content: Content
  var body: some View {
    let card = VStack(alignment: .leading, spacing: 12) { content }
      .padding(18)
      .frame(maxWidth: .infinity, alignment: .leading)
      .wgFrosted(cornerRadius: 20)
    if animated {
      card.wgBlurAppear()
    } else {
      card
    }
  }
}

private struct WGHeader: View {
  let title: String
  var subtitle: String? = nil
  var body: some View {
    VStack(alignment: .leading, spacing: 4) {
      Text(title)
        .font(.system(size: 34, weight: .bold))
        .tracking(-0.5)
        .foregroundStyle(.primary)
      if let subtitle {
        Text(subtitle)
          .font(.subheadline)
          .foregroundStyle(.secondary)
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(.top, 8)
  }
}

private struct WGSectionLabel: View {
  let title: String
  var body: some View {
    Text(title.uppercased())
      .font(.caption.weight(.semibold))
      .tracking(0.8)
      .foregroundStyle(.secondary)
      .frame(maxWidth: .infinity, alignment: .leading)
      .padding(.leading, 6)
  }
}

private struct WGPillButton: View {
  let title: String
  var systemImage: String? = nil
  var isBusy = false
  var isEnabled = true
  let action: () -> Void
  var body: some View {
    Button(action: action) {
      HStack(spacing: 8) {
        if isBusy {
          ProgressView().tint(WGTheme.onAccent)
        } else if let systemImage {
          Image(systemName: systemImage)
        }
        Text(title).font(.body.weight(.semibold))
      }
      .foregroundStyle(WGTheme.onAccent)
      .frame(maxWidth: .infinity)
      .padding(.vertical, 13)
      .background(WGTheme.accent.opacity(isEnabled ? 1 : 0.35))
      .clipShape(Capsule())
    }
    .disabled(!isEnabled || isBusy)
    .buttonStyle(WGPressStyle())
    .animation(.spring(response: 0.3, dampingFraction: 0.85), value: isBusy)
    .animation(.spring(response: 0.3, dampingFraction: 0.85), value: isEnabled)
  }
}

private struct WGGhostButton: View {
  let title: String
  var systemImage: String? = nil
  var isEnabled = true
  let action: () -> Void
  var body: some View {
    Button(action: action) {
      HStack(spacing: 8) {
        if let systemImage { Image(systemName: systemImage) }
        Text(title).font(.body.weight(.semibold))
      }
      .foregroundStyle(.primary)
      .frame(maxWidth: .infinity)
      .padding(.vertical, 12)
      .background(WGTheme.inset)
      .clipShape(Capsule())
    }
    .disabled(!isEnabled)
    .opacity(isEnabled ? 1 : 0.5)
    .buttonStyle(WGPressStyle())
    .animation(.spring(response: 0.3, dampingFraction: 0.85), value: isEnabled)
  }
}

private struct WGField: View {
  let placeholder: String
  @Binding var text: String
  var systemImage: String? = nil
  @FocusState private var focused: Bool
  var body: some View {
    HStack(spacing: 10) {
      if let systemImage {
        Image(systemName: systemImage)
          .foregroundStyle(.secondary)
      }
      TextField(placeholder, text: $text)
        .focused($focused)
        .textInputAutocapitalization(.never)
        .disableAutocorrection(true)
        .foregroundStyle(.primary)
      if !text.isEmpty {
        Button {
          withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) { text = "" }
        } label: {
          Image(systemName: "xmark.circle.fill")
            .foregroundStyle(.tertiary)
        }
        .buttonStyle(WGPressStyle())
        .accessibilityLabel("Clear search")
        .transition(.opacity.combined(with: .scale(scale: 0.8)))
      }
    }
    .padding(.horizontal, 14)
    .padding(.vertical, 12)
    .background(
      .ultraThinMaterial,
      in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    .overlay(
      RoundedRectangle(cornerRadius: 14, style: .continuous)
        .stroke(focused ? Color.primary.opacity(0.35) : WGTheme.cardStroke,
                lineWidth: focused ? 1 : 0.5))
    .animation(.spring(response: 0.3, dampingFraction: 0.85), value: focused)
    .animation(.spring(response: 0.3, dampingFraction: 0.85), value: text.isEmpty)
  }
}

private struct WGIconBubble: View {
  let systemImage: String
  var size: CGFloat = 42
  var body: some View {
    ZStack {
      Circle().fill(.ultraThinMaterial)
      Circle().stroke(WGTheme.cardStroke, lineWidth: 0.5)
      Image(systemName: systemImage)
        .font(.system(size: size * 0.44, weight: .semibold))
        .foregroundStyle(.primary)
    }
    .frame(width: size, height: size)
  }
}

private struct WGBadge: View {
  let title: String
  var filled = false
  var body: some View {
    Text(title)
      .font(.caption.weight(.bold))
      .foregroundStyle(filled ? WGTheme.onAccent : Color.primary)
      .padding(.horizontal, 10)
      .padding(.vertical, 4)
      .background(
        filled ? AnyShapeStyle(WGTheme.accent) : AnyShapeStyle(.ultraThinMaterial),
        in: Capsule())
      .overlay(Capsule().stroke(WGTheme.cardStroke, lineWidth: 0.5))
  }
}

private extension View {
  func wgFrosted(cornerRadius: CGFloat = 20) -> some View {
    self
      .background(
        Color(uiColor: .secondarySystemGroupedBackground),
        in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
      .overlay(
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
          .stroke(
            LinearGradient(
              colors: [Color.white.opacity(0.35), WGTheme.cardStroke],
              startPoint: .top, endPoint: .bottom),
            lineWidth: 0.5))
  }

  /// Gaussian blur-in from WorkFile (WFBlurAppear): blur + fade +
  /// slight rise, spring-driven. Used on header/cards/tiles only,
  /// never on the thousands of flag rows.
  func wgBlurAppear(delay: Double = 0) -> some View {
    modifier(WGBlurAppear(delay: delay))
  }

  /// Gentle appear transition for inserted cards/rows (WorkFile wfAppear).
  func wgAppear() -> some View {
    self.transition(.opacity.combined(with: .offset(y: 8)))
  }

  func wgScreen() -> some View {
    self
      .background(WGBackground())
      .tint(.primary)
      .toolbar(.hidden, for: .navigationBar)
  }
}

private struct WGBlurAppear: ViewModifier {
  var delay: Double = 0
  @State private var shown = false
  func body(content: Content) -> some View {
    content
      .opacity(shown ? 1 : 0)
      .blur(radius: shown ? 0 : 14)
      .offset(y: shown ? 0 : 10)
      .onAppear {
        withAnimation(
          .spring(response: 0.5, dampingFraction: 0.85).delay(delay)
        ) {
          shown = true
        }
      }
  }
}

private struct WGPressStyle: ButtonStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .scaleEffect(configuration.isPressed ? 0.97 : 1)
      .opacity(configuration.isPressed ? 0.85 : 1)
      .animation(.spring(response: 0.28, dampingFraction: 0.8),
                 value: configuration.isPressed)
  }
}

// MARK: - Home (WorkFile HomeView structure, adapted)

struct FlagFlipperView: View {
  @ObservedObject private var access = AccessController.shared
  @StateObject private var store = FlagStore()
  @State private var search = ""
  @State private var oldStatusBarOnly = false
  @State private var visibleLimit = 60
  @State private var guide: String? = nil
  @State private var changedOnly = false
  @State private var showingAddFlag = false
  @State private var showingCredits = false
  @State private var showingTutorial = false
  @AppStorage("wgIntroducingDone") private var introducingDone = false
  @State private var showingIntroducing = false

  private var visible: [FlagRecord] {
    store.records.filter { record in
      (!changedOnly || record.override == .on || record.override == .off)
        && (!oldStatusBarOnly
          || (record.key.domain == "SpringBoard"
            && (record.key.name == "Speakeasy"
              || record.key.name == "SpeakeasyNewStatusBar")))
        && (search.isEmpty || record.key.domain.localizedCaseInsensitiveContains(search)
          || record.key.name.localizedCaseInsensitiveContains(search))
    }
  }

  private var forcedCount: Int {
    store.records.filter { $0.override == .on || $0.override == .off }.count
  }

  var body: some View {
    let visibleRecords = visible
    ScrollViewReader { proxy in
      ScrollView {
        LazyVStack(alignment: .leading, spacing: 18) {
          HStack(alignment: .top) {
            WGHeader(title: "WorkGlass",
                     subtitle: "Browse and force system feature flags.")
            Spacer()
            Button { showingAddFlag = true } label: {
              WGIconBubble(systemImage: "plus", size: 40)
            }
            .buttonStyle(WGPressStyle())
            .accessibilityLabel("Add custom flag")
            Button { showingTutorial = true } label: {
              WGIconBubble(systemImage: "book.fill", size: 40)
            }
            .buttonStyle(WGPressStyle())
            .accessibilityLabel("Tutorial")
            Button { store.refresh() } label: {
              WGIconBubble(systemImage: "arrow.clockwise", size: 40)
            }
            .buttonStyle(WGPressStyle())
            .accessibilityLabel("Refresh flags")
          }

          WGSectionLabel(title: "Quick Access")
            .wgBlurAppear(delay: 0.05)
          LazyVGrid(
            columns: [GridItem(.flexible(), spacing: 14),
                      GridItem(.flexible(), spacing: 14)],
            spacing: 14
          ) {
            quickTile(
              title: "Disable Solarium",
              subtitle: "Go to Disable Solarium",
              icon: "circle.lefthalf.filled"
            ) {
              // Jump only: filter to Solarium results, never auto-force.
              changedOnly = false
              oldStatusBarOnly = false
              guide = nil
              search = "Solarium"
              withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
                proxy.scrollTo("flags-top", anchor: .top)
              }
            }
            quickTile(
              title: access.isReady ? "Access Ready" : "Prepare Access",
              subtitle: access.isReady ? "Flags can be changed" : "Tap to prepare access",
              icon: "key.fill"
            ) {
              if !access.isReady && !access.isWorking && DeviceGate.isSupported {
                access.prepare()
              }
            }
            quickTile(
              title: "\(store.liveDomainCount) Domains",
              subtitle: "\(store.records.count) flags",
              icon: "square.grid.2x2.fill"
            ) {
              changedOnly = false
              oldStatusBarOnly = false
              guide = nil
              search = ""
              withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
                proxy.scrollTo("flags-top", anchor: .top)
              }
            }
            quickTile(
              title: "\(forcedCount) Forced",
              subtitle: "Show forced values only",
              icon: "checkmark.circle.fill"
            ) {
              changedOnly = true
              oldStatusBarOnly = false
              guide = nil
              search = ""
              withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
                proxy.scrollTo("flags-top", anchor: .top)
              }
            }
          }
          quickTile(
            title: "Old Status Bar Icon",
            subtitle: "Speakeasy + SpeakeasyNewStatusBar",
            icon: "battery.100"
          ) { jump(proxy, guide: "oldStatusBar", search: "Speakeasy") }
          LazyVGrid(
            columns: [GridItem(.flexible(), spacing: 14),
                      GridItem(.flexible(), spacing: 14)],
            spacing: 14
          ) {
            quickTile(
            title: "iOS 15 Lock Screen",
            subtitle: "Autobahn (type manually)",
            icon: "lock.fill"
          ) { jump(proxy, guide: "autobahn", search: "Autobahn") }
          quickTile(
            title: "Lock Screen Clock Animation",
            subtitle: "SwiftUITimeAnimation",
            icon: "clock.fill"
          ) { jump(proxy, guide: "clockAnim", search: "SwiftUITimeAnimation") }
          quickTile(
            title: "Apple Intelligence Flags",
            subtitle: "Domino + SuperDomino",
            icon: "sparkles"
          ) { jump(proxy, guide: "domino", search: "Domino") }
          quickTile(
            title: "Old Photos UI",
            subtitle: "Lemonade",
            icon: "photo.fill"
          ) { jump(proxy, guide: "lemonade", search: "Lemonade") }
          }
          quickTile(
            title: "Disable Icon Glass",
            subtitle: "EnhancedGlass + SolariumCornerRadius",
            icon: "app.fill"
          ) { jump(proxy, guide: "iconGlass", search: "Glass") }
          quickTile(
            title: "Disable Share Sheet Glass",
            subtitle: "ShareSheetSolarium",
            icon: "square.and.arrow.up.fill"
          ) { jump(proxy, guide: "shareGlass", search: "ShareSheetSolarium") }
          quickTile(
            title: "License & Credits",
            subtitle: "RomashkaTea, LSNguyen, WintechYT, Adnan",
            icon: "doc.text.fill"
          ) {
            showingCredits = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
              withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
                proxy.scrollTo("credits", anchor: .top)
              }
            }
          }
          Text("Restart affected apps or the device after changing a flag.")
            .font(.caption)
            .foregroundStyle(WGTheme.faintText)
            .padding(.leading, 6)

          WGSectionLabel(title: "Access")
          statusCard

          WGSectionLabel(title: "About")
            .id("credits")
          creditsCard

          WGSectionLabel(title: "Search")
          WGCard {
            WGField(placeholder: "Flag or domain", text: $search,
                    systemImage: "magnifyingglass")
            Toggle(isOn: $changedOnly.animation(
              .spring(response: 0.35, dampingFraction: 0.85))) {
              Text("Show forced values only")
                .font(.subheadline)
                .foregroundStyle(.primary)
            }
            .tint(.primary)
          }

          HStack(spacing: 10) {
            WGSectionLabel(title: "Flags")
            WGBadge(title: "\(visibleRecords.count)")
            if store.isBusy {
              ProgressView()
                .transition(.opacity)
            }
          }
          .id("flags-top")

          if visibleRecords.isEmpty && guide == nil {
            WGCard(animated: false) {
              Text("No flags match")
                .font(.headline)
                .foregroundStyle(.primary)
              Text("Try a different search, or turn off the forced-only filter.")
                .font(.caption)
                .foregroundStyle(WGTheme.secondaryText)
            }
            .wgAppear()
          } else {
            if let guide { guideCard(guide) }
            ForEach(Array(visibleRecords.prefix(visibleLimit))) { record in
              flagCard(record)
            }
            if visibleRecords.count > visibleLimit {
              WGPillButton(
                title: "Show More (\(visibleRecords.count - visibleLimit) more)",
                systemImage: "chevron.down"
              ) {
                visibleLimit += 60
              }
            }
          }
        }
        .padding(.horizontal, 18)
        .padding(.bottom, 24)
      }
    }
    .wgScreen()
    .fullScreenCover(isPresented: $showingIntroducing) {
      IntroducingView { introducingDone = true; showingIntroducing = false }
        .interactiveDismissDisabled(true)
    }
    .sheet(isPresented: $showingTutorial) {
      TutorialView()
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
    .sheet(isPresented: $showingAddFlag) {
      AddCustomFlagView(store: store)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }
    .onAppear {
      store.refresh()
      if !introducingDone { showingIntroducing = true }
    }
    .onChange(of: access.isReady) { _, ready in if ready { store.refresh() } }
    .onChange(of: search) { _, value in
      visibleLimit = 60
      if value != "Speakeasy" { oldStatusBarOnly = false }
    }
    .onChange(of: changedOnly) { _, _ in visibleLimit = 60 }
  }

  private func jump(_ proxy: ScrollViewProxy, guide newGuide: String, search term: String) {
    changedOnly = false
    oldStatusBarOnly = newGuide == "oldStatusBar"
    guide = newGuide
    search = term
    visibleLimit = 60
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
      withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
        proxy.scrollTo("flags-top", anchor: .top)
      }
    }
  }

  private func quickTile(
    title: String, subtitle: String, icon: String,
    action: @escaping () -> Void
  ) -> some View {
    Button(action: action) {
      VStack(alignment: .leading, spacing: 10) {
        WGIconBubble(systemImage: icon, size: 48)
        VStack(alignment: .leading, spacing: 2) {
          Text(title)
            .font(.headline)
            .foregroundStyle(.primary)
            .multilineTextAlignment(.leading)
          Text(subtitle)
            .font(.caption)
            .foregroundStyle(WGTheme.secondaryText)
            .multilineTextAlignment(.leading)
        }
      }
      .padding(16)
      .frame(maxWidth: .infinity, alignment: .leading)
      .wgFrosted(cornerRadius: 20)
    }
    .buttonStyle(WGPressStyle())
    .wgBlurAppear(delay: 0.08)
  }

  // MARK: - Status / access

  private var statusCard: some View {
    WGCard {
      Text(store.message)
        .font(.subheadline)
        .foregroundStyle(.primary)
      if !access.isReady {
        WGPillButton(
          title: access.isWorking ? "Preparing Access…" : "Prepare Access",
          systemImage: "key.fill",
          isBusy: access.isWorking,
          isEnabled: DeviceGate.isSupported
        ) {
          access.prepare()
        }
        if access.isWorking {
          ProgressView(value: access.progress)
            .tint(.primary)
        }
        Text(access.message)
          .font(.caption)
          .foregroundStyle(WGTheme.secondaryText)
      }
      if store.needsOwnershipRepair {
        WGPillButton(
          title: "Repair Directory Ownership",
          systemImage: "wrench.and.screwdriver.fill",
          isEnabled: access.isReady
        ) {
          store.repairOwnership()
        }
      }
      Text("System definitions: \(store.liveDomainCount) live domains. An unspecified default is not an effective-state reading.")
        .font(.caption)
        .foregroundStyle(WGTheme.faintText)
    }
    .animation(.spring(response: 0.4, dampingFraction: 0.85), value: access.isReady)
    .animation(.spring(response: 0.4, dampingFraction: 0.85), value: access.isWorking)
    .animation(.spring(response: 0.4, dampingFraction: 0.85),
               value: store.needsOwnershipRepair)
  }

  // MARK: - Flag rows

  private func statusStyle(_ state: OverrideState) -> (text: String, filled: Bool) {
    switch state {
    case .on: return ("Forced on", true)
    case .off: return ("Forced off", true)
    case .inherited: return ("Use default", false)
    case .unread: return ("Not read", false)
    }
  }

  @ViewBuilder
  private func flagCard(_ record: FlagRecord) -> some View {
    let style = statusStyle(record.override)
    WGCard(animated: false) {
      HStack(alignment: .center, spacing: 12) {
        VStack(alignment: .leading, spacing: 4) {
          Text(record.key.name)
            .font(.headline)
            .foregroundStyle(.primary)
          Text(record.key.domain)
            .font(.caption)
            .foregroundStyle(WGTheme.secondaryText)
          HStack(spacing: 8) {
            WGBadge(title: style.text, filled: style.filled)
            Text("Definition: \(record.defaultLabel)")
              .font(.caption)
              .foregroundStyle(WGTheme.secondaryText)
          }
          if let phase = record.developmentPhase {
            Text("Phase: \(phase)")
              .font(.caption)
              .foregroundStyle(WGTheme.faintText)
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
          WGIconBubble(systemImage: "ellipsis", size: 40)
            .accessibilityLabel("Change \(record.key.domain) / \(record.key.name)")
        }
        .disabled(!access.isReady || store.isBusy || store.needsOwnershipRepair)
        .opacity(!access.isReady || store.isBusy || store.needsOwnershipRepair ? 0.35 : 1)
      }
    }
  }


  @ViewBuilder
  private func guideCard(_ guide: String) -> some View {
    WGCard(animated: false) {
      switch guide {
      case "oldStatusBar":
        Text("Old Status Bar Icon").font(.headline)
        Text("Force Off SpeakeasyNewStatusBar below. The base Speakeasy flag has no system definition, so it does not appear in the list. Type it manually: tap + at the top, type the domain and flag name exactly as written here, choose Force Off, then Add Flag. Restart the device after.")
          .font(.caption).foregroundStyle(WGTheme.secondaryText)
        Text("Domain: SpringBoard").font(.subheadline.monospaced())
        Text("Flag: Speakeasy").font(.subheadline.monospaced())
      case "autobahn":
        Text("iOS 15 Lock Screen").font(.headline)
        Text("Type it manually: tap + at the top, type the domain and flag name exactly as written here, choose Force Off, then Add Flag. Restart the device after. This brings back the old iOS 15 style lock screen.")
          .font(.caption).foregroundStyle(WGTheme.secondaryText)
        Text("Domain: SpringBoard").font(.subheadline.monospaced())
        Text("Flag: Autobahn").font(.subheadline.monospaced())
        Text("Note: set your wallpaper first. After this, wallpaper cannot be changed from Settings.")
          .font(.caption).foregroundStyle(WGTheme.secondaryText)
      case "clockAnim":
        Text("Lock Screen Clock Animation").font(.headline)
        Text("SpringBoard / SwiftUITimeAnimation controls the lock screen clock animation. Force Off to stop it, Use Default to bring it back. Restart the device after.")
          .font(.caption).foregroundStyle(WGTheme.secondaryText)
      case "domino":
        Text("Apple Intelligence Flags").font(.headline)
        Text("SpringBoard / Domino and SuperDomino are the Apple Intelligence feature flags. Force On to enable. This alone does not install the models, and SuperDomino may not exist on newer iOS. Restart the device after.")
          .font(.caption).foregroundStyle(WGTheme.secondaryText)
      case "lemonade":
        Text("Old Photos UI").font(.headline)
        Text("Photos / Lemonade controls the new Photos design. Force Off for the old Photos UI. Warning: with Solarium disabled, Photos can crash. Restart the device after.")
          .font(.caption).foregroundStyle(WGTheme.secondaryText)
      case "iconGlass":
        Text("Disable Icon Glass").font(.headline)
        Text("IconServices / EnhancedGlass and SolariumCornerRadius control the glass effect on app icons. Force Off both for flat icons. Restart the device after.")
          .font(.caption).foregroundStyle(WGTheme.secondaryText)
      case "shareGlass":
        Text("Disable Share Sheet Glass").font(.headline)
        Text("Sharing / ShareSheetSolarium controls Liquid Glass in the share sheet. Force Off for the flat share sheet. Restart the device after.")
          .font(.caption).foregroundStyle(WGTheme.secondaryText)
      default:
        EmptyView()
      }
    }
  }

  // MARK: - Credits

  private var creditsCard: some View {
    WGCard {
      Button {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
          showingCredits.toggle()
        }
      } label: {
        HStack {
          Text("License & Credits")
            .font(.headline)
            .foregroundStyle(.primary)
          Spacer()
          Image(systemName: "chevron.down")
            .foregroundStyle(.secondary)
            .rotationEffect(.degrees(showingCredits ? 180 : 0))
        }
      }
      .buttonStyle(WGPressStyle())
      if showingCredits {
        Group {
        creditRow("Original app", "ios-flagflipper")
        creditRow("Original author", "RomashkaTea")
        creditRow("License", "AGPL-3.0")
        creditRow("Informed by", "LSNguyen")
        creditRow("iPhone 17 crash report", "LSNguyen")
        creditRow("App name suggestion", "LSNguyen")
        creditRow("iOS 15 Lock Screen tip", "WintechYT")
        creditRow("WorkGlass developer", "Adnan")
        Divider()
        Link(destination: URL(string: "https://www.tiktok.com/@adnan.120hz")!) {
          Label("TikTok @adnan.120hz", systemImage: "music.note")
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.primary)
        }
        Link(destination: URL(string: "https://github.com/adnan120hz")!) {
          Label("GitHub adnan120hz", systemImage: "chevron.left.forwardslash.chevron.right")
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.primary)
        }
        Link(destination: URL(string: "https://github.com/adnan120hz/WorkGlass")!) {
          Label("WorkGlass on GitHub", systemImage: "arrow.up.right.square")
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.primary)
        }
        Text("WorkGlass is a fork of ios-flagflipper, the feature-flag flipper app by RomashkaTea, used under the GNU Affero General Public License v3.0 (AGPL-3.0). The full license text is in the LICENSE file in the source repository. LSNguyen informed Adnan that feature flags are available on iOS 27, reported the iPhone 17 crash issue, and suggested the app name WorkGlass. WintechYT shared the iOS 15 Lock Screen (Autobahn) tip. WorkGlass is developed by Adnan.")
          .font(.caption)
          .foregroundStyle(WGTheme.secondaryText)
        }
        .wgAppear()
      }
    }
  }

  private func creditRow(_ title: String, _ value: String) -> some View {
    HStack {
      Text(title)
        .font(.subheadline)
        .foregroundStyle(WGTheme.secondaryText)
      Spacer()
      Text(value)
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(.primary)
    }
  }
}

// MARK: - Add custom flag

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
      ScrollView {
        VStack(alignment: .leading, spacing: 18) {
          WGHeader(title: "Add Flag", subtitle: "Write a custom feature flag override.")
          WGSectionLabel(title: "Custom Flag")
          WGCard {
            WGField(placeholder: "Domain (for example: Global)",
                    text: $domain, systemImage: "square.grid.2x2")
            WGField(placeholder: "Flag name",
                    text: $name, systemImage: "flag")
            Picker("Initial override", selection: $enabled) {
              Text("Force On").tag(true)
              Text("Force Off").tag(false)
            }
            .pickerStyle(.segmented)
          }
          WGCard {
            Text("Writes an override entry to FeatureFlags/Domain/\(trimmedDomain.isEmpty ? "<domain>" : trimmedDomain).plist. The flag does not need an existing system definition.")
              .font(.caption)
              .foregroundStyle(WGTheme.secondaryText)
            if !access.isReady {
              Text("Access is not ready yet. Go back and tap Prepare Access first, then the Add Flag button will be enabled.")
                .font(.caption)
                .foregroundStyle(.primary)
            }
            if let errorText {
              Text(errorText)
                .font(.caption)
                .foregroundStyle(.primary)
            }
          }
          WGPillButton(title: "Add Flag", systemImage: "plus.circle.fill",
                       isEnabled: canAdd) {
            guard store.addCustomFlag(
              domain: trimmedDomain, name: trimmedName, enabled: enabled
            ) else {
              errorText = store.message
              return
            }
            dismiss()
          }
          WGGhostButton(title: "Cancel") { dismiss() }
        }
        .padding(.horizontal, 18)
        .padding(.bottom, 24)
      }
      .wgScreen()
    }
  }
}

// MARK: - Introducing

private struct IntroducingView: View {
  @Environment(\.openURL) private var openURL
  @State private var openedTikTok = false
  var onDone: () -> Void

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 18) {
        WGHeader(title: "Introducing WorkGlass",
                 subtitle: "Feature Flags for iOS.")
        WGCard {
          HStack(spacing: 16) {
            Image("WGLogo")
              .resizable()
              .scaledToFit()
              .frame(width: 76, height: 76)
              .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            VStack(alignment: .leading, spacing: 4) {
              Text("WorkGlass")
                .font(.headline)
                .foregroundStyle(.primary)
              Text("Browse system feature flags and force them on, off, or back to default. Restart affected apps or the device after changing a flag.")
                .font(.caption)
                .foregroundStyle(WGTheme.secondaryText)
            }
          }
        }
        WGSectionLabel(title: "Before You Start")
        WGCard {
          Text("Open my TikTok first, then come back and tap Continue.")
            .font(.subheadline)
            .foregroundStyle(WGTheme.secondaryText)
          WGPillButton(title: "Open TikTok @adnan.120hz",
                       systemImage: "music.note") {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
              openedTikTok = true
            }
            openURL(URL(string: "https://www.tiktok.com/@adnan.120hz")!)
          }
          WGGhostButton(title: "GitHub adnan120hz",
                        systemImage: "chevron.left.forwardslash.chevron.right") {
            openURL(URL(string: "https://github.com/adnan120hz")!)
          }
          WGPillButton(title: "Continue", isEnabled: openedTikTok) {
            onDone()
          }
        }
        WGSectionLabel(title: "License & Credits")
          .wgBlurAppear(delay: 0.15)
        WGCard {
          Text("WorkGlass uses ios-flagflipper by RomashkaTea as its main engine, under AGPL-3.0. Informed by: LSNguyen, who also reported the iPhone 17 crash issue and suggested the name WorkGlass. iOS 15 Lock Screen tip by WintechYT.")
            .font(.caption)
            .foregroundStyle(WGTheme.secondaryText)
        }
      }
      .padding(.horizontal, 18)
      .padding(.bottom, 24)
    }
    .wgScreen()
  }
}

// MARK: - Tutorial

private struct TutorialView: View {
  @Environment(\.dismiss) private var dismiss

  private let steps = [
    "Search Solarium",
    "Find Solarium SwiftUI",
    "Force off",
    "Restart",
    "See the result",
  ]

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 18) {
        HStack(alignment: .top) {
          WGHeader(title: "Tutorial", subtitle: "Disable Solarium in 5 steps.")
          Spacer()
          Button { dismiss() } label: {
            WGIconBubble(systemImage: "xmark", size: 40)
          }
          .buttonStyle(WGPressStyle())
          .accessibilityLabel("Close tutorial")
        }
        .wgBlurAppear()

        WGSectionLabel(title: "Disable Solarium")
          .wgBlurAppear(delay: 0.05)
        WGCard {
          ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
            HStack(alignment: .center, spacing: 14) {
              ZStack {
                Circle().fill(.ultraThinMaterial)
                Circle().stroke(WGTheme.cardStroke, lineWidth: 0.5)
                Text("\(index + 1)")
                  .font(.headline)
                  .foregroundStyle(.primary)
              }
              .frame(width: 40, height: 40)
              Text(step)
                .font(.headline)
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 2)
            if index < steps.count - 1 {
              Divider().padding(.leading, 54)
            }
          }
        }

        WGSectionLabel(title: "Warning")
          .wgBlurAppear(delay: 0.1)
        WGCard {
          HStack(alignment: .top, spacing: 14) {
            WGIconBubble(systemImage: "exclamationmark.triangle.fill", size: 40)
            VStack(alignment: .leading, spacing: 6) {
              Text("Some apps may crash")
                .font(.headline)
                .foregroundStyle(.primary)
              Text("After disabling Solarium, some apps will crash, such as Photos. The keyboard may also look broken.")
                .font(.subheadline)
                .foregroundStyle(WGTheme.secondaryText)
              Text("To fix the keyboard appearance, turn on Increase Contrast in Settings > Accessibility > Display & Text Size.")
                .font(.subheadline)
                .foregroundStyle(WGTheme.secondaryText)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
          }
        }
      }
      .padding(.horizontal, 18)
      .padding(.top, 18)
      .padding(.bottom, 24)
    }
    .wgScreen()
  }
}
