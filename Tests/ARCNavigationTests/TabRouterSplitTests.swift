//
//  TabRouterSplitTests.swift
//  ARCNavigationTests
//
//  Created by ARC Labs Studio on 2026-12-11.
//

import Testing
@testable import ARCNavigation

@MainActor
@Suite("TabRouter split tabs", .tags(.unit)) struct TabRouterSplitTests {
    // MARK: - Helpers

    private func makeSUT(splitTabs: Set<TestTab> = [.home],
                         searchStyle: NavigationStyle = .split) -> TabRouter<TestTab, TestRoute> {
        TabRouter<TestTab, TestRoute>(splitTabs: splitTabs, searchStyle: searchStyle)
    }

    // MARK: - Configuration

    @Test("Lazily created routers take the style their tab was configured with") func lazyRoutersUseConfiguredStyle() {
        // Given
        let tabRouter = makeSUT()

        // When
        let home = tabRouter.router(for: .home)
        let explore = tabRouter.router(for: .explore)

        // Then
        #expect(home.style == .split)
        #expect(explore.style == .stack)
        #expect(tabRouter.search.style == .split)
    }

    // MARK: - Navigation

    @Test("navigate(to:in:) selects in a split tab") func navigateInSplitTabSelects() {
        // Given
        let tabRouter = makeSUT()

        // When
        tabRouter.navigate(to: .page1, in: .home)

        // Then
        #expect(tabRouter.router(for: .home).selection == .page1)
        #expect(tabRouter.router(for: .home).path.isEmpty)
        #expect(tabRouter.isShowingDetail)
        #expect(tabRouter.depth(for: .home) == 1)
    }

    @Test("navigate pushes in a stack tab") func navigateInStackTabPushes() {
        // Given
        let tabRouter = makeSUT()
        tabRouter.selectedTab = .explore

        // When
        tabRouter.navigate(to: .page1)

        // Then
        #expect(tabRouter.router(for: .explore).selection == nil)
        #expect(tabRouter.router(for: .explore).currentRoutes == [.page1])
    }

    @Test("navigate with search active selects on the search router") func searchNavigateSelects() {
        // Given
        let tabRouter = makeSUT()
        tabRouter.isSearchActive = true

        // When
        tabRouter.navigate(to: .detail(id: 3))

        // Then
        #expect(tabRouter.search.selection == .detail(id: 3))
        #expect(tabRouter.router(for: .home).selection == nil)
    }

    // MARK: - Clearing

    @Test("resetAll clears every selection") func resetAllClearsSelections() {
        // Given
        let tabRouter = makeSUT()
        tabRouter.navigate(to: .page1, in: .home)
        tabRouter.isSearchActive = true
        tabRouter.navigate(to: .page2)

        // When
        tabRouter.resetAll()

        // Then
        #expect(tabRouter.router(for: .home).selection == nil)
        #expect(tabRouter.search.selection == nil)
        #expect(!tabRouter.hasAnyNavigation)
    }

    @Test("clearSelections clears matching selections in every tab and search") func clearSelectionsAcrossRouters() {
        // Given
        let tabRouter = makeSUT(splitTabs: [.home, .settings])
        tabRouter.navigate(to: .detail(id: 1), in: .home)
        tabRouter.navigate(to: .detail(id: 2), in: .settings)
        tabRouter.isSearchActive = true
        tabRouter.navigate(to: .detail(id: 1))

        // When
        tabRouter.clearSelections { $0 == .detail(id: 1) }

        // Then
        #expect(tabRouter.router(for: .home).selection == nil)
        #expect(tabRouter.search.selection == nil)
        #expect(tabRouter.router(for: .settings).selection == .detail(id: 2))
    }
}
