import SwiftUI
import WidgetKit
import AppIntents

enum Family: String, CaseIterable {
    case love = "Meu Amor", pet = "Ritinha", inbox = "Recados & Lembretes"
}

struct Snapshot: TimelineEntry {
    var date = Date()
    let family: Family
    var uid = ""
    var image = ""
    var detail = ""
    var task = ""
    var status = ""
    var nonce = UUID().uuidString
}

struct Provider: TimelineProvider {
    let family: Family
    func placeholder(in context: Context) -> Snapshot {
        Snapshot(family:family,detail:"Pink & Punk")
    }
    func getSnapshot(in context: Context, completion: @escaping (Snapshot) -> Void) {
        if context.isPreview { completion(placeholder(in:context)); return }
        Task { completion(await load()) }
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<Snapshot>) -> Void) {
        Task {
            let entry = await load()
            completion(Timeline(entries:[entry],policy:.after(Date().addingTimeInterval(900))))
        }
    }
    func load() async -> Snapshot {
        var item = Snapshot(family:family)
        do {
            let (uid,token) = try await API.session()
            let state = try await API.rpc(token,"state")
            let love = state["love"] as? JSON ?? [:]
            switch family {
            case .love:
                let portrait = love["variant"] as? String ?? love["partner"] as? String ?? "lara"
                item.image = portrait + (love["gesture"] is String ? "" : "-rest")
                item.detail = love["gesture"] as? String ?? "Um carinho pra você"
                let format = DateFormatter()
                format.locale = Locale(identifier:"en_US_POSIX")
                format.dateFormat = "yyyy-MM-dd"
                if let start = format.date(from:love["start"] as? String ?? "") {
                    let days = Calendar.current.dateComponents([.day],from:start,to:Date()).day ?? 0
                    item.detail = String(days) + " dias · " + item.detail
                }
            case .pet:
                guard let pet = state["pet"] as? JSON, let levels = pet["levels"] as? [Int], levels.count >= 3 else { throw Issue.unavailable }
                let wear = pet["wear"] as? String
                item.image = wear == "Laço" ? "pet-bow" : wear == "Boina" ? "pet-hat" : "pet"
                item.detail = "Alimentação " + String(levels[0]) + "% · Energia " + String(levels[2]) + "%"
            case .inbox:
                let prefs = try await API.call("/rest/v1/pp_entries?kind=eq.settings&select=extra&limit=1",nil,token) as? [JSON]
                let settings = prefs?.first?["extra"] as? JSON ?? [:]
                let mode = settings["mode"] as? String
                var lines = [String]()
                if mode != "Lembretes", let note = love["note"] as? String { lines.append(note) }
                if mode != "Recados" {
                    let path = "/rest/v1/pp_entries?kind=eq.task&deleted=is.null&select=id,due,extra,body&or=(owner.eq." + uid + ",extra->>consent.eq.accepted)&and=(or(extra->>done.is.null,extra->>done.neq.true))&order=due.asc&limit=1"
                    let rows = try await API.call(path,nil,token) as? [JSON]
                    if let row = rows?.first, let id = row["id"] as? String {
                        item.task = id
                        let extra = row["extra"] as? JSON
                        let preview = settings["preview"] as? Bool == true && extra?["health"] as? Bool != true
                        var title = preview ? (row["body"] as? String ?? "Lembrete") : "Lembrete"
                        let iso = ISO8601DateFormatter()
                        let raw = row["due"] as? String ?? ""
                        let plain = iso.date(from:raw)
                        iso.formatOptions.insert(.withFractionalSeconds)
                        if let due = plain ?? iso.date(from:raw) {
                            title = due.formatted(date:.numeric,time:.shortened) + " · " + title
                        }
                        lines.insert(title,at:0)
                    }
                }
                item.detail = lines.isEmpty ? "Tudo em dia" : lines.joined(separator:"\n")
            }
            item.uid = uid
            if let notice = Vault.read(family.rawValue), notice["uid"] as? String == uid,
               let stamp = notice["time"] as? Double, Date().timeIntervalSince1970 - stamp < 120 {
                item.status = notice["text"] as? String ?? ""
            }
        } catch Issue.login { item.detail = "Conecte sua conta no Pink & Punk." }
        catch { item.detail = "Não foi possível atualizar." }
        return item
    }
}

