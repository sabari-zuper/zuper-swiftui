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
            dependencies: [.package(product: "Zuper")]
        )
    ]
)
