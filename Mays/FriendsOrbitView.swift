import SwiftUI

// مدار الأصدقاء (Friends Orbit, 2026-12-23): one sky, every shared journey its own star — never
// personal habits or My Sky data (JourneyService.states is already exclusively shared-journey
// data; see the source-scan test in WahjTests/JourneyActiveLimitTests.swift). Reuses My Sky's
// actual drawing and orbit components (ConstellationDrawing, OrbitRings) for visual consistency,
// and — as of this round — My Sky's actual pinch-zoom/pan camera too (Lamis/SkyCamera.swift,
// extracted from Lujain/MySkyView.swift so both skies navigate the same way without sharing any
// personal-habit state). Still its own screen with its own data source and selection interaction.
struct FriendsOrbitView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(JourneyService.self) private var service
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // Opens the existing journey detail screen (FriendsListView, via FriendsTab's own navigation)
    // for a given journey id — the selected star never reimplements completing or encouraging.
    var onViewJourney: (String) -> Void = { _ in }

    @State private var selectedID: String?
    @State private var isConfirmingDelete = false
    @State private var isDeleting = false
    @State private var actionError: String?

    // Same camera state shape and limits as My Sky (Lujain/MySkyView.swift:26-46), driven
    // through the shared Lamis/SkyCamera.swift math/gestures instead of a private copy of it.
    @State private var zoom: CGFloat = 1
    @State private var pan: CGSize = .zero
    @GestureState(resetTransaction: Transaction(animation: .spring(duration: 0.45, bounce: 0.15)))
    private var drag: CGSize = .zero
    @GestureState(resetTransaction: Transaction(animation: .spring(duration: 0.45, bounce: 0.15)))
    private var pinch: (scale: CGFloat, anchor: CGSize) = (1, .zero)
    // The camera as it was right before focusing on a star, restored when deselecting
    // (2026-12-23: "restore the previous zoom and pan position" — My Sky's own `focus` has no
    // reverse, since nothing in My Sky deselects; Friends Orbit's selection does, so it needs one).
    @State private var cameraBeforeSelection: (zoom: CGFloat, pan: CGSize)?
    private let maxPan: CGFloat = 70
    private let zoomRange: ClosedRange<CGFloat> = 1...1.8

    private var journeys: [JourneyState] { service.states }
    private var selected: JourneyState? { journeys.first { $0.id == selectedID } }

    // A simple, deterministic scatter so journeys keep their relative position between
    // appearances (2026-12-23: "preserve the positions of the other stars" on return) — not
    // random per redraw, just spread evenly around the sky in a loose ring.
    private func scatterPoint(_ index: Int, of count: Int, in size: CGSize) -> CGPoint {
        guard count > 0 else { return CGPoint(x: size.width / 2, y: size.height / 2) }
        let angle = (2 * Double.pi * Double(index) / Double(max(count, 1))) - .pi / 2
        let radiusX = size.width * 0.36
        let radiusY = size.height * 0.26
        return CGPoint(
            x: size.width / 2 + radiusX * cos(angle),
            y: size.height / 2 + radiusY * sin(angle) + size.height * 0.06
        )
    }

    var body: some View {
        ZStack {
            // SpaceBackground and the distant-stars layer are full-screen siblings, not inside
            // the padded content below — same structure as My Sky (Lujain/MySkyView.swift:92-108,
            // where SpaceBackground sits outside the VStack that gets `.padding(.horizontal, 20)`).
            // Padding the whole ZStack here (as before) narrowed the background itself, showing
            // the app's black base through the margins on both sides (2026-12-23 real-device find).
            SpaceBackground()

            // The exact same far-stars/shooting-star layer as My Sky (Lujain/MySkyView.swift
            // DistantStars, reused directly — 2026-12-23 correction: not a new design, the real
            // one) — this alone does most of the work of making the sky feel alive rather than a
            // small drawing floating in empty space.
            TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: reduceMotion)) { context in
                DistantStars(time: context.date.timeIntervalSinceReferenceDate,
                             moving: !reduceMotion, shootingStars: !reduceMotion)
            }
            .accessibilityHidden(true)

            VStack(spacing: 0) {
                header
                if journeys.isEmpty {
                    emptyState
                } else {
                    GeometryReader { geometry in
                        sky(in: geometry.size)
                    }
                }
            }
            .padding(.horizontal, 22)
            .padding(.top, 14)

            if let selected {
                detailPanel(selected)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .environment(\.layoutDirection, appLayoutDirection)
        // Same pattern as the other screens pushed in this stack (FriendChooseStarView.swift):
        // this screen draws its own back button in `header`, so the system one must not also
        // show — fixes a real duplicate-back-button issue found during device testing (2026-12-23).
        .toolbar(.hidden, for: .navigationBar)
        .confirmationDialog("حذف هذي الرحلة نهائيًا لجميع المشاركين؟", isPresented: $isConfirmingDelete, titleVisibility: .visible) {
            Button("حذف للجميع", role: .destructive) {
                if let id = selectedID { deleteForEveryone(id) }
            }
            Button("إلغاء", role: .cancel) {}
        } message: {
            Text("تختفي نهائيًا عند كل المشاركين بعد مزامنة أجهزتهم. ما ينحذف تقدمهم الشخصي الآخر.")
        }
        .alert("ما قدرنا نكمل العملية", isPresented: Binding(
            get: { actionError != nil }, set: { if !$0 { actionError = nil } }
        )) {
            Button("تمام", role: .cancel) {}
        } message: {
            Text(actionError ?? "")
        }
    }

    private var header: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "chevron.backward")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(AppTheme.accent)
                    .frame(width: 44, height: 44)
                    .background(AppTheme.surface, in: Circle())
                    .overlay { Circle().stroke(AppTheme.accent, lineWidth: 1) }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("رجوع")

            Text("مدار الأصدقاء")
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(AppTheme.text)

            Spacer()

            // My Sky's own recenter button, reused as-is — same icon, same glass circle, same
            // position relative to the title (Lujain/MySkyView.swift:171-184), same `isMoved`
            // condition (only while the camera has actually drifted from rest). Only shown with
            // nothing selected: a selected star already has its own correct way back — "رجوع
            // للمدار" — which restores the saved pre-selection camera *and* deselects; this
            // button must never deselect (2026-12-23 requirement), so it simply isn't offered
            // while a star is focused, rather than doing a partial, confusing reset.
            if isMoved {
                Button {
                    withAnimation(reduceMotion ? nil : .spring(duration: 0.5)) { pan = .zero; zoom = 1 }
                } label: {
                    Image(systemName: "scope")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(AppTheme.accent)
                        .frame(width: 44, height: 44)
                        .background(WahjGlass(shape: Circle()))
                }
                .accessibilityLabel("إعادة توسيط السماء")
                .transition(.opacity)
            }
        }
        .frame(minHeight: 44)
        .padding(.bottom, 10)
    }

    // Same formula as My Sky's own `isMoved` (Lujain/MySkyView.swift:81-83).
    private var isMoved: Bool {
        selectedID == nil && (pan != .zero || abs(zoom - 1) > 0.01 || drag != .zero || pinch.scale != 1)
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            Spacer()
            // Najima, not a generic sparkle glyph — every empty/decorative star moment in
            // Friends Orbit uses her, same as the rest of the app (2026-12-22 direct request).
            AnimatedStar(imageName: "starWink", size: 90)
            Text("ما عندكم رحلات مشتركة بعد")
                .font(.headline)
                .foregroundStyle(AppTheme.text)
            Text("أول رحلة تبدأها مع صديق تطلع لها نجمة هنا في مدار الأصدقاء.")
                .font(.subheadline)
                .foregroundStyle(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 20)
            Spacer()
            Spacer()
        }
    }

    // Brings a star's real scatter position to the center of the screen by focusing the shared
    // camera on it (SkyCamera.focus, the same math and target zoom as My Sky's own
    // `focus(on:skySize:)`) while remembering whatever camera the person had before, so
    // `deselect()` can put it back exactly. My Sky's own spring, used when its focused
    // constellation changes (Lujain/MySkyView.swift:141) — not an approximation of it.
    private func select(_ id: String, scatter: CGPoint, skySize: CGSize) {
        withAnimation(reduceMotion ? nil : .spring(duration: 0.55, bounce: 0.15)) {
            // Remembered only once, at the moment nothing was selected yet — switching straight
            // from one selected star to another keeps the original pre-selection camera, so
            // deselecting always restores what the person actually had before any focusing
            // started, not an intermediate stop along the way.
            if selectedID == nil { cameraBeforeSelection = (zoom, pan) }
            selectedID = id
            // A modest zoom-in, not My Sky's own `zoomRange.upperBound` (1.8x) — unlike My Sky's
            // `focus(on:)`, which brings a tiny, far-away locked constellation closer, Friends
            // Orbit's star already grows to a comfortable size on its own (`drawingSize` below);
            // forcing the full 1.8x on top of that would blow OrbitRings' own fixed-size ellipse
            // (340×130, Lamis/MissedHabitView.swift) well past the screen's width.
            // Brought up to 38% down, not dead center (2026-12-23: "part of the constellation
            // becomes hidden behind the purple fade" — the info panel docks at the bottom; this
            // keeps the whole selected star and its orbit clear of it instead of landing right
            // where the panel's gradient is already mostly opaque).
            let focusPoint = CGPoint(x: skySize.width / 2, y: skySize.height * 0.38)
            SkyCamera.focus(on: scatter, bringingTo: focusPoint, skySize: skySize, maxPan: maxPan,
                            zoomRange: zoomRange, targetZoom: max(zoom, 1.25), zoom: &zoom, pan: &pan)
        }
    }

    private func deselect() {
        withAnimation(reduceMotion ? nil : .spring(duration: 0.55, bounce: 0.15)) {
            selectedID = nil
            if let saved = cameraBeforeSelection { zoom = saved.zoom; pan = saved.pan }
            cameraBeforeSelection = nil
        }
    }

    // MARK: - The sky

    private func sky(in size: CGSize) -> some View {
        let cam = SkyCamera.transform(zoom: zoom, pinchScale: pinch.scale, pan: pan,
                                       pinchAnchor: pinch.anchor, drag: drag, maxPan: maxPan,
                                       zoomRange: zoomRange, size: size)

        // Every star shares this one transform, same as My Sky's own constellation layer
        // (Lujain/MySkyView.swift:240-253: `.scaleEffect(cam.scale, anchor: .center).offset(cam.offset)`)
        // — the whole sky moves and zooms as one space, so stars keep their relative positions
        // and the selected star's orbit ring (nested inside its own star) scales and pans
        // along with it automatically, with no separate position math of its own.
        return ZStack {
            ForEach(Array(journeys.enumerated()), id: \.element.id) { index, state in
                starView(state, scatter: scatterPoint(index, of: journeys.count, in: size), skySize: size)
            }
        }
        .scaleEffect(cam.scale, anchor: .center)
        .offset(cam.offset)
        .frame(width: size.width, height: size.height)
        .contentShape(Rectangle())
        .skyNavigationGesture(size: size, zoom: $zoom, pan: $pan, drag: $drag, pinch: $pinch,
                              maxPan: maxPan, zoomRange: zoomRange, reduceMotion: reduceMotion)
        // My Sky's own precedent, same reason (Lujain/MySkyView.swift:265-266): the sky's own
        // coordinates stay fixed left-to-right regardless of the app's Arabic/RTL layout — this
        // was missing here, and under Arabic it's exactly what made a drag feel reversed (the
        // whole screen, including the sky's own gesture, was inheriting the app's RTL direction;
        // My Sky overrides back to LTR specifically for its sky layer so a drag always moves the
        // sky the same physical way the finger actually moved, in either language).
        .environment(\.layoutDirection, .leftToRight)
    }

    private func starView(_ state: JourneyState, scatter: CGPoint, skySize: CGSize) -> some View {
        let isSelected = state.id == selectedID
        let isOtherSelected = selectedID != nil && !isSelected
        // The star never jumps to a hardcoded "center" point of its own — it stays at its real
        // scatter position in the sky's own coordinate space, same as every background
        // constellation in My Sky always stays at its own fixed slot (Lujain/MySkyView.swift:411
        // `.position(slot.point)`). What visually brings a star to the middle of the screen is
        // the shared camera (SkyCamera.focus, called below) panning/zooming the whole sky, not
        // the star moving on its own — one coordinate system, not two fighting each other.
        let position = scatter
        let drawingSize: CGFloat = isSelected ? 190 : 112
        let progress = Double(state.points) / Double(HabitProgress.pointsPerConstellation)

        return Button {
            guard !isDeleting else { return }
            if isSelected { deselect() } else { select(state.id, scatter: scatter, skySize: skySize) }
        } label: {
            ZStack {
                // The orbit only ever appears around the one selected star — the rotation driver
                // lives here (OrbitRings itself is the same reused component from My Sky); it's
                // placed behind the drawing, well clear of the info panel and its buttons below,
                // and `.allowsHitTesting(false)` so it can never intercept a tap.
                if isSelected {
                    TimelineView(.animation(minimumInterval: 1.0 / 20.0, paused: reduceMotion)) { context in
                        let angle = reduceMotion ? 0 : context.date.timeIntervalSinceReferenceDate
                            .truncatingRemainder(dividingBy: 30) / 30 * 360
                        // The exact same frame ratio My Sky gives this exact component
                        // (Lujain/MySkyView.swift:343: `.frame(width: size.width * 0.95, height: size.width * 0.95)`)
                        // — no extra scaleEffect here. OrbitRings' own Ellipse (340×130) and
                        // orbiting dot (radius 160, Lamis/MissedHabitView.swift) are fixed, literal
                        // sizes that previously looked oversized and clipped against a small,
                        // un-zoomed 190pt star; now that selecting a star also brings the shared
                        // camera to a modest zoom-in (`select(_:scatter:skySize:)` above), the ring
                        // ends up sized the same way it does in My Sky — through the camera, not a
                        // manual shrink — without overflowing the screen the way My Sky's own full
                        // 1.8x zoom would if applied on top of an already full-sized star.
                        // OrbitRings' own stroke opacities (Circle 0.12, Ellipse 0.18, dot 0.35 —
                        // Lamis/MissedHabitView.swift) are faint by design against My Sky's own
                        // calmer backdrop; against Friends Orbit's busier one (glow + DistantStars
                        // + card noise) they read as "too faint to recognize" (2026-12-23). Rather
                        // than editing the shared component (used as-is by My Sky too) or
                        // replacing it with something else, a plain glow behind the exact same,
                        // unmodified rings makes them read clearly without changing a single line,
                        // ring, or rotation of the actual orbit.
                        // The glow intensifies past 50 points, same milestone as My Sky's own
                        // opacity step (`displayedPoints >= 50`), but the rings themselves are
                        // never dimmed below their own natural opacity at any progress.
                        let strong = state.points >= 50
                        OrbitRings(rotation: angle)
                            .frame(width: drawingSize * 0.95, height: drawingSize * 0.95)
                            .shadow(color: AppTheme.onSkyAccent.opacity(strong ? 0.6 : 0.4), radius: 3)
                            .shadow(color: AppTheme.onSkyAccent.opacity(strong ? 0.35 : 0.2), radius: 8)
                    }
                    .allowsHitTesting(false)
                    // Same combined fade+scale My Sky uses for its own constellation transition
                    // (Lujain/MySkyView.swift:250: `.transition(.opacity.combined(with: .scale(scale: 0.92)))`)
                    // so the ring appears coordinated with the star's own move/scale, not a separate
                    // flat fade layered on top of it.
                    .transition(.opacity.combined(with: .scale(scale: 0.92)))
                }

                // Every star gets a soft glow, not only completed ones (2026-12-23 correction:
                // "the sky appears almost empty" — a bare line drawing on a dark background reads
                // as empty; a glow behind each star, scaled a little by its own progress, is what
                // makes it read as a star rather than a thin diagram). Only the selected star pays
                // for a real blur — up to four simultaneous blurred circles (one per journey, all
                // always-on) was a real GPU cost on a real device; the rest use a radial gradient,
                // which reads as a soft glow at a fraction of the cost.
                if isSelected {
                    Circle()
                        .fill(
                            state.isCompleted
                            ? AppTheme.gold.opacity(0.32)
                            : AppTheme.onSkyAccent.opacity(0.18 + 0.12 * progress)
                        )
                        .frame(width: drawingSize * 0.95, height: drawingSize * 0.95)
                        .blur(radius: 14)
                } else {
                    Circle()
                        .fill(RadialGradient(
                            colors: [
                                (state.isCompleted ? AppTheme.gold : AppTheme.onSkyAccent)
                                    .opacity(state.isCompleted ? 0.26 : 0.14 + 0.1 * progress),
                                .clear
                            ],
                            center: .center, startRadius: 0, endRadius: drawingSize * 0.55
                        ))
                        .frame(width: drawingSize * 1.3, height: drawingSize * 1.3)
                }

                ConstellationDrawing(
                    index: min(max(state.journey.constellationIndex, 0), HabitProgress.constellationCount - 1),
                    progress: Double(state.points) / Double(HabitProgress.pointsPerConstellation),
                    locked: false,
                    lightsAlongPath: true,
                    pulse: state.isCompleted,
                    revealsProgressively: true
                )
                .frame(width: drawingSize, height: drawingSize * 0.76)
            }
        }
        .buttonStyle(.plain)
        .opacity(isOtherSelected ? 0 : 1)
        .position(position)
        .accessibilityLabel(
            state.isCompleted
            ? String(localized: "\(state.journey.habitTitle)، رحلة مكتملة")
            : String(localized: "\(state.journey.habitTitle)، \(arabicNumber(state.points)) من ١٠٠")
        )
        .accessibilityHidden(isOtherSelected)
    }

    // MARK: - Selected-star info panel

    private func detailPanel(_ state: JourneyState) -> some View {
        let isOwner = state.members.first { $0.id == service.accountID }?.role == "owner"
        let names = state.members.map(\.displayName).filter { !$0.isEmpty }.joined(separator: appUsesArabic ? "، " : ", ")
        // Identification first — whose journey, what habit — not a points-remaining instruction
        // (2026-12-23): Friends Orbit identifies a shared journey, it doesn't coach completing it.
        let ownerName = state.members.first { $0.id == state.journey.createdBy }?.displayName ?? ""

        return VStack(spacing: 14) {
            Spacer()

            VStack(spacing: 6) {
                Text(ownerName.isEmpty
                     ? state.journey.habitTitle
                     : String(localized: "رحلة \(ownerName)"))
                    .font(.headline)
                    .foregroundStyle(AppTheme.text)
                if !ownerName.isEmpty {
                    Text(state.journey.habitTitle)
                        .font(.title3.bold())
                        .foregroundStyle(AppTheme.text)
                }
                Text(names)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
                // "شغالة" read oddly here (2026-12-23 feedback); the same plain "X / ١٠٠ نقطة"
                // format already used for this exact number on the Friends screen itself
                // (Mays/friend.swift) and in My Sky's own header (Lujain/MySkyView.swift) needs
                // no extra status word — the number alone already reads as "still going."
                Text(state.isCompleted
                     ? String(localized: "الرحلة مكتملة")
                     : String(localized: "\(arabicNumber(state.points)) / ١٠٠ نقطة"))
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(state.isCompleted ? AppTheme.gold : AppTheme.onSkyAccent)
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 16)

            Button {
                onViewJourney(state.id)
            } label: {
                Text("افتح الرحلة")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(AppTheme.background)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(AppTheme.accent, in: Capsule())
            }
            .buttonStyle(.plain)

            if isOwner && state.isCompleted {
                Button(role: .destructive) { isConfirmingDelete = true } label: {
                    Text("حذف الرحلة")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(AppTheme.error)
                }
                .disabled(isDeleting)
            }

            Button {
                deselect()
            } label: {
                Text("رجوع للمدار")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(AppTheme.textSecondary)
            }
            .padding(.bottom, 10)
        }
        .padding(.horizontal, 22)
        .padding(.top, 16)
        .frame(maxWidth: .infinity)
        .background(
            // This background spans the whole screen (the VStack above it holds a leading
            // Spacer, same as My Sky's own panels), so where the gradient actually starts
            // turning opaque matters: it used to ramp up starting right at the top, covering
            // roughly the screen's upper half in a visible tint by the time it reached the
            // star's own position — explicit stops instead of the default even spacing keep the
            // top ~60% fully clear (comfortably past where a focused star now sits, `select`
            // above) and only the bottom ~20% fully opaque, behind the actual panel text/buttons.
            LinearGradient(stops: [
                .init(color: .clear, location: 0),
                .init(color: .clear, location: 0.6),
                .init(color: AppTheme.background.opacity(0.92), location: 0.82),
                .init(color: AppTheme.background, location: 1)
            ], startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
        )
    }

    private func deleteForEveryone(_ journeyId: String) {
        isDeleting = true
        Task {
            defer { isDeleting = false }
            do {
                try await service.deleteJourneyForEveryone(journeyId)
                deselect()
            } catch {
                actionError = friendsErrorMessage(error)
            }
        }
    }
}
