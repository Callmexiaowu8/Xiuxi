import SwiftUI

struct MenuBarView: View {
    let stateMachine: StateMachine

    private var icon: String {
        switch stateMachine.currentState {
        case .focusing: return "🍅"
        case .resting: return "☕"
        case .paused: return "⏸"
        }
    }

    var body: some View {
        Text(icon)
    }
}
