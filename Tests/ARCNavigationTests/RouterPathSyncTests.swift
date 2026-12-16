//
//  RouterPathSyncTests.swift
//  ARCNavigationTests
//
//  Created by ARC Labs Studio on 2026-12-11.
//

import SwiftUI
import Testing
@testable import ARCNavigation

/// Covers a system pop that shortens `path` through the `NavigationStack`
/// binding without going through the router's own methods.
@Suite("Router path sync", .tags(.unit, .critical)) struct RouterPathSyncTests {
    // MARK: - Helpers

    private func makeSUT(pushing routes: [MockRoute]) -> Router<MockRoute> {
        let router = Router<MockRoute>()
        for route in routes {
            router.navigate(to: route)
        }
        return router
    }

    /// Mimics the back button: SwiftUI writes a shorter path to the binding.
    private func systemPop(_ router: Router<MockRoute>, count: Int = 1) {
        var shorter = router.path
        shorter.removeLast(count)
        router.path = shorter
    }

    // MARK: - Tests

    @Test("System pop trims the tracked routes to the remaining path") func systemPopTrimsRoutes() {
        // Given
        let router = makeSUT(pushing: [.screen1, .screen2, .screen3])

        // When
        systemPop(router, count: 2)

        // Then
        #expect(router.currentRoutes == [.screen1])
        #expect(router.count == 1)
    }

    @Test("pop after a system pop to root does not trap and leaves the stack empty") func popAfterSystemPopToRoot() {
        // Given
        let router = makeSUT(pushing: [.screen1])
        systemPop(router)

        // When
        router.pop()

        // Then
        #expect(router.isEmpty)
        #expect(router.path.isEmpty)
    }

    @Test("pop after a partial system pop removes exactly one more screen") func popAfterPartialSystemPop() {
        // Given
        let router = makeSUT(pushing: [.screen1, .screen2, .screen3])
        systemPop(router)

        // When
        router.pop()

        // Then
        #expect(router.currentRoutes == [.screen1])
        #expect(router.path.count == 1)
    }

    @Test("popTo a route the system already popped does nothing") func popToRouteRemovedBySystem() {
        // Given
        let router = makeSUT(pushing: [.screen1, .screen2])
        systemPop(router)

        // When
        router.popTo(.screen2)

        // Then
        #expect(router.currentRoutes == [.screen1])
        #expect(router.path.count == 1)
    }

    @Test("popTo after a partial system pop keeps routes and path aligned") func popToAfterPartialSystemPop() {
        // Given
        let router = makeSUT(pushing: [.screen1, .screen2, .screen3, .detail(id: 1)])
        systemPop(router)

        // When
        router.popTo(.screen1)

        // Then
        #expect(router.currentRoutes == [.screen1])
        #expect(router.path.count == 1)
    }

    @Test("navigate, system pop, navigate leaves exactly one route") func navigateAfterSystemPop() {
        // Given
        let router = makeSUT(pushing: [.screen1])
        systemPop(router)

        // When
        router.navigate(to: .screen2)

        // Then
        #expect(router.currentRoutes == [.screen2])
        #expect(router.path.count == 1)
    }
}
