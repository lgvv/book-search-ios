import SwiftUI

import FavoriteCore
import NetworksInterface

struct AssistiveAccessRootView: View {
    let model: AppModel
    let roots: TabRootScenes
    let scenes: SceneFactory
    let favoriteClient: FavoriteClient
    let connectivity: ConnectivityClient

    var body: some View {
        TabSplitView(
            tab: .search,
            root: AnyView(self.roots.search.assistiveAccessNavigationIcon(systemImage: AppTab.search.systemImage)),
            model: self.model,
            scenes: self.scenes
        )
        .favoriteFailureToasts(self.favoriteClient, model: self.model)
        .connectivityUpdates(self.connectivity, model: self.model)
    }
}
