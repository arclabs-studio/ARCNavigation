# Changelog

All notable changes to ARCNavigation will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.2.0] - 2026-12-21

### Added

- **Split navigation.** `NavigationStyle` (`.stack`, `.split`) and `Router(loggingEnabled:style:)`.
  A split router keeps the shown route in `selection` and drives a `NavigationSplitView`'s
  `preferredCompactColumn` through `compactColumn`. `navigate(to:)` selects, `pop()` pops the
  detail stack and then clears the selection, `popTo(selection)` clears the detail stack and
  `popToRoot()` clears both. Going back on a collapsed split view keeps the selection.
- `Router.clearSelection(where:)` and `TabRouter.clearSelections(where:)` drop selections whose
  data no longer exists, across every tab and the search router.
- `TabRouter(initialTab:loggingEnabled:splitTabs:searchStyle:)` chooses the style of each tab's
  router and of the search router.
- `View.withSplitRouter(_:placeholder:destination:)` and
  `View.withTabSplitNavigation(_:for:placeholder:destination:)` host a split router in a balanced
  `NavigationSplitView` with a placeholder when nothing is selected
  ([#26](https://github.com/arclabs-studio/ARCNavigation/pull/26)).

### Changed

- `Router.isEmpty` and `Router.count` count the selection, so `TabRouter.isShowingDetail`,
  `hasAnyNavigation` and `depth(for:)` do too. Stack routers never select, so their values are
  unchanged ([#26](https://github.com/arclabs-studio/ARCNavigation/pull/26)).

### Fixed

- `Router` no longer traps when `pop()` or `popTo(_:)` runs after the system shortened `path`
  through the `NavigationStack` binding (back button, edge swipe). `path` now trims the tracked
  routes in `didSet` ([#26](https://github.com/arclabs-studio/ARCNavigation/pull/26)).

### Examples

- The demo app's Explore tab uses split navigation, and the README documents `withSplitRouter` and
  `withTabSplitNavigation` ([#27](https://github.com/arclabs-studio/ARCNavigation/pull/27)).

## [1.1.0] - 2026-11-06

### Added

- **`TabRouter.selectedTab`.** A settable property for the active tab, used as
  `TabView(selection: $tabRouter.selectedTab)` through `@Bindable`. Setting it switches the active
  tab, deactivates the search context and logs the switch when `loggingEnabled` is on, exactly as
  `activeTabBinding` did ([#20](https://github.com/arclabs-studio/ARCNavigation/pull/20)).

### Deprecated

- **`TabRouter.activeTabBinding`** — use `$tabRouter.selectedTab` instead. It still works and now
  returns `Bindable(self).selectedTab`, so behaviour is unchanged. README, DocC and the demo app use
  the new property ([#20](https://github.com/arclabs-studio/ARCNavigation/pull/20)).

### Examples

- The demo app moves from `Example/` to `Examples/ExampleApp/` and binds its `TabView` through
  `selectedTab` ([#19](https://github.com/arclabs-studio/ARCNavigation/pull/19),
  [#20](https://github.com/arclabs-studio/ARCNavigation/pull/20)).

## [1.0.0] - 2026-08-20

First public release of **ARCNavigation**.

ARC Labs Studio re-baselined every package at `1.0.0` for its first product launch. The pre-launch version history (1.0.0 → 1.1.0) never corresponded to a release the studio stood behind; those tags and GitHub Releases have been removed and the notes are preserved below under [Pre-1.0 history](#pre-10-history-untagged).

### Added

- **`INTERNAL-USE.md`** — documents ARC Labs Studio's self-grant for commercial use of its own products under the new licence.

- `NavigationTab` protocol for defining tabs with title, icon, and badge
- `TabRouter` class for managing per-tab navigation stacks with search context
- `Coordinator` protocol for centralized route-to-view mapping
- `TabCoordinator` protocol with default navigation methods via `TabRouter`
- `.withTabNavigation(_:for:destination:)` view extension for tab-based `NavigationStack`
- `Route` default implementation returning `EmptyView` for coordinator-based routes
- `TabRouter.activeTabBinding` for `TabView(selection:)` integration
- `TabRouter.resetAll()` to clear all navigation stacks
- Example app updated with tab-based navigation using `AppTab`, `AppCoordinator`, and `MainTabView`

### Changed

- **License** — relicensed from MIT to [PolyForm Noncommercial 1.0.0](https://polyformproject.org/licenses/noncommercial/1.0.0). Source-available and free for non-commercial use; commercial use requires a separate licence from ARC Labs Studio. ARC Labs Studio's own products are covered by an internal grant — see `INTERNAL-USE.md`.

---

## Pre-1.0 history (untagged)

Everything below predates the 1.0.0 baseline. The version numbers are retained for traceability only — no tag or release exists for any of them.

### [1.1.0] - 2026-01-13

#### Added
- ARCDevTools integration with SwiftLint and SwiftFormat configurations
- Documentation.docc catalog for API documentation
- GitHub Actions CI/CD workflow
- ARCLogger integration for optional navigation logging
- `loggingEnabled` property in `Router` to enable/disable logging
- Structured logging with metadata for navigation events

#### Changed
- Refactored `withRouter` to use `@Bindable` wrapper for Swift 6 strict concurrency compliance
- Updated ARCDevTools submodule to v1.6.0

---

### [1.0.0] - 2025-01-01

#### Added
- Initial release of ARCNavigation
- `Route` protocol for type-safe route definitions
- `Router<R>` class with `@Observable` for navigation state management
- Core navigation methods: `navigate(to:)`, `pop()`, `popToRoot()`, `popTo(_:)`
- `withRouter(_:destination:)` View extension for NavigationStack integration
- Testing helpers: `currentRoutes`, `isEmpty`, `count` properties
- Comprehensive test suite with Swift Testing framework
- Support for routes with associated values
- Zero external dependencies
- Swift 6 ready with strict concurrency

#### Platforms
- iOS 17.0+
- macOS 14.0+
- tvOS 17.0+
- watchOS 10.0+

---

[1.0.0]: https://github.com/arclabs-studio/ARCNavigation/releases/tag/v1.0.0
