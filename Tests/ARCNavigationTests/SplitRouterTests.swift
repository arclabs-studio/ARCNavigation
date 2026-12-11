//
//  SplitRouterTests.swift
//  ARCNavigationTests
//
//  Created by ARC Labs Studio on 2026-12-11.
//

import SwiftUI
import Testing
@testable import ARCNavigation

@Suite("Router split style", .tags(.unit)) struct SplitRouterTests {
    // MARK: - Helpers

    private func makeSUT(style: NavigationStyle = .split) -> Router<MockRoute> {
        Router<MockRoute>(style: style)
    }

    /// Mimics a `NavigationLink(value:)` push inside the detail column.
    private func pushInDetail(_ router: Router<MockRoute>, _ route: MockRoute) {
        var longer = router.path
        longer.append(route)
        router.path = longer
    }

    // MARK: - navigate

    @Test("navigate selects the route, shows the detail and leaves the path empty") func navigateSelects() {
        // Given
        let router = makeSUT()

        // When
        router.navigate(to: .screen1)

        // Then
        #expect(router.selection == .screen1)
        #expect(router.compactColumn == .detail)
        #expect(router.path.isEmpty)
        #expect(router.currentRoutes.isEmpty)
    }

    @Test("A second navigate replaces the selection and clears the detail stack")
    func secondNavigateReplacesSelection() {
        // Given
        let router = makeSUT()
        router.navigate(to: .screen1)
        pushInDetail(router, .detail(id: 1))

        // When
        router.navigate(to: .screen2)

        // Then
        #expect(router.selection == .screen2)
        #expect(router.path.isEmpty)
    }

    @Test("Stack style navigate never sets the selection") func stackNavigateDoesNotSelect() {
        // Given
        let router = makeSUT(style: .stack)

        // When
        router.navigate(to: .screen1)

        // Then
        #expect(router.selection == nil)
        #expect(router.compactColumn == .sidebar)
        #expect(router.currentRoutes == [.screen1])
    }

    // MARK: - pop

    @Test("pop with a detail stack pops the stack and keeps the selection") func popWithDetailStack() {
        // Given
        let router = makeSUT()
        router.navigate(to: .screen1)
        pushInDetail(router, .detail(id: 1))

        // When
        router.pop()

        // Then
        #expect(router.path.isEmpty)
        #expect(router.selection == .screen1)
        #expect(router.compactColumn == .detail)
    }

    @Test("pop with an empty detail stack clears the selection and shows the sidebar") func popClearsSelection() {
        // Given
        let router = makeSUT()
        router.navigate(to: .screen1)

        // When
        router.pop()

        // Then
        #expect(router.selection == nil)
        #expect(router.compactColumn == .sidebar)
        #expect(router.isEmpty)
    }

    @Test("pop with nothing selected does nothing") func popWithNothingSelected() {
        // Given
        let router = makeSUT()

        // When
        router.pop()

        // Then
        #expect(router.isEmpty)
        #expect(router.compactColumn == .sidebar)
    }

    // MARK: - popToRoot / popTo

    @Test("popToRoot clears the detail stack and the selection") func popToRootClearsBoth() {
        // Given
        let router = makeSUT()
        router.navigate(to: .screen1)
        pushInDetail(router, .detail(id: 1))

        // When
        router.popToRoot()

        // Then
        #expect(router.path.isEmpty)
        #expect(router.selection == nil)
        #expect(router.compactColumn == .sidebar)
    }

    @Test("popTo the selection clears the detail stack and keeps the selection") func popToSelectionKeepsIt() {
        // Given
        let router = makeSUT()
        router.navigate(to: .screen1)
        pushInDetail(router, .detail(id: 1))
        pushInDetail(router, .detail(id: 2))

        // When
        router.popTo(.screen1)

        // Then
        #expect(router.path.isEmpty)
        #expect(router.selection == .screen1)
    }

    // MARK: - Compact back

    @Test("The system writing the sidebar column keeps the selection") func compactBackKeepsSelection() {
        // Given
        let router = makeSUT()
        router.navigate(to: .screen1)

        // When
        router.compactColumn = .sidebar

        // Then
        #expect(router.selection == .screen1)
    }

    // MARK: - State inspection

    @Test("A selection alone makes the router non-empty with a count of one") func selectionCountsAsScreen() {
        // Given
        let router = makeSUT()

        // When
        router.navigate(to: .screen1)

        // Then
        #expect(!router.isEmpty)
        #expect(router.count == 1)
    }

    // MARK: - clearSelection

    @Test("clearSelection clears a matching selection and its detail stack") func clearSelectionMatching() {
        // Given
        let router = makeSUT()
        router.navigate(to: .detail(id: 7))
        pushInDetail(router, .screen3)

        // When
        router.clearSelection { $0 == .detail(id: 7) }

        // Then
        #expect(router.selection == nil)
        #expect(router.path.isEmpty)
        #expect(router.compactColumn == .sidebar)
    }

    @Test("clearSelection leaves a selection the predicate rejects") func clearSelectionNotMatching() {
        // Given
        let router = makeSUT()
        router.navigate(to: .detail(id: 7))

        // When
        router.clearSelection { $0 == .detail(id: 8) }

        // Then
        #expect(router.selection == .detail(id: 7))
        #expect(router.compactColumn == .detail)
    }
}
