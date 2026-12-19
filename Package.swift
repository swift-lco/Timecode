// swift-tools-version: 6.3

import PackageDescription

let package = Package(
    name: "Timecode",
    platforms: [
        .macOS(.v26), // current Homebrew libltc bottle
    ],
    products: [
        .library(
            name: "Timecode",
            targets: [
                "Timecode",
            ]
        ),
        .executable(
            name: "timecode",
            targets: [
                "TimecodeCLI",
            ]
        ),
        .library(name: "TimecodeLTCBridge", targets: ["TimecodeLTCBridge"]),
    ],
    dependencies: [
        .package(
            url: "https://github.com/swift-lco/Media.git",
            branch: "master"
        ),
        .package(
            url: "https://github.com/swift-lco/Arguments.git",
            branch: "master"
        ),
        .package(
            url: "https://github.com/swift-lco/Terminal.git",
            branch: "master"
        ),
    ],
    targets: [
        .systemLibrary(
            name: "TimecodeCLibLTC",
            pkgConfig: "ltc",
            providers: [
                .brew(
                    [
                        "libltc",
                    ]
                ),
            ]
        ),
        .target(
            name: "TimecodeLTCBridge",
            dependencies: [
                "TimecodeCLibLTC",
            ],
            publicHeadersPath: "include"
        ),
        .target(
            name: "Timecode",
            dependencies: [
                "TimecodeLTCBridge",
                .product(
                    name: "MediaCore",
                    package: "Media"
                ),
                .product(
                    name: "MediaAV",
                    package: "Media"
                ),
            ]
        ),
        .executableTarget(
            name: "TimecodeCLI",
            dependencies: [
                "Timecode",
                .product(
                    name: "MediaCore",
                    package: "Media"
                ),
                .product(
                    name: "MediaAV",
                    package: "Media"
                ),
                .product(
                    name: "MediaPath",
                    package: "Media"
                ),
                .product(
                    name: "Arguments",
                    package: "Arguments"
                ),
                .product(
                    name: "Terminal",
                    package: "Terminal"
                ),
            ],
            // The distributed binary carries libltc: Homebrew's static archive, and the
            // now-unused libltc.dylib dropped from the load commands, so a Mac without
            // Homebrew's libltc runs it (sbm publish refuses non-system libraries). Only the
            // executable target: libraries keep the system-library link for their consumers.
            linkerSettings: [
                .unsafeFlags([
                    "/opt/homebrew/opt/libltc/lib/libltc.a",
                    "-Xlinker", "-dead_strip_dylibs",
                ]),
            ]
        ),
    ],
    swiftLanguageModes: [
        .v6,
    ]
)
