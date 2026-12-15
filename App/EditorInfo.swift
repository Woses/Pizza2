import SwiftUI
import PizzaCore
#if os(iOS)
import UIKit
#endif

struct EditorInfoButton: View {
    let topic: String
    var extra = ""
    @State private var showing = false
    private var help: PizzaEditorHelpTopic { PizzaEditorHelp.topics[topic] ?? PizzaEditorHelp.topics["overview"]! }
    private var text: String { help.text + (extra.isEmpty ? "" : "\n\n" + extra) }
    var body: some View {
        Button {
            #if os(iOS)
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
            #endif
            showing = true
        } label: {
            Image(systemName: "info.circle").font(.system(size: 17)).foregroundStyle(PizzaTheme.ink)
                .frame(width: 44, height: 44).contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityLabel("Information zu \(help.title)")
        #if os(iOS)
        .alert(help.title, isPresented: $showing) { Button("Verstanden", role: .cancel) {} } message: { Text(text) }
        #else
        .popover(isPresented: $showing, arrowEdge: .bottom) {
            VStack(alignment: .leading, spacing: 14) {
                Text(help.title).font(.headline)
                Text(text).font(.subheadline)
                Button("Verstanden") { showing = false }.keyboardShortcut(.cancelAction)
            }.padding(20).frame(width: 300).foregroundStyle(PizzaTheme.ink).background(PizzaTheme.canvas)
        }
        #endif
    }
}
struct EditorInfoHeader: View {
    let title: String
    let topic: String
    var extra = ""
    var body: some View {
        HStack(spacing: 8) {
            Text(title).textCase(nil)
            Spacer(minLength: 4)
            EditorInfoButton(topic: topic, extra: extra)
        }.textCase(nil).frame(maxWidth: .infinity)
    }
}
