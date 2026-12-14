import SwiftUI
import UniformTypeIdentifiers
import PizzaCore
import PizzaStorage
#if os(macOS)
import AppKit
#endif

struct PizzaBackupDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    var data = Data()
    init(data: Data = Data()) { self.data = data }
    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else { throw PizzaDataError.unknownFormat }
        _ = try PizzaBackup.decode(data)
        self.data = data
    }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}

private struct PreparedImport: Identifiable {
    let id = UUID()
    let backup: PizzaBackup
    let plan: PizzaImportPlan
}

struct DataManagementView: View {
    @EnvironmentObject private var store: OfferStore
    @Environment(\.dismiss) private var dismiss
    @AppStorage("appearance") private var appearance = "system"
    @State private var document = PizzaBackupDocument()
    @State private var exportFile = false
    @State private var importFile = false
    @State private var reading = false
    @State private var prepared: PreparedImport?
    @State private var restore = false
    @State private var refreshExamples = false
    @State private var removeExamples = false
    @State private var showMath = false
    @State private var message: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Deine Angebote") {
                    LabeledContent("Eigene Angebote", value: String(store.offers.filter { !$0.isExample }.count))
                    LabeledContent("Beispiele", value: String(store.offers.filter(\.isExample).count))
                    Button("Sicherung exportieren", systemImage: "square.and.arrow.up") { exportBackup() }
                        .disabled(store.loadFailed)
                    Button("Sicherung importieren", systemImage: "square.and.arrow.down") { importFile = true }
                        .disabled(reading)
                    Text("Die JSON-Datei enthält Angebote und Favoriten. Du kannst sie zum Sichern oder für die Übertragung zwischen iPhone und Mac verwenden. Beim Import bleiben vorhandene Angebote unverändert.")
                        .font(.footnote).foregroundStyle(PizzaTheme.muted)
                    if reading { ProgressView("Sicherung prüfen …") }
                }
                Section("Rückgängig und Wiederherstellung") {
                    Button("Letzte Listenänderung rückgängig", systemImage: "arrow.uturn.backward") { store.undoRemoval() }
                        .disabled(!store.canUndo)
                    Button("Vorherigen Speicherstand wiederherstellen", systemImage: "clock.arrow.circlepath") { restore = true }
                        .disabled(!store.hasPrevious)
                    Text("Vor jedem Speichern bleibt ein vorheriger gültiger Stand auf diesem Gerät erhalten. Beim Wiederherstellen wird auch die aktuelle Datei separat gesichert. Ein exportiertes Backup schützt zusätzlich vor Geräteverlust.")
                        .font(.footnote).foregroundStyle(PizzaTheme.muted)
                }
                Section("Beispielangebote") {
                    Button("Beispiele hinzufügen oder aktualisieren") { refreshExamples = true }.disabled(store.loadFailed)
                    Button("Beispiele entfernen", role: .destructive) { removeExamples = true }
                        .disabled(!store.offers.contains(where: \.isExample) || store.loadFailed)
                    Text("51 gespeicherte Menüpreise mit neutralen Geschäftsnamen, Abruf \(PizzaExamples.snapshotDate). Keine Live-Preise. Eigene Angebote bleiben beim Aktualisieren erhalten.")
                        .font(.footnote).foregroundStyle(PizzaTheme.muted)
                }
                Section("Darstellung und Hilfe") {
                    Picker("Darstellung", selection: $appearance) {
                        Text("Wie das System").tag("system")
                        Text("Hell").tag("light")
                        Text("Dunkel").tag("dark")
                    }
                    Button("So funktioniert die Rechnung", systemImage: "function") { showMath = true }
                    Text("Für einen Direktvergleich wählst du zwei Angebotskarten aus. Dort kannst du Stückzahlen und Lieferkosten unabhängig von den gespeicherten Preisen ausprobieren.")
                        .font(.footnote).foregroundStyle(PizzaTheme.muted)
                    Text("Alles bleibt lokal, ohne Anmeldung, Werbung oder Tracking. Es gibt keine automatische Synchronisierung. Die Watch hat einen eigenen Schnellrechner.")
                        .font(.footnote).foregroundStyle(PizzaTheme.muted)
                    LabeledContent("Version", value: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.0")
                    Link("Projekt und neue Versionen", destination: URL(string: "https://github.com/Woses/Pizza2/releases")!)
                }
                if let message { Section { Text(message).textSelection(.enabled) } }
                if let error = store.errorMessage { Section { Text(error).foregroundStyle(PizzaTheme.tomato) } }
            }
            .formStyle(.grouped).scrollContentBackground(.hidden)
            .foregroundStyle(PizzaTheme.ink).background(PizzaTheme.canvas)
            .navigationTitle("Daten & Hilfe")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Fertig") { dismiss() } } }
            .fileExporter(isPresented: $exportFile, document: document, contentType: .json,
                          defaultFilename: "Pizza2-Sicherung-" + String(ISO8601DateFormatter().string(from: Date()).prefix(10))) { result in
                switch result {
                case .success: message = "Die Sicherung wurde exportiert."
                case .failure(let error): if (error as NSError).code != NSUserCancelledError { message = error.localizedDescription }
                }
            }
            .fileImporter(isPresented: $importFile, allowedContentTypes: [.json]) { result in
                switch result {
                case .success(let url): readBackup(url)
                case .failure(let error): if (error as NSError).code != NSUserCancelledError { message = error.localizedDescription }
                }
            }
            .sheet(item: $prepared) { item in
                ImportReviewView(plan: item.plan, recovering: store.loadFailed) {
                    let previousCount = store.offers.count
                    if store.restoreBackup(item.backup) { message = "Import abgeschlossen. \(max(0, store.offers.count - previousCount)) neue Angebote übernommen."; prepared = nil }
                }
            }
            .sheet(isPresented: $showMath) { CalculationView() }
            .confirmationDialog("Vorherigen Stand wiederherstellen?", isPresented: $restore, titleVisibility: .visible) {
                Button("Wiederherstellen") { if store.restorePrevious() { message = "Der vorherige Stand ist wiederhergestellt." } }
            } message: { Text("Die aktuelle Liste wird ersetzt. Die aktuelle Datei bleibt zusätzlich als lokale Wiederherstellungskopie erhalten.") }
            .confirmationDialog("Beispiele aktualisieren?", isPresented: $refreshExamples, titleVisibility: .visible) {
                Button("Aktualisieren") { store.addExamples() }
            } message: { Text("Vorhandene Beispielpreise werden ersetzt. Eigene Angebote und Favoriten bleiben erhalten. Die Änderung lässt sich rückgängig machen.") }
            .confirmationDialog("Beispiele entfernen?", isPresented: $removeExamples, titleVisibility: .visible) {
                Button("Beispiele entfernen", role: .destructive) { store.removeExamples() }
            } message: { Text("Eigene Angebote bleiben erhalten. Du kannst das Entfernen rückgängig machen.") }
        }
        #if os(macOS)
        .frame(width: 620, height: 720)
        #endif
    }

    private func exportBackup() {
        do {
            let data = try PizzaBackup(offers: store.offers).data()
            #if os(macOS)
            // Use the native save panel on macOS, with a snapshot captured before presenting it.
            let panel = NSSavePanel()
            panel.allowedContentTypes = [.json]
            panel.canCreateDirectories = true
            panel.nameFieldStringValue = "Pizza2-Sicherung-" + String(ISO8601DateFormatter().string(from: Date()).prefix(10)) + ".json"
            panel.title = "Pizza²-Sicherung exportieren"
            panel.prompt = "Exportieren"
            NSApp.activate()
            panel.begin { response in
                guard response == .OK, let url = panel.url else { return }
                do { try data.write(to: url, options: .atomic); message = "Die Sicherung wurde exportiert." }
                catch { message = "Export fehlgeschlagen: \(error.localizedDescription)" }
            }
            #else
            document = PizzaBackupDocument(data: data)
            exportFile = true
            #endif
        } catch { message = error.localizedDescription }
    }
    private func readBackup(_ url: URL) {
        reading = true
        Task { @MainActor in
            defer { reading = false }
            do {
                let backup = try await Task.detached(priority: .userInitiated) {
                    let scoped = url.startAccessingSecurityScopedResource()
                    defer { if scoped { url.stopAccessingSecurityScopedResource() } }
                    return try PizzaBackup.decode(PizzaCollection.read(url))
                }.value
                prepared = PreparedImport(backup: backup, plan: try store.importPlan(backup))
            } catch { message = error.localizedDescription }
        }
    }
}

