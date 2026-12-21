//
//  View+Router.swift
//  ARCNavigation
//
//  Created by ARC Labs Studio on 2025-11-13.
//

import SwiftUI

// MARK: - View Extension

extension View {
    /// Configures the navigation router for this view hierarchy.
    ///
    /// This modifier wraps the view in a `NavigationStack` and injects the
    /// router into the environment, making it accessible to all child views
    /// via `@Environment(Router<R>.self)`.
    ///
    /// - Parameters:
    ///   - router: The router instance to use for navigation.
    ///   - destination: A closure that returns the destination view for each route.
    ///
    /// - Returns: A view with navigation stack and router configured.
    ///
    /// ## Example
    ///
    /// ```swift
    /// @State private var router = Router<AppRoute>()
    ///
    /// var body: some Scene {
    ///     WindowGroup {
    ///         ContentView()
    ///             .withRouter(router) { route in
    ///                 route.view()
    ///             }
    ///     }
    /// }
    /// ```
    public func withRouter<R: Route>(_ router: Router<R>,
                                     @ViewBuilder destination: @escaping (R) -> some View) -> some View {
        RouterNavigationStack(router: router, content: self, destination: destination)
    }

    /// Hosts a split-style router in a `NavigationSplitView`.
    ///
    /// The view this modifier is applied to becomes the sidebar. The detail
    /// column shows the router's ``Router/selection``, or `placeholder` when
    /// nothing is selected. On narrow widths the split view collapses into one
    /// column and ``Router/navigate(to:)`` brings the detail to the top, like a
    /// push. The router is injected into the environment as with
    /// ``SwiftUI/View/withRouter(_:destination:)``.
    ///
    /// The package sets no column widths. Apply
    /// `.navigationSplitViewColumnWidth(min:ideal:max:)` to the sidebar content.
    ///
    /// - Parameters:
    ///   - router: A router created with ``NavigationStyle/split``.
    ///   - placeholder: The detail shown when nothing is selected.
    ///   - destination: The view for each route, used for the selection and for
    ///     values pushed inside the detail.
    /// - Returns: A view hosted in a navigation split view.
    ///
    /// ## Example
    ///
    /// ```swift
    /// @State private var router = Router<AppRoute>(style: .split)
    ///
    /// LibraryGrid()
    ///     .withSplitRouter(router) {
    ///         ContentUnavailableView("Select an item", systemImage: "square.grid.2x2")
    ///     } destination: { route in
    ///         route.view()
    ///     }
    /// ```
    public func withSplitRouter<R: Route>(_ router: Router<R>,
                                          @ViewBuilder placeholder: @escaping () -> some View,
                                          @ViewBuilder destination: @escaping (R) -> some View) -> some View {
        assert(router.style == .split, "withSplitRouter needs a router created with style: .split")
        return RouterSplitView(router: router, content: self, placeholder: placeholder, destination: destination)
    }
}

// MARK: - Private Navigation Stack Wrapper

/// Internal view that wraps NavigationStack with the correct binding.
private struct RouterNavigationStack<R: Route, Content: View, Destination: View>: View {
    @Bindable var router: Router<R>
    let content: Content
    let destination: (R) -> Destination

    var body: some View {
        NavigationStack(path: $router.path) {
            content
                .navigationDestination(for: R.self, destination: destination)
        }
        .environment(router)
    }
}
