//
//  View+TabRouter.swift
//  ARCNavigation
//
//  Created by ARC Labs Studio on 2026-02-06.
//

import SwiftUI

// MARK: - View Extension

extension View {
    /// Configures tab-based navigation for a specific tab.
    ///
    /// This modifier wraps the view in a `NavigationStack` bound to the
    /// tab's router and injects both the per-tab `Router` and the
    /// `TabRouter` into the environment.
    ///
    /// - Parameters:
    ///   - tabRouter: The tab router managing all tabs.
    ///   - tab: The tab this view belongs to.
    ///   - destination: A closure that returns the destination view for each route.
    ///
    /// - Returns: A view with tab navigation configured.
    ///
    /// ## Example
    ///
    /// ```swift
    /// TabView(selection: $tabRouter.selectedTab) {
    ///     ForEach(AppTab.allCases) { tab in
    ///         ContentView()
    ///             .withTabNavigation(tabRouter, for: tab) { route in
    ///                 route.view()
    ///             }
    ///             .tabItem {
    ///                 Label(tab.title, systemImage: tab.icon)
    ///             }
    ///             .tag(tab)
    ///     }
    /// }
    /// ```
    public func withTabNavigation<Tab: NavigationTab, R: Route>(_ tabRouter: TabRouter<Tab, R>,
                                                                for tab: Tab,
                                                                @ViewBuilder destination: @escaping (R) -> some View)
    -> some View {
        TabNavigationStack(tabRouter: tabRouter,
                           tab: tab,
                           content: self,
                           destination: destination)
    }

    /// Hosts one tab's split-style router in a `NavigationSplitView`.
    ///
    /// The tab must be listed in the `splitTabs` the ``TabRouter`` was created
    /// with. The view this modifier is applied to becomes the sidebar; the
    /// detail column shows the tab router's ``Router/selection``, or
    /// `placeholder` when nothing is selected. Both the tab's ``Router`` and
    /// the ``TabRouter`` are injected into the environment.
    ///
    /// The package sets no column widths. Apply
    /// `.navigationSplitViewColumnWidth(min:ideal:max:)` to the sidebar content.
    ///
    /// - Parameters:
    ///   - tabRouter: The tab router managing navigation.
    ///   - tab: A tab listed in the tab router's `splitTabs`.
    ///   - placeholder: The detail shown when nothing is selected.
    ///   - destination: The view for each route.
    /// - Returns: A view hosted in a navigation split view.
    public func withTabSplitNavigation<Tab: NavigationTab, R: Route>(_ tabRouter: TabRouter<Tab, R>,
                                                                     for tab: Tab,
                                                                     @ViewBuilder placeholder: @escaping ()
                                                                         -> some View,
                                                                     @ViewBuilder destination: @escaping (R)
                                                                         -> some View)
    -> some View {
        let router = tabRouter.router(for: tab)
        assert(router.style == .split, "withTabSplitNavigation needs the tab listed in TabRouter's splitTabs")
        return RouterSplitView(router: router, content: self, placeholder: placeholder, destination: destination)
            .environment(tabRouter)
    }
}

// MARK: - Private Navigation Stack Wrapper

/// Internal view that wraps NavigationStack with the correct per-tab binding.
private struct TabNavigationStack<Tab: NavigationTab,
    R: Route,
    Content: View,
    Destination: View>: View {
    @Bindable var tabRouter: TabRouter<Tab, R>
    let tab: Tab
    let content: Content
    let destination: (R) -> Destination

    var body: some View {
        @Bindable var router = tabRouter.router(for: tab)

        NavigationStack(path: $router.path) {
            content
                .navigationDestination(for: R.self, destination: destination)
        }
        .environment(router)
        .environment(tabRouter)
    }
}
