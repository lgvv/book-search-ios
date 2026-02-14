import SwiftUI

import Diagnostics
import DiagnosticsInterface
import DesignSystem

@main
struct BookSearchApp: App {
    private let container: ApplicationContainer
    private let model: AppModel
    private let scenes: SceneFactory
    private let roots: TabRootScenes

    init() {
        Log.bootstrap(sinks: [OSLogSink(subsystem: AppEnvironment.logSubsystem)])

        let container = ApplicationContainer()
        container.start()

        let model = AppModel(universalLinkHosts: AppEnvironment.universalLinkHosts)
        let scenes = SceneFactory.live(container: container)

        self.container = container
        self.model = model
        self.scenes = scenes
        self.roots = TabRootScenes.make(scenes: scenes, model: model)
    }

    var body: some Scene {
        WindowGroup {
            RootView(
                model: self.model,
                roots: self.roots,
                scenes: self.scenes,
                favoriteClient: self.container.favoriteClient,
                connectivity: self.container.connectivity
            )
            .tint(DSColor.brand)
            .frame(minWidth: 320)
        }
        .windowResizability(.contentMinSize)

        AssistiveAccess {
            AssistiveAccessRootView(
                model: self.model,
                roots: self.roots,
                scenes: self.scenes,
                favoriteClient: self.container.favoriteClient,
                connectivity: self.container.connectivity
            )
            .tint(DSColor.brand)
        }
    }
}
