import Foundation

let rQ = "group.studio.betaorda.football"
let rU = "betaorda"
let rCats = ["clubs", "national", "legends", "derbies"]
let rLangs = ["en", "pt-BR", "es", "de", "fr", "it", "ar", "zh-Hant"]
func rBox() -> UserDefaults { UserDefaults(suiteName: rQ) ?? .standard }
func rDay(_ d:Date = .now) -> String { let f=DateFormatter(); f.locale=Locale(identifier:"en_US_POSIX"); f.dateFormat="yyyy-MM-dd"; return f.string(from:d) }
let rEpoch:TimeInterval=1793577600
let rCycle:TimeInterval=2419200
func rMonth(_ d:Date = .now)->String {String(Int(floor((d.timeIntervalSince1970-rEpoch)/rCycle)))}
func rPeriod(_ d:Date = .now)->Date {Date(timeIntervalSince1970:rEpoch+floor((d.timeIntervalSince1970-rEpoch)/rCycle)*rCycle)}
func rSeasonText()->String {let f=DateFormatter();f.locale=Locale(identifier:rLocale());f.timeZone=TimeZone(secondsFromGMT:0);f.dateStyle = .medium;return f.string(from:rPeriod())+" – "+f.string(from:rPeriod().addingTimeInterval(rCycle-1))+" · UTC"}
func rLocale()->String {
 if let s=rBox().string(forKey:"tongue"),rLangs.contains(s) { return s }
 for identifier in Locale.preferredLanguages {
  let language = Locale.Language(identifier: identifier)
  let code = language.languageCode?.identifier
  if code == "zh", language.script?.identifier == "Hant" { return "zh-Hant" }
  if code == "pt" { return "pt-BR" }
  if let code, rLangs.contains(code) { return code }
 }
 return "en"
}
private let rWords: [String:[String:String]] = {
 guard let u=Bundle.main.url(forResource:"Palavras",withExtension:"json"),let d=try? Data(contentsOf:u),let x=try? JSONDecoder().decode([String:[String:String]].self,from:d) else {return [:]};return x
}()
func rT(_ k:String,_ lang:String = rLocale())->String { rWords[lang]?[k] ?? rWords["en"]?[k] ?? k }
struct rV: Codable, Identifiable, Equatable {
 var id:String; var cat:String; var text:[String:String]; var options:[String:[String]]; var answer:Int; var source:String
 func ask(_ l:String = rLocale())->String {text[l] ?? rQuestionsByID[id]?.text[l] ?? text["en"] ?? ""}
 func choices(_ l:String = rLocale())->[String] { options[l] ?? rQuestionsByID[id]?.options[l] ?? options["en"] ?? [] }
}
private let rBundledQuestions: [rV] = { guard let u=Bundle.main.url(forResource:"Perguntas",withExtension:"json"),let d=try? Data(contentsOf:u), let a=try? JSONDecoder().decode([rV].self,from:d) else{return []}; return a }()
private let rQuestionsByID = Dictionary(uniqueKeysWithValues:rBundledQuestions.map { ($0.id,$0) })
func rLibrary()->[rV] { rBundledQuestions }
func rDaily(_ d:Date = .now)->rV? {let a=rLibrary(); let n=rDay(d).utf8.reduce(0){($0*31+Int($1)) % 100003}; return a.isEmpty ? nil : a[n % a.count]}
struct rPick:Codable,Equatable { var q:rV; var order:[Int]; var chosen:Int?; var left:Int=0; var resolved=false
 var correct:Bool {resolved && chosen==q.answer}
}
struct rRun:Codable,Identifiable,Equatable {
 var id=UUID().uuidString;var eventName:[String:String]?=nil;var cat:String;var kind:String;var items:[rPick];var at=0;var deadline:Date;var started=Date();var match:String?;var second=false
 init(cat:String,kind:String="solo",questions:[rV],match:String?=nil) {self.cat=cat;self.kind=kind;self.match=match;items=questions.map{rPick(q:$0,order:Array($0.choices("en").indices).shuffled())};deadline=Date().addingTimeInterval(20)}
 var score:Int {items.reduce(0){$0 + ($1.correct ? 100 + max(0,min(20,$1.left))*2 : 0)}}
 var hits:Int {items.filter(\.correct).count}
 var complete:Bool { !items.isEmpty && at==items.count-1 && items[at].resolved }
 mutating func answer(_ value:Int?,now:Date = .now) {
 guard items.indices.contains(at),!items[at].resolved else {return}
 let t=max(0,min(20,Int(ceil(deadline.timeIntervalSince(now)))))
 items[at].chosen=t>0 ? value : nil;items[at].left=t;items[at].resolved=true
 }
 mutating func advance(now:Date = .now) {guard at<items.count-1,items[at].resolved else{return};at+=1;deadline=now.addingTimeInterval(20)}
}
struct rPast:Codable,Identifiable {var id:String;var date:Date;var cat:String;var score:Int;var hits:Int;var count:Int;var who:String;var kind:String;var reviewIDs:[String]?=nil;var reviewPicks:[Int]?=nil;var reviewTime:[Int]?=nil }
struct rState:Codable {
 var cups:[String:[String:Int]]=[:];var bestEver=0;var history:[rPast]=[];var daily:[String]=[];var active:rRun?;var duo:rRun?;var firstScore:Int?;var secondScore:Int?;var pending:[String:Int]=[:];var submitted:[String]=[]
 var streak:Int { var n=0;var d=Date();let c=Calendar.current
 if !daily.contains(rDay(d)) {d=c.date(byAdding:.day,value:-1,to:d) ?? d}
 while daily.contains(rDay(d)) {n+=1;d=c.date(byAdding:.day,value:-1,to:d) ?? d;if n>10000 {break}};return n }
 var best:Int {max(bestEver,history.filter{$0.count==10}.map(\.score).max() ?? 0)}
 func cup(_ cat:String)->Int {cups[rMonth()]?[cat] ?? 0}
 var season:Int {rCats.reduce(0){$0+cup($1)}}
 mutating func record(_ x:rRun) {guard !history.contains(where:{$0.id==x.id}) else{return}
 history.insert(rPast(id:x.id,date:.now,cat:x.cat,score:x.score,hits:x.hits,count:x.items.count,who:x.kind=="local" ? (x.second ? "player2":"player1") : "",kind:x.kind,reviewIDs:x.items.map{$0.q.id},reviewPicks:x.items.map{$0.chosen ?? -1},reviewTime:x.items.map(\.left)),at:0)
 if x.items.count==10 {bestEver=max(bestEver,x.score)}
 if x.kind=="solo",rCats.contains(x.cat){var m=cups[rMonth()] ?? [:];m[x.cat]=max(m[x.cat] ?? 0,x.score);cups[rMonth()]=m}
 history=Array(history.prefix(300))
 if x.kind=="daily",!daily.contains(rDay(x.started)) {daily.append(rDay(x.started))}
 }
}
struct rWire:Codable {var version=1;var ids:[String];var scores:[String:Int]=[:]}
struct rPeek:Codable {
 var streak:Int;var season:Int;var best:Int;var friends:Int;var locale:String;var period:String=rMonth();var day:String=""
 func at(_ date:Date)->rPeek {var p=self;if p.period != rMonth(date){p.season=0;p.period=rMonth(date)};let previous=Calendar.current.date(byAdding:.day,value:-1,to:date) ?? date;if p.day != rDay(date) && p.day != rDay(previous){p.streak=0};return p}
}

func rDate(_ d:Date,_ time:Bool=false)->String {let f=DateFormatter();f.locale=Locale(identifier:rLocale());f.dateStyle = .medium;f.timeStyle=time ? .short:.none;return f.string(from:d)}

struct rPack:Codable {var id:String;var name:[String:String];var ids:[String]}
func rEvent()->rPack? {guard let u=Bundle.main.url(forResource:"Pacotes",withExtension:"json"),let d=try? Data(contentsOf:u),let all=try? JSONDecoder().decode([rPack].self,from:d),!all.isEmpty else{return nil};return all[(Calendar.current.component(.month,from:Date())-1)%all.count]}
