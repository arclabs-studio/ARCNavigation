//
//  Router.swift
//  ARCNavigation
//
//  Created by ARC Labs Studio on 2025-11-13.
//

import ARCLogger
import SwiftUI

/// A centralized router for managing type-safe navigation in SwiftUI.
///
/// `Router` provides a clean API for programmatic navigation in SwiftUI apps.
/// It manages a `NavigationPath` and tracks routes internally for testing
/// and debugging purposes.
///
/// ## Overview
///
/// Create a `Router` instance at your app's root level and inject it into
/// your view hierarchy using the `.withRouter(_:destination:)` modifier.
/// Child views can then access the router via `@Environment` to perform
/// navigation.
///
/// ## Example
///
/// ```swift
/// // Create router in App
/// @State private var router = Router<AppRoute>()
///
/// // Use router in views
/// @Environment(Router<AppRoute>.self) private var router
///
/// // Navigate
/// router.navigate(to: .profile(userID: "123"))
/// router.pop()
/// router.popToRoot()
/// ```
///
/// ## Logging
///
/// The router includes optional logging via ARCLogger. Enable logging
/// by setting `loggingEnabled` to `true`:
///
/// ```swift
/// let router = Router<AppRoute>(loggingEnabled: true)
/// ```
///
/// ## Topics
///
/// ### Navigation
/// - ``navigate(to:)``
/// - ``pop()``
/// - ``popToRoot()``
/// - ``popTo(_:)``
///
/// ### Split Navigation
/// - ``style``
/// - ``selection``
/// - ``compactColumn``
/// - ``clearSelection(where:)``
///
/// ### State Inspection
/// - ``currentRoutes``
/// - ``isEmpty``
/// - ``count``
/// - ``path``
///
/// ### Configuration
/// - ``loggingEnabled``
@Observable
public final class Router<R: Route> {
    // MARK: Private Properties

    /// Internal array for route tracking (useful for debugging and testing).
    private var routes: [R] = []

    /// Logger instance for navigation operations.
    private let logger = ARCLogger(subsystem: "studio.arclabs.ARCNavigation",
                                   category: "Router")

    // MARK: Public Properties

    /// The navigation path that manages the navigation stack.
    ///
    /// This property is bindable and used by `NavigationStack` to control
    /// the current navigation state.
    ///
    /// When the system shortens the path through its binding (the back
    /// button, an edge swipe), the router trims its tracked routes to match.
    /// Only pushes made through the router are mirrored in ``currentRoutes``;
    /// values appended by `NavigationLink(value:)` live in the path alone.
    /// Tracked routes mirror the front of the path, so ``popTo(_:)`` assumes
    /// router pushes come before any `NavigationLink(value:)` pushes.
    public var path = NavigationPath() {
        didSet { trimRoutesToPath() }
    }

    /// How this router presents routes. Fixed at initialization.
    public let style: NavigationStyle

    /// The route shown in the detail column of a split view.
    ///
    /// Always `nil` for a ``NavigationStyle/stack`` router. For a
    /// ``NavigationStyle/split`` router, ``navigate(to:)`` sets it and
    /// ``pop()`` or ``popToRoot()`` clear it. Going back on a collapsed split
    /// view (the system back button) keeps it, so the same item is still
    /// selected when the view expands again.
    public private(set) var selection: R?

    /// The column a collapsed split view shows on top.
    ///
    /// Bound to `NavigationSplitView(preferredCompactColumn:)`. The system
    /// writes ``NavigationSplitViewColumn/sidebar`` here when the user goes
    /// back on a narrow width; that write never clears ``selection``.
    public internal(set) var compactColumn: NavigationSplitViewColumn = .sidebar

    /// Enables or disables logging for navigation operations.
    ///
    /// When enabled, the router logs navigation events using ARCLogger.
    /// Defaults to `false` to minimize console output.
    public var loggingEnabled: Bool

    // MARK: Initialization

    /// Creates a new router instance.
    ///
    /// The router starts with an empty navigation stack and no selection.
    ///
    /// - Parameters:
    ///   - loggingEnabled: Whether to log navigation operations. Defaults to `false`.
    ///   - style: How the router presents routes. Defaults to ``NavigationStyle/stack``.
    public init(loggingEnabled: Bool = false, style: NavigationStyle = .stack) {
        self.loggingEnabled = loggingEnabled
        self.style = style
    }

    // MARK: Core Navigation

    /// Navigates to a new route.
    ///
    /// A ``NavigationStyle/stack`` router pushes the route onto the
    /// navigation stack. A ``NavigationStyle/split`` router makes it the
    /// ``selection``, clears anything pushed on top of the previous one, and
    /// brings the detail column to the top on narrow widths.
    ///
    /// - Parameter route: The destination route to navigate to.
    ///
    /// ## Example
    ///
    /// ```swift
    /// router.navigate(to: .profile(userID: "123"))
    /// ```
    public func navigate(to route: R) {
        if style == .split {
            select(route)
            return
        }

        routes.append(route)
        path.append(route)

        if loggingEnabled {
            logger.debug("Navigated to route", metadata: ["route": .public(String(describing: route)),
                                                          "stackSize": .public(String(routes.count))])
        }
    }

