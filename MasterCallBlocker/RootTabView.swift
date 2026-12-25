import SwiftUI

struct RootTabView: View {
    @EnvironmentObject private var vm: AppViewModel
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        TabView(selection: $vm.selectedTab) {
            PatternsTabView()
                .tabItem {
                    Label("Mẫu chặn", systemImage: "phone.down.fill")
                }
                .tag(0)

            PresetsTabView()
                .tabItem {
                    Label("Mẫu có sẵn", systemImage: "list.bullet.rectangle")
                }
                .tag(1)

            SettingsTabView()
                .tabItem {
                    Label("Cài đặt", systemImage: "gearshape.fill")
                }
                .tag(2)
        }
        .tint(MCBTheme.blue)
        .sheet(isPresented: $vm.showPaywall) {
            PremiumPaywallView()
                .environmentObject(vm)
        }
        .sheet(isPresented: $vm.showRedeemSheet) {
            RedeemCodeView()
                .environmentObject(vm)
        }
        .onChange(of: scenePhase) { phase in
            if phase == .active {
                vm.refreshExtensionStatuses()
            }
        }
    }
}
