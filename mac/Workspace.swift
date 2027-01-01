import SwiftUI
import UniformTypeIdentifiers

let titles = [
    "Bayern München gewinnt das Finale der Champions League",
    "Europäische Zentralbank senkt die Zinsen für Banken",
    "Apple präsentiert neues iPhone mit schnellerem Prozessor",
    "SPÖ und ÖVP verhandeln über eine neue Koalition im Nationalrat",
    "USA und Russland verhandeln über den Krieg in Syrien",
    "Forscher entdecken neue Galaxien im Universum",
    "Filmfestival in Cannes eröffnet mit einem neuen Film",
    "Polizei ermittelt nach Verkehrsunfall in Wien",
    "Klimawandel und Umweltverschmutzung bedrohen Tiere und Pflanzen"
]
let categories = ["Sports","Economy","Technology","Politics","World","Science","Culture","Society","Nature"]
let icons = ["soccerball","chart.line.uptrend.xyaxis","cpu","building.columns","globe.europe.africa","atom","theatermasks","person.2","leaf"]

@main
@MainActor
final class Zeilenkompass: NSObject, NSApplicationDelegate {
    var window: NSWindow?
    let engine = Engine()
    static func main() {
        let delegate = Zeilenkompass()
        let model = delegate.engine
        if CommandLine.arguments.contains("--smoke-test") {
            guard model.languages.count == 249, model.hasExpanded,
                  model.predict(titles[0])?.label == "Spor",
                  model.predict("") == nil else { exit(1) }
            let reason = "The top two scores are too close. Review both categories."
            guard model.languages.keys.allSatisfy({ model.locales[$0] != nil && model.uiText[$0] != nil }),
                  ["tr", "fr"].allSatisfy({ model.text(reason, language: $0) != reason }),
                  let ambiguous = model.predict("Berlin", expanded: true),
                  ambiguous.closeCall, ambiguous.needsReview,
                  ambiguous.category(strict: false) == nil,
                  ambiguous.category(strict: true) == nil else { exit(3) }
            for (title,name) in zip(titles,categories) {
                guard model.predict(title, expanded:true)?.label == name else { print(name); exit(2) }
            }
            print("Both models, 249 languages and nine examples passed")
            exit(0)
        }
    
        let app = NSApplication.shared
        app.setActivationPolicy(.regular)
        app.delegate = delegate
        withExtendedLifetime(delegate) { app.run() }
    }

    static func installMenu(_ engine: Engine, language: String) {
        func title(_ key: String) -> String { engine.text(key, language: language) }
        let menu = NSMenu()
        let appMenu = NSMenu()
        appMenu.addItem(withTitle:title("Quit {app}").replacingOccurrences(of:"{app}", with:"Zeilenkompass"), action:#selector(NSApplication.terminate(_:)), keyEquivalent:"q")
        menu.addItem(withTitle:"", action:nil, keyEquivalent:"").submenu = appMenu
        let edit = NSMenu(title:title("Edit"))
        for (name, action, key) in [("Undo","undo:","z"),("Cut","cut:","x"),("Copy","copy:","c"),("Paste","paste:","v"),("Select All","selectAll:","a")] {
            edit.addItem(withTitle:title(name), action:Selector(action), keyEquivalent:key)
        }
        menu.addItem(withTitle:edit.title, action:nil, keyEquivalent:"").submenu = edit
        NSApp.mainMenu = menu
    }

    func applicationDidFinishLaunching(_ note: Notification) {
        Self.installMenu(engine, language: UserDefaults.standard.string(forKey:"language") ?? "en")
        let theme = UserDefaults.standard.integer(forKey:"appearance")
        if theme != 0 { NSApp.appearance = NSAppearance(named:theme == 2 ? .darkAqua:.aqua) }
        let view = Workspace(engine:engine)
        let win = NSWindow(contentViewController:NSHostingController(rootView:view))
        win.styleMask = [.titled,.resizable,.closable,.miniaturizable,.fullSizeContentView]
        win.title = "Zeilenkompass"
        win.setContentSize(NSSize(width:1040,height:800))
        win.contentMinSize = NSSize(width:820,height:625)
        win.isReleasedWhenClosed = false
        win.center()
        window = win
        win.makeKeyAndOrderFront(nil)
        DispatchQueue.main.async {win.makeFirstResponder(nil)}
        NSApp.activate(ignoringOtherApps:true)
    }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender:NSApplication)->Bool {true}
}

