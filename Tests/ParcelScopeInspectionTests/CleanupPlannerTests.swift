import Testing
@testable import ParcelScopeInspection

@Suite struct CleanupPlannerTests {
    @Test func cleanupProtectionUsesCanonicalPath() {
        #expect(CleanupPlanner.isProtected(path: "/usr//bin/tool"))
        #expect(CleanupPlanner.isProtected(path: "/Volumes/Test//usr/bin/tool", volume: "/Volumes/Test"))
        #expect(!CleanupPlanner.isProtected(path: "/Volumes/Test/usr//local/bin/tool", volume: "/Volumes/Test"))
        #expect(CleanupPlanner.isProtected(path: "/Volumes/Test/usr/../tool", volume: "/Volumes/Test"))
        #expect(CleanupPlanner.isProtected(path: "/Volumes/TestBackup/usr/local/tool", volume: "/Volumes/Test"))
    }

    @Test func cleanupPlanClassifiesReceiptAncestorsThroughUnlistedDirectories() throws {
        let files = [
            "Library/Example/config",
            "Library/Example",
            "Library/Example/unlisted/nested/asset",
            "Library/Example/unlisted/nested",
            "Library/Example/unlisted/nested/asset",
            "Library/Example/unlisted/other"
        ].map { ReceiptFile(relativePath: $0) }
        let plan = CleanupPlanner.generatePlan(for: try PackageID("com.example.synthetic"), files: files, volume: "/")

        #expect(plan.actions.map(\.path) == [
            "/Library/Example/config",
            "/Library/Example/unlisted/nested/asset",
            "/Library/Example/unlisted/nested",
            "/Library/Example/unlisted/other",
            "/Library/Example"
        ])
        #expect(plan.actions.map(\.kind) == [
            .deleteFile, .deleteFile, .deleteDirectory, .deleteFile, .deleteDirectory
        ])
    }
}
