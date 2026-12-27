/// Well-known folder with a fixed location inside the home folder.
///
/// To support another one, add it to one of the lists below. Use `.review` or `isValuable` unless the data is certain
/// to be recreated, and `manualOnly` when deleting files behind the owning tool's back would break it.
struct KnownLocation {
    /// Relative to the home folder.
    let path: String
    let title: String
    let group: CleanupGroup
    var hint: String?
    var keepsFolder = false
    var manualOnly = false
    var isValuable = false
}

extension KnownLocation {
    static let all = system + developerCaches + developerData + models + userData

    /// Shared by all apps.
    private static let system = [
        KnownLocation(
            path: ".Trash",
            title: String(localized: "Trash"),
            group: .trash,
            keepsFolder: true
        ),
        KnownLocation(
            path: "Library/Logs",
            title: String(localized: "App logs"),
            group: .caches,
            keepsFolder: true
        ),
    ]

    /// Caches that developer tools rebuild on their own.
    private static let developerCaches = [
        KnownLocation(
            path: "Library/Developer/Xcode/DerivedData",
            title: "Xcode DerivedData",
            group: .developer,
            keepsFolder: true
        ),
        KnownLocation(
            path: "Library/Developer/CoreSimulator/Caches",
            title: String(localized: "Simulator cache"),
            group: .developer,
            keepsFolder: true
        ),
        KnownLocation(
            path: ".npm/_cacache",
            title: String(localized: "npm cache"),
            group: .developer
        ),
        KnownLocation(
            path: ".bun/install/cache",
            title: String(localized: "Bun cache"),
            group: .developer
        ),
        KnownLocation(
            path: ".gradle/caches",
            title: String(localized: "Gradle cache"),
            group: .developer
        ),
        KnownLocation(
            path: ".cargo/registry",
            title: String(localized: "Cargo registry"),
            group: .developer
        ),
    ]

    /// Data of developer tools that needs a look before it is deleted.
    private static let developerData = [
        KnownLocation(
            path: "Library/Developer/Xcode/iOS DeviceSupport",
            title: String(localized: "iOS device symbols"),
            group: .developer,
            hint: String(localized: "Xcode will download them again when a device is connected"),
            isValuable: true
        ),
        KnownLocation(
            path: "Library/Developer/Xcode/Archives",
            title: String(localized: "Xcode archives"),
            group: .developer,
            hint: String(localized: "Needed to symbolicate crashes of released versions"),
            isValuable: true
        ),
        KnownLocation(
            path: "Library/Developer/CoreSimulator/Devices",
            title: String(localized: "iOS simulators"),
            group: .developer,
            hint: String(localized: "Better: xcrun simctl delete unavailable"),
            manualOnly: true
        ),
        KnownLocation(
            path: "Library/Android/sdk",
            title: "Android SDK",
            group: .developer,
            hint: String(localized: "Managed by SDK Manager"),
            manualOnly: true
        ),
        KnownLocation(
            path: ".android/avd",
            title: String(localized: "Android emulators"),
            group: .developer,
            hint: String(localized: "Delete them in Device Manager"),
            manualOnly: true
        ),
        KnownLocation(
            path: ".konan",
            title: "Kotlin/Native",
            group: .developer,
            hint: String(localized: "Compilers and dependencies, downloaded again on the next build"),
            isValuable: true
        ),
        KnownLocation(
            path: ".m2/repository",
            title: String(localized: "Maven repository"),
            group: .developer,
            hint: String(localized: "May contain locally installed artifacts"),
            isValuable: true
        ),
        KnownLocation(
            path: "Library/pnpm/store",
            title: String(localized: "pnpm store"),
            group: .developer,
            hint: String(localized: "Better: pnpm store prune"),
            manualOnly: true
        ),
        KnownLocation(
            path: "go/pkg/mod",
            title: String(localized: "Go modules"),
            group: .developer,
            hint: String(localized: "Better: go clean -modcache"),
            manualOnly: true
        ),
        KnownLocation(
            path: "Library/Containers/com.docker.docker",
            title: "Docker",
            group: .developer,
            hint: String(localized: "Images and volumes. Better: docker system prune"),
            manualOnly: true
        ),
    ]

    /// Downloaded AI models.
    private static let models = [
        KnownLocation(
            path: ".cache/huggingface",
            title: String(localized: "Hugging Face models"),
            group: .review,
            hint: String(localized: "Downloaded models")
        ),
        KnownLocation(
            path: ".lmstudio/models",
            title: String(localized: "LM Studio models"),
            group: .review,
            hint: String(localized: "Downloaded models")
        ),
        KnownLocation(
            path: ".ollama/models",
            title: String(localized: "Ollama models"),
            group: .review,
            hint: String(localized: "Better: ollama rm"),
            manualOnly: true
        ),
    ]

    /// The user's own data.
    private static let userData = [
        KnownLocation(
            path: "Library/Application Support/MobileSync/Backup",
            title: String(localized: "iPhone and iPad backups"),
            group: .review,
            hint: String(localized: "Delete them in Finder → Manage Backups"),
            manualOnly: true
        ),
        KnownLocation(
            path: "Downloads",
            title: String(localized: "Downloads"),
            group: .review,
            hint: String(localized: "Sort them out in Finder"),
            manualOnly: true
        ),
    ]
}
