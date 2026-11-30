import SwiftUI
import Combine
import UserNotifications
import WidgetKit

@MainActor final class tZ:ObservableObject {
 @Published var state:rState
 @Published var language=rLocale()
 @Published var tab=0
 @Published var open=false
 @Published var note=""
 @Published var busy=false
 @Published var imported:[rV]=[]
 @Published var reminders=false
 @Published var denied=false
 let online=nZ()
 static let shared=tZ()
 init() {
  state=(rBox().data(forKey:"estado").flatMap{try? JSONDecoder().decode(rState.self,from:$0)}) ?? rState()
  imported=(rBox().data(forKey:"extra").flatMap{try? JSONDecoder().decode([rV].self,from:$0)}) ?? []
  reminders=rBox().bool(forKey:"reminders");online.owner=self
#if DEBUG
  if let slide = storeSlide {
   state = rState()
   state.daily = (0..<5).compactMap { Calendar.current.date(byAdding:.day,value: -$0,to:Date()).map { rDay($0) } }
   state.cups[rMonth()] = Dictionary(uniqueKeysWithValues:zip(rCats,[1160,950,880,1020]))
   state.bestEver = 1240
   var season = PassingSeason()
   season.start(15)
   for i in 0..<15 { season.best[i] = PassingDrill(i).par }
   if let next = season.drill.receivers(from:season.ball).first { season.pass(to:next) }
   rBox().set(try? JSONEncoder().encode(season),forKey:"passingSeason")
   if slide == 2 || slide == 3 {
    let questions = Array(rLibrary().filter { $0.cat == rCats[0] }.prefix(10))
    if !questions.isEmpty {
     var match = rRun(cat:rCats[0],questions:questions)
     for i in match.items.indices {
      match.items[i].order = Array(match.items[i].q.choices("en").indices)
      if slide == 3 || i < 3 {
       match.items[i].resolved = true
       match.items[i].left = 13
       match.items[i].chosen = match.items[i].q.answer
      }
     }
     match.at = slide == 3 ? questions.count-1 : min(3,questions.count-1)
     if slide == 3 { state.record(match) }
     state.active = match
    }
   }
   tab = slide == 6 ? 1 : slide == 7 ? 2 : 0
  }
#endif
 }
 func save() {
  if let d=try? JSONEncoder().encode(state){rBox().set(d,forKey:"estado")}
  let p=rPeek(streak:state.streak,season:state.season,best:state.best,friends:0,locale:language,period:rMonth(),day:state.daily.max() ?? "")
  if let d=try? JSONEncoder().encode(p) {rBox().set(d,forKey:"peek")}; WidgetCenter.shared.reloadAllTimelines()
 }
 func lang(_ x:String) {language=x;note="";online.message="";rBox().set(x,forKey:"tongue");save();if reminders {Task{await schedule()}}}
 func begin(_ cat:String,kind:String="solo",questions:[rV]?=nil,match:String?=nil) {
  guard state.active==nil else {open=true;return}
  let a=questions ?? Array(rLibrary().filter{$0.cat==cat}.shuffled().prefix(10));guard !a.isEmpty else{return}
  var x=rRun(cat:cat,kind:kind,questions:a,match:match)
  if kind=="local" {x.second=false;state.duo=x;state.firstScore=nil;state.secondScore=nil}
  state.active=x;if let match {rBox().set(a.map(\.id),forKey:"match-"+match)};save();open=true
 }
 func event() {
  guard let p=rEvent() else{return};let library=rLibrary();let questions=p.ids.compactMap{id in library.first{$0.id==id}}
  guard questions.count==10 else{return};let wasEmpty=state.active==nil;begin("events",kind:"event",questions:questions)
  if wasEmpty {state.active?.eventName=p.name;save()}
 }
 func daily() {guard !state.daily.contains(rDay()),let q=rDaily() else {return};begin("daily",kind:"daily",questions:[q])}
 func answer(_ a:Int?) {guard var x=state.active else{return};x.answer(a);state.active=x;save()}
 func tick() {if let x=state.active,!x.items[x.at].resolved,x.deadline<=Date() {answer(nil)}}
 func next() {
  guard var x=state.active else{return}
  if x.complete {finalize();return}; x.advance();state.active=x;save()
 }
 func finalize() {
  guard let x=state.active,x.complete else{return};state.record(x)
  if x.kind=="local" {if x.second {state.secondScore=x.score}else {state.firstScore=x.score}}
    save()
 }
 func second() {guard var x=state.duo else{return};x.id=UUID().uuidString;x.second=true;x.started=Date();x.deadline=Date().addingTimeInterval(20);state.active=x;save()}
 func close() {state.active=nil;state.duo=nil;save();open=false}
 func route(_ u:URL) {switch u.host {case "daily":tab=0;if state.active != nil {open=true}else{daily()};case "category":tab=0;let cat=u.lastPathComponent;if rCats.contains(cat){begin(cat)};case "events":tab=0;event();case "duels":tab=1;case "rank":tab=2;default:tab=0}}
 func erase() {rBox().removeObject(forKey:"passingSeason");state=rState();imported=[];rBox().removeObject(forKey:"extra");save()}
 func toggleReminders() async {
  if reminders {reminders=false;rBox().set(false,forKey:"reminders");UNUserNotificationCenter.current().removeAllPendingNotificationRequests();return}
  do {let ok=try await UNUserNotificationCenter.current().requestAuthorization(options:[.alert,.sound,.badge]);denied = !ok;reminders=ok;rBox().set(ok,forKey:"reminders");if ok {await schedule()}}catch{denied=true}
 }
 func schedule() async {
  let c=UNUserNotificationCenter.current();let s=await c.notificationSettings();guard s.authorizationStatus == .authorized || s.authorizationStatus == .provisional else {denied=true;reminders=false;return}
  c.removePendingNotificationRequests(withIdentifiers:["diaria"]+(0..<12).map{"classicos-\($0)"})
  let a=UNMutableNotificationContent();a.title=rT("daily",language);a.body=rT("ready",language);a.sound = .default;a.userInfo=["route":"daily"]
  var d=DateComponents();d.hour=19;d.minute=0
  try? await c.add(UNNotificationRequest(identifier:"diaria",content:a,trigger:UNCalendarNotificationTrigger(dateMatching:d,repeats:true)))
  let calendar=Calendar.current
  for m in 0..<12 {guard let base=calendar.date(byAdding:.month,value:m,to:Date()),let interval=calendar.dateInterval(of:.month,for:base) else{continue}
   let first=calendar.component(.weekday,from:interval.start);let offset=(7-first)%7
   guard let sat=calendar.date(byAdding:.day,value:offset,to:interval.start) else{continue}
   var comp=calendar.dateComponents([.year,.month,.day],from:sat);comp.hour=10;comp.minute=0
   if let next=calendar.date(from:comp),next>Date() {let b=UNMutableNotificationContent();b.title=rT("events",language);b.body=rT("eventTitle",language);b.sound = .default;b.userInfo=["route":"events"];try? await c.add(UNNotificationRequest(identifier:"classicos-\(m)",content:b,trigger:UNCalendarNotificationTrigger(dateMatching:comp,repeats:false)))}
  }
 }
 func remindTurn(_ id:String) async {
  guard reminders,!rBox().bool(forKey:"turn-"+id) else{return};let c=UNMutableNotificationContent();c.title=rT("myTurn");c.body=rT("turnNotice");c.userInfo=["route":"duels"]
  try? await UNUserNotificationCenter.current().add(UNNotificationRequest(identifier:"turn-"+id,content:c,trigger:UNTimeIntervalNotificationTrigger(timeInterval:2,repeats:false)));rBox().set(true,forKey:"turn-"+id)
 }
 func update() async {
  guard !busy else{return};let last=rBox().double(forKey:"downloadAt");guard Date().timeIntervalSince1970-last>=5 else{note=rT("waitUpdate");return};busy=true;defer{busy=false};rBox().set(Date().timeIntervalSince1970,forKey:"downloadAt")
  struct aE:Decodable {var response_code:Int;var results:[aR]}
  struct aR:Decodable {var question:String;var correct_answer:String;var incorrect_answers:[String]}
  func dec(_ s:String)->String {guard let d=Data(base64Encoded:s),let v=String(data:d,encoding:.utf8) else{return s};return v}
  do {
   var req=URLRequest(url:URL(string:"https://opentdb.com/api.php?amount=50&category=21&type=multiple&encode=base64")!);req.timeoutInterval=18
   let (d,r)=try await URLSession.shared.data(for:req);guard (r as? HTTPURLResponse)?.statusCode==200 else{throw URLError(.badServerResponse)}
   let batch=try JSONDecoder().decode(aE.self,from:d);guard batch.response_code==0 else{note=rT(batch.response_code==5 ? "waitUpdate":"noNew");return}
   var count=0
   for a in batch.results {let s=dec(a.question);let text=s.lowercased()
    let football=["soccer","association football","fifa","uefa","premier league","ronaldo","pelé","pele","messi","la liga","bundesliga","brasileirão","copa libertadores"]
    guard football.contains(where:text.contains),!["american football","nfl","rugby","cricket","quidditch","darts","basketball","baseball","hockey","tennis","golf","volleyball","swimming","skiing","cycling","boxing","bet","casino","gambl","odds","jackpot","slot","bonus","wager","cashout","cash-out","lottery","poker","stake","profit","aposta","apostar","salary","money","dollar","wage","million"].contains(where:text.contains) else{continue}
    let choices=([a.correct_answer]+a.incorrect_answers).map(dec);let whole=(s+" "+choices.joined(separator:" ")).lowercased()
    guard !["bet","casino","gambl","odds","jackpot","slot","bonus","wager","cashout","cash-out","lottery","poker","stake","profit","aposta","apostar","salary","money","dollar","wage","million","murder","cocaine","drug","sexual","alcohol","beer"].contains(where:whole.contains),choices.count==4,Set(choices).count==4,!imported.contains(where:{$0.ask("en")==s}) else{continue}
    let id="otdb-"+UUID().uuidString;imported.append(rV(id:id,cat:"extra",text:["en":s],options:["en":choices],answer:0,source:"Open Trivia DB · CC BY-SA 4.0"));count+=1
   }
   imported=Array(imported.suffix(150));rBox().set(try JSONEncoder().encode(imported),forKey:"extra");note=rT(count>0 ? "updated":"noNew")
  }catch{note=rT("networkError")}
 }
}
