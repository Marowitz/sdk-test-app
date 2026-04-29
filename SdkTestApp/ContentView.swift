import SwiftUI
import OneSignalFramework

struct ContentView: View {
    @State private var showWelcomeAlert = false
    @State private var subscriptionObserver: PushSubscriptionObserver?

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "bell.fill")
                .font(.system(size: 48))
            Text("OneSignal SDK Test App")
                .font(.title2)
        }
        .padding()
        .onAppear {
            let observer = PushSubscriptionObserver {
                showWelcomeAlert = true
            }
            subscriptionObserver = observer
            OneSignal.User.pushSubscription.addObserver(observer)
        }
        .alert("Your OneSignal integration is complete!", isPresented: $showWelcomeAlert) {
            Button("Trigger your first journey") {
                OneSignal.InAppMessages.addTrigger(
                    "ai_implementation_campaign_email_journey",
                    withValue: "true"
                )
            }
        } message: {
            Text("Click the button below to trigger your first journey via an in-app message.")
        }
    }
}

final class PushSubscriptionObserver: NSObject, OSPushSubscriptionObserver {
    private let onSubscribed: () -> Void

    init(onSubscribed: @escaping () -> Void) {
        self.onSubscribed = onSubscribed
    }

    func onPushSubscriptionDidChange(state: OSPushSubscriptionChangedState) {
        let previousId = state.previous.id
        let currentId = state.current.id

        guard (previousId == nil || previousId?.isEmpty == true),
              let id = currentId, !id.isEmpty else { return }

        DispatchQueue.main.async { [weak self] in
            self?.onSubscribed()
        }
    }
}