    /// Pops the current screen from the navigation stack.
    ///
    /// Removes the topmost route from the stack, navigating back to the
    /// previous screen. If the stack is empty, this method does nothing.
    ///
    /// A ``NavigationStyle/split`` router pops the detail column's stack
    /// while it holds anything. Once it is empty, `pop()` clears the
    /// ``selection`` and shows the sidebar on narrow widths.
    ///
    /// ## Example
    ///
    /// ```swift
    /// router.pop()
    /// ```
    public func pop() {
        if style == .split {
            popSplit()
            return
        }

        guard let poppedRoute = routes.last, !path.isEmpty else {
            if loggingEnabled {
                logger.warning("Pop called on empty stack")
            }
            return
        }

        path.removeLast()

        if loggingEnabled {
            logger.debug("Popped route", metadata: ["route": .public(String(describing: poppedRoute)),
                                                    "stackSize": .public(String(routes.count))])
        }
    }

    /// Pops all screens and returns to the root view.
    ///
    /// Removes all routes from the navigation stack, returning to the
    /// initial root view of the navigation hierarchy. A
    /// ``NavigationStyle/split`` router also clears its ``selection``.
    ///
    /// ## Example
    ///
    /// ```swift
    /// router.popToRoot()
    /// ```
    public func popToRoot() {
        let previousCount = routes.count
        path.removeLast(path.count)
        if selection != nil {
            selection = nil
            compactColumn = .sidebar
        }

        if loggingEnabled {
            logger.debug("Popped to root", metadata: ["routesRemoved": .public(String(previousCount))])
        }
    }

    /// Pops screens until reaching a specific route.
    ///
    /// Navigates back through the stack until the specified route is at
    /// the top. If the route doesn't exist in the stack, this method
    /// does nothing.
    ///
    /// Passing the current ``selection`` of a ``NavigationStyle/split``
    /// router clears the detail column's stack and keeps the selection.
    ///
    /// - Parameter route: The target route to navigate back to.
    ///
    /// ## Example
    ///
    /// ```swift
    /// router.navigate(to: .home)
    /// router.navigate(to: .profile(userID: "123"))
    /// router.navigate(to: .settings)
    /// router.popTo(.home)  // Pops settings and profile
    /// ```
    public func popTo(_ route: R) {
        if style == .split, route == selection {
            path.removeLast(path.count)
            if loggingEnabled {
                logger.debug("Popped to selection", metadata: ["targetRoute": .public(String(describing: route))])
            }
            return
        }

        guard let index = routes.firstIndex(of: route) else {
            if loggingEnabled {
                logger.warning("PopTo failed: route not in stack",
                               metadata: ["targetRoute": .public(String(describing: route))])
            }
            return
        }

        // Routes mirror the front of the path, so the target sits at the same
        // index in both. Removing from the path lets didSet trim the routes.
        let countToRemove = path.count - (index + 1)
        path.removeLast(countToRemove)

        if loggingEnabled {
            logger.debug("Popped to route", metadata: ["targetRoute": .public(String(describing: route)),
                                                       "routesRemoved": .public(String(countToRemove)),
                                                       "stackSize": .public(String(routes.count))])
        }
    }

    // MARK: Split Navigation

    /// Clears the ``selection`` when it matches a predicate.
    ///
    /// Use it to drop a selection whose underlying data no longer exists,
    /// for example after the item was deleted elsewhere. The detail column's
    /// stack is cleared too, and narrow widths go back to the sidebar.
    ///
    /// - Parameter shouldClear: Returns `true` for a selection to clear.
    public func clearSelection(where shouldClear: (R) -> Bool) {
        guard let current = selection, shouldClear(current) else { return }

        path.removeLast(path.count)
        selection = nil
        compactColumn = .sidebar

        if loggingEnabled {
            logger.debug("Cleared selection", metadata: ["route": .public(String(describing: current))])
        }
    }

    // MARK: Private Helpers

    private func select(_ route: R) {
        path.removeLast(path.count)
        selection = route
        compactColumn = .detail

        if loggingEnabled {
            logger.debug("Selected route", metadata: ["route": .public(String(describing: route))])
        }
    }

    private func popSplit() {
        if !path.isEmpty {
            path.removeLast()
            if loggingEnabled {
                logger.debug("Popped detail stack", metadata: ["stackSize": .public(String(path.count))])
            }
            return
        }

        guard let previous = selection else {
            if loggingEnabled {
                logger.warning("Pop called with no selection")
            }
            return
        }

        selection = nil
        compactColumn = .sidebar

        if loggingEnabled {
            logger.debug("Cleared selection", metadata: ["route": .public(String(describing: previous))])
        }
    }

    /// Drops tracked routes the path no longer holds.
    ///
    /// Runs after every change to ``path``, including the ones SwiftUI makes
    /// through the binding, so ``pop()`` and ``popTo(_:)`` never remove more
    /// elements from the path than it contains.
    private func trimRoutesToPath() {
        guard routes.count > path.count else { return }
        routes.removeLast(routes.count - path.count)
    }

    // MARK: Testing & Debugging Helpers

    /// Read-only access to the current routes array.
    ///
    /// Use this property for testing navigation flows or debugging
    /// the current navigation state.
    ///
    /// ## Example
    ///
    /// ```swift
    /// #expect(router.currentRoutes == [.home, .profile(userID: "123")])
    /// ```
    public var currentRoutes: [R] {
        routes
    }

    /// Indicates whether the navigation stack is empty.
    ///
    /// Returns `true` when no routes have been pushed onto the stack and
    /// nothing is selected, meaning the user is at the root view.
    public var isEmpty: Bool {
        routes.isEmpty && selection == nil
    }

    /// The number of screens in the navigation stack.
    ///
    /// Returns `0` when at the root view. A ``selection`` counts as one
    /// screen.
    public var count: Int {
        routes.count + (selection == nil ? 0 : 1)
    }
}