struct HomeAction: AppIntent {
    static var title: LocalizedStringResource = "Ação do Pink & Punk"
    static var openAppWhenRun: Bool = false
    static var isDiscoverable: Bool = false
    @Parameter(title:"Ação") var action: String
    @Parameter(title:"Conta") var account: String
    @Parameter(title:"Lembrete") var target: String
    @Parameter(title:"Pedido") var request: String
    @Parameter(title:"Widget") var widget: String
    init() {}
    init(_ item: Snapshot, _ label: String) {
        action = label
        account = item.uid
        target = item.task.isEmpty ? "-" : item.task
        request = item.nonce
        widget = item.family.rawValue
    }
    func perform() async throws -> some IntentResult {
        guard let family = Family(rawValue:widget) else { throw Issue.rejected }
        var text = "Atualizado"
        do {
            if action != "Atualizar" {
                let (uid,token) = try await API.session()
                guard uid == account else { throw Issue.login }
                let op: String
                let payload: JSON
                switch (family,action) {
                case (.love,"Carinho"),(.love,"Beijo"):
                    op = "create"; payload = ["kind":"gesture","body":action]
                case (.pet,"Alimentar"),(.pet,"Brincar"):
                    op = "care"; payload = ["body":action]
                case (.inbox,"Concluir"),(.inbox,"+10 min"):
                    guard UUID(uuidString:target) != nil else { throw Issue.rejected }
                    op = action == "Concluir" ? "done" : "later"; payload = ["id":target]
                case (.inbox,"Enviar ♥"):
                    op = "create"; payload = ["kind":"note","body":"Pensei em você ♥"]
                default: throw Issue.rejected
                }
                let reply = try await API.rpc(token,op,payload,request:request)
                text = reply["duplicate"] as? Bool == true ? "Já processado" : "Feito ✓"
            }
        } catch { text = "Não confirmado" }
        try? Vault.save(widget,["uid":account,"time":Date().timeIntervalSince1970,"text":text])
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

struct Card: View {
    let item: Snapshot
    var buttons: [String] {
        if item.uid.isEmpty { return ["Atualizar"] }
        switch item.family {
        case .love: return ["Carinho","Beijo"]
        case .pet: return ["Alimentar","Brincar"]
        case .inbox: return item.task.isEmpty ? ["Enviar ♥","Atualizar"] : ["Concluir","+10 min","Enviar ♥"]
        }
    }
    var body: some View {
        VStack(alignment:.leading,spacing:7) {
            HStack {
                Text(item.family.rawValue).font(.headline)
                Spacer()
                Text(item.status).font(.caption2)
            }
            HStack {
                if !item.image.isEmpty {
                    Image(item.image).resizable().scaledToFit().frame(width:52,height:52)
                }
                Text(item.detail).font(.subheadline).lineLimit(2).privacySensitive()
            }.frame(maxHeight:.infinity)
            HStack {
                ForEach(buttons,id:\.self) { label in
                    Button(intent:HomeAction(item,label)) {
                        Text(label).font(.caption.bold()).lineLimit(1).minimumScaleFactor(0.75)
                    }.buttonStyle(.borderedProminent).tint(Color(red:0.65,green:0.12,blue:0.3))
                }
            }
        }
        .foregroundStyle(Color(red:0.33,green:0.11,blue:0.19))
        .containerBackground(for:.widget) {
            LinearGradient(colors:[Color(red:1,green:0.96,blue:0.88),Color(red:1,green:0.82,blue:0.87)],startPoint:.topLeading,endPoint:.bottomTrailing)
        }
    }
}

protocol PinkWidget: Widget {
    var family: Family { get }
}
extension PinkWidget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind:"pink." + String(describing:family),provider:Provider(family:family)) { Card(item:$0) }
            .configurationDisplayName(Text(family.rawValue))
            .description("Ações do Pink & Punk na Tela de Início.")
            .supportedFamilies([.systemMedium])
    }
}
struct LoveWidget: PinkWidget { let family = Family.love }
struct PetWidget: PinkWidget { let family = Family.pet }
struct InboxWidget: PinkWidget { let family = Family.inbox }
@main struct PinkBundle: WidgetBundle {
    var body: some Widget {
        LoveWidget()
        PetWidget()
        InboxWidget()
    }
}