private struct ImportReviewView: View {
    @Environment(\.dismiss) private var dismiss
    let plan: PizzaImportPlan
    let recovering: Bool
    let confirm: () -> Void
    var body: some View {
        NavigationStack {
            Form {
                Section("Geprüfter Inhalt") {
                    LabeledContent("Neue Angebote", value: String(plan.additions.count))
                    LabeledContent("Bereits vorhanden", value: String(plan.unchanged))
                    LabeledContent("Abweichende vorhandene Einträge", value: String(plan.conflicts))
                }
                if recovering {
                    Text("Die gespeicherte Liste ist nicht lesbar. Diese Sicherung wird als neue Liste wiederhergestellt. Die beschädigte Originaldatei bleibt separat erhalten.")
                }
                Text("Vorhandene Angebote und Favoriten werden nicht überschrieben. Einträge mit derselben Kennung und anderen Werten bleiben unverändert. Nur neue Angebote kommen hinzu.")
                    .foregroundStyle(PizzaTheme.muted)
                if plan.additions.isEmpty { Text("Es gibt nichts Neues zu importieren.") }
            }.formStyle(.grouped).foregroundStyle(PizzaTheme.ink)
                .navigationTitle("Import prüfen")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Abbrechen") { dismiss() } }
                    ToolbarItem(placement: .confirmationAction) { Button(recovering ? "Wiederherstellen" : "Importieren", action: confirm).disabled(plan.additions.isEmpty) }
                }
        }
        #if os(macOS)
        .frame(width: 540, height: 380)
        #endif
    }
}