struct Workspace: View {
    let engine: Engine
    @AppStorage("language") var language = "en"
    @AppStorage("appearance") var appearance = 0
    @Environment(\.colorScheme) var scheme
    @StateObject var vm: Session
    init(engine: Engine) {
        self.engine = engine
        _vm = StateObject(wrappedValue: Session(engine))
    }
    @FocusState var editing: Bool
    var dark: Bool { scheme == .dark }
    var accent: Color { dark ? Color(red:0.39,green:0.86,blue:0.74) : Color(red:0,green:0.41,blue:0.35) }
    var panel: Color { dark ? Color(white:0.175) : .white }
    var threshold: Double { vm.expanded ? engine.expandedThreshold : engine.threshold }
    func t(_ i:Int)->String { (engine.locales[language] ?? engine.locales["en"] ?? Array(repeating:"—",count:42))[i] }
    func l(_ key: String) -> String { engine.text(key, language: language) }
    func label(_ name:String)->String {
        let i = categories.firstIndex(of:name) ?? ["Spor","Ekonomi","Teknoloji"].firstIndex(of:name) ?? 0
        if i < 3 {return t(8+i)}
        return l(name)
    }
    func pct(_ x:Double)->String {x.formatted(.percent.precision(.fractionLength(0...2)))}
    func run(_ value:String, save:Bool=true) {
        let text = value.trimmingCharacters(in:.whitespacesAndNewlines)
        vm.headline = text
        vm.result = engine.predict(text,expanded:vm.expanded)
        vm.invalid = vm.result == nil
        editing = false
        if save && vm.result != nil {
            vm.history.removeAll{$0 == text}
            vm.history = Array(([text]+vm.history).prefix(12))
        }
    }
    func openText(){
        let picker=NSOpenPanel()
        picker.allowedContentTypes=[.plainText]
        guard picker.runModal() == .OK, let url=picker.url else {return}
        do {
            let text=try String(contentsOf:url,encoding:.utf8)
            run(text.split(whereSeparator:{$0.isNewline}).map{String($0).trimmingCharacters(in:.whitespaces)}.first{!$0.isEmpty} ?? "")
        } catch { vm.error=error.localizedDescription }
    }
    func displayName(_ code:String)->String {
        ["tr":"Türkçe", "de":"Deutsch", "en":"English"][code] ?? engine.languages[code] ?? code
    }
    var languageOptions:[String] {
        let priority = ["en","de","tr"]
        let all = priority + engine.languages.keys.filter { !priority.contains($0) }.sorted { displayName($0) < displayName($1) }
        return all.filter { code in
            let local = Locale(identifier:code).localizedString(forLanguageCode:code) ?? ""
            let fields = [displayName(code), engine.languages[code] ?? "", code, local].joined(separator:" ")
            return vm.query.isEmpty || fields.localizedStandardContains(vm.query)
        }
    }
    var sidebar: some View {
        ScrollView {
            VStack(alignment:.leading,spacing:6) {
                Button { vm.batchOpen = true } label:{
                    Label(l("Batch analysis"),systemImage:"square.stack.3d.up")
                        .frame(maxWidth:.infinity,alignment:.leading).padding(10)
                        .background(accent.opacity(0.13),in:RoundedRectangle(cornerRadius:10))
                        .contentShape(Rectangle())
                }.buttonStyle(.plain).keyboardShortcut("b",modifiers:[.command,.shift])
                Divider().padding(.vertical,8)
                Text(t(7).uppercased()).font(.caption.bold()).foregroundStyle(.secondary).padding(.bottom,5)
                ForEach(0..<(vm.expanded ? 9 : 3),id: \.self) { i in
                    Button { run(titles[i]) } label:{
                        HStack(spacing:10){
                            Image(systemName:icons[i]).frame(width:20).foregroundStyle(accent)
                            Text(label(categories[i])).fontWeight(.medium)
                        }.frame(maxWidth:.infinity,alignment:.leading).padding(9)
                            .background(vm.headline==titles[i] ? accent.opacity(0.16) : .clear,in:RoundedRectangle(cornerRadius:9))
                            .contentShape(Rectangle())
                    }.buttonStyle(.plain)
                }
                if !vm.history.isEmpty {
                    Divider().padding(.vertical,8)
                    HStack { Text(l("Recent")).font(.headline); Spacer()
                        Button {vm.history=[]} label:{Image(systemName:"trash")}.buttonStyle(.plain).help(l("Clear history")).accessibilityLabel(l("Clear history"))
                    }
                    ForEach(vm.history,id: \.self) { title in
                        Button {run(title)} label:{Text(title).lineLimit(2).multilineTextAlignment(.leading).frame(maxWidth:.infinity,alignment:.leading).padding(.vertical,4)}.buttonStyle(.plain)
                    }
                }
            }.padding(16)
        }.background(dark ? Color(white:0.13) : Color(red:0.91,green:0.94,blue:0.94))

        .safeAreaInset(edge:.bottom){
            Label(t(0),systemImage:"checkmark.shield").font(.caption).foregroundStyle(.secondary).padding(14)
        }
    }
    var editor: some View {
        VStack(alignment:.leading,spacing:14){
            HStack {
                Label(t(3),systemImage:"text.alignleft").font(.headline)
                Spacer()
                Button(t(4)){vm.headline="";vm.result=nil;vm.invalid=false;editing=true}.buttonStyle(.borderless)
            }
            TextField(t(5),text:Binding(get:{vm.headline},set:{if vm.headline != $0 {vm.headline=$0;vm.result=nil;vm.invalid=false}}),axis:.vertical)
                .textFieldStyle(.plain).font(.system(size:23,weight:.medium,design:.rounded))
                .lineLimit(2...5).focused($editing)
            Divider()
            HStack {
                Toggle(t(25),isOn:$vm.strict).toggleStyle(.switch).controlSize(.small)
                Spacer()
                Button {run(vm.headline)} label:{Label(t(6),systemImage:"sparkle.magnifyingglass").padding(.horizontal,6)}
                    .buttonStyle(.borderedProminent).controlSize(.large).keyboardShortcut(.return,modifiers:.command)
            }
            Text(l("High confidence requires a top score of at least {limit}. Lower scores need review. A high score can still be wrong.")
                .replacingOccurrences(of: "{limit}", with: pct(threshold)) + " " +
                l("If the gap is below 10 percentage points, review is always required."))
                .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
        }.padding(20).background(panel,in:RoundedRectangle(cornerRadius:16))
    }
    func chart(_ prediction:Prediction)->some View {
        let rows = prediction.scores.sorted {
            $0.value == $1.value ? $0.key < $1.key : $0.value > $1.value
        }
        let category = prediction.category(strict: vm.strict)
        let review = category == nil
        let emphasized = Set(rows.prefix(prediction.closeCall ? 2 : 1).map(\.key))
        return VStack(alignment:.leading,spacing:10) {
            HStack {
                Image(systemName:review ? "eye" : "scope").font(.title2).foregroundStyle(accent)
                Text(category.map(label) ?? t(13)).font(.title.bold())
                Spacer()
                Text(prediction.needsReview ? (review ? t(11) : t(13)) : t(14)).font(.callout.weight(.medium)).foregroundStyle(accent)
            }
            if prediction.closeCall {
                Text(l("The top two scores are too close. Review both categories."))
                    .font(.callout).fixedSize(horizontal: false, vertical: true)
            }
            ForEach(rows,id:\.key) { row in
                HStack(spacing:14) {
                    Text(label(row.key)).lineLimit(1).frame(width:110,alignment:.leading)
                    GeometryReader { geo in
                        ZStack(alignment:.leading) {
                            Capsule().fill(Color.secondary.opacity(0.13))
                            Capsule().fill(emphasized.contains(row.key) ? accent : accent.opacity(0.48))
                                .frame(width:geo.size.width*row.value)
                        }
                    }.frame(height:7)
                    Text(pct(row.value)).monospacedDigit().frame(width:74,alignment:.trailing)
                }.font(.callout)
            }
            if !review && !prediction.clues.isEmpty {
                Divider()
                Text(t(15)+" · "+prediction.clues.joined(separator:"   /   ")).font(.caption).foregroundStyle(.secondary)
            }
        }.padding(20).background(panel,in:RoundedRectangle(cornerRadius:16))
    }
    var body: some View {
        HStack(spacing:0) {
            sidebar.frame(width:216)
            Divider()

            ScrollView {
                VStack(alignment:.leading,spacing:16){
                    HStack {
                        Text(t(1)).font(.title2.bold())
                        Spacer()
                        Picker("",selection:$vm.expanded){
                            Text(l("9 topics")).tag(true)
                            Text(l("3 topics")).tag(false)
                        }.labelsHidden().pickerStyle(.segmented).frame(width:190)
                        .onChange(of:vm.expanded){ if !vm.headline.isEmpty{run(vm.headline,save:false)} }
                    }
                    editor
                    if let result = vm.result {chart(result)} else {Text(vm.invalid ? t(17):t(12)).foregroundStyle(.secondary).padding()}
                    HStack {
                        Text(t(23)+"  "+pct(vm.expanded ? engine.expandedAccuracy:engine.accuracy))
                        Spacer()
                        Text(t(25)+" · "+t(27)+"  "+pct(vm.expanded ? engine.expandedCoverage:engine.coverage))
                    }.font(.caption).foregroundStyle(.secondary)
                }.padding(24).frame(maxWidth:980)
            }
            .safeAreaInset(edge:.bottom){
                HStack {
                    Text(l("Under development by {author}").replacingOccurrences(of:"{author}", with:"Ateş Kayra Bolat"))
                    Spacer()
                    Text(language=="en" ? "DER STANDARD · One Million Posts" : l("Translated by Google"))
                }.font(.caption).foregroundStyle(.secondary).padding(12).background(.bar)
            }
        }
        .frame(minWidth:820,minHeight:625)
        .tint(accent)
        .sheet(isPresented:$vm.batchOpen) { batchPanel }
        .toolbar {
            Button(action:openText){Image(systemName:"folder")}.keyboardShortcut("o").help(l("Open text file"))
            Button {vm.headline="";vm.result=nil;vm.invalid=false;editing=true} label:{Image(systemName:"square.and.pencil")}.keyboardShortcut("n").help(t(4))
            Button {vm.findLanguage.toggle()} label:{
                Image(systemName:"globe")
            }.help(t(38)).accessibilityLabel(t(38))
            .popover(isPresented:$vm.findLanguage, arrowEdge:.bottom) {
                VStack(alignment:.leading,spacing:10) {
                    Text(t(38)).font(.headline)
                    TextField(l("Search languages"), text:$vm.query)
                        .textFieldStyle(.roundedBorder)
                    ScrollView {
                        LazyVStack(alignment:.leading, spacing:2) {
                            ForEach(languageOptions,id: \.self){ code in
                                Button {
                                    language=code
                                    vm.findLanguage=false
                                    vm.query=""
                                } label: {
                                    HStack {
                                        Text(displayName(code)).lineLimit(1)
                                        Spacer()
                                        if language==code {Image(systemName:"checkmark").foregroundStyle(accent)}
                                        else {Text(code.uppercased()).font(.caption).foregroundStyle(.secondary)}
                                    }.padding(6).contentShape(Rectangle())
                                }.buttonStyle(.plain)
                            }
                        }
                    }
                }.frame(width:255,height:335).padding(14)
            }
            Menu {
                Picker(l("Appearance"),selection:$appearance){
                    Text(l("System")).tag(0)
                    Text(l("Light")).tag(1)
                    Text(l("Dark")).tag(2)
                }.pickerStyle(.inline)
            } label:{Image(systemName:dark ? "moon.fill":"sun.max")}.help(l("Appearance")).accessibilityLabel(l("Appearance"))
        }
        .preferredColorScheme(appearance==0 ? nil:(appearance==2 ? .dark:.light))
        .onChange(of:language) { Zeilenkompass.installMenu(engine, language:language) }
        .onChange(of:appearance) {
            NSApp.appearance = appearance == 0 ? nil : NSAppearance(named:appearance == 2 ? .darkAqua:.aqua)
        }
        .alert(vm.error,isPresented:Binding(get:{!vm.error.isEmpty},set:{_ in vm.error=""})){Button(l("OK")){vm.error=""}}
    }
}

final class Session: ObservableObject {
    init(_ engine:Engine) {
        result = engine.predict(titles[3], expanded:true)
    }
    @Published var headline = titles[3]
    @Published var result: Prediction?
    @Published var expanded = true
    @Published var strict = false
    @Published var findLanguage = false
    @Published var query = ""
    @Published var batchOpen = false
    @Published var history: [String] = []
    @Published var invalid = false
    @Published var error = ""
}
