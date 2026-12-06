import ProjectDescription

// Gallery app for Maestro runs of the design system on a real simulator (IOS-4997).
// Generate with `tuist generate --no-open` from this folder; the .xcodeproj is not committed.
let project = Project(
    name: "ZuperGallery",
    packages: [.package(path: "..")],
    targets: [
        .target(
            name: "ZuperGallery",
            destinations: .iOS,
            product: .app,
            bundleId: "com.zuper.designsystem.gallery",
            deploymentTargets: .iOS("17.0"),
            infoPlist: .extendingDefault(with: ["UILaunchScreen": ["UIColorName": ""]]),
            sources: ["Sources/**"],
            // The app's empty-state illustrations, to compare EmptyState with custom images (review 32/33).
            resources: ["Resources/**"],
            dependencies: [.package(product: "Zuper")],
            settings: .settings(base: ["ASSETCATALOG_COMPILER_APPICON_NAME": ""])
        )
    ]
)
