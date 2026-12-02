import SwiftUI
import Combine
@preconcurrency import BackgroundTasks
import UserNotifications
@preconcurrency import GameKit

private let gInk=Color(red:0.08,green:0.07,blue:0.065)
private let gGreen=Color(red:0.64,green:0.25,blue:0.025)
private let gSun=Color(red:1,green:0.58,blue:0.07)
private let gPaper=Color(red:0.98,green:0.96,blue:0.93)

final class gDel:NSObject,UIApplicationDelegate,UNUserNotificationCenterDelegate {
 static let refreshID="studio.betaorda.football.refresh"
 @MainActor static func plan() {
  guard rBox().bool(forKey:"bgUpdates") else {BGTaskScheduler.shared.cancel(taskRequestWithIdentifier:refreshID);return}
  let request=BGAppRefreshTaskRequest(identifier:refreshID);request.earliestBeginDate=Date().addingTimeInterval(3600);try? BGTaskScheduler.shared.submit(request)
 }
 func application(_ application:UIApplication,didFinishLaunchingWithOptions launchOptions:[UIApplication.LaunchOptionsKey:Any]?=nil)->Bool {
  AppConfiguration.configure(host: "https://api.betaorda.online")
  UNUserNotificationCenter.current().delegate=self
  BGTaskScheduler.shared.register(forTaskWithIdentifier:Self.refreshID,using:nil){task in
   let work=Task{@MainActor in
    guard rBox().bool(forKey:"bgUpdates") else{task.setTaskCompleted(success:true);return}
    await tZ.shared.update();Self.plan();task.setTaskCompleted(success:!Task.isCancelled && tZ.shared.note != rT("networkError"))
   };task.expirationHandler={work.cancel()}
  };return true
 }
 func userNotificationCenter(_ center:UNUserNotificationCenter,didReceive response:UNNotificationResponse,withCompletionHandler completionHandler:@escaping()->Void) {let route=response.notification.request.content.userInfo["route"] as? String ?? "daily";Task{@MainActor in tZ.shared.route(URL(string:"\(rU)://\(route)")!)};completionHandler()}
}
@main struct gA:App {
 @UIApplicationDelegateAdaptor(gDel.self) var a
 @StateObject private var z=tZ.shared
 @Environment(\.scenePhase) private var phase
 @ViewBuilder private var entry: some View {
#if DEBUG
  if let slide = storeSlide, [1,4,5].contains(slide) {
   NavigationStack { TrainingGround(quiz:z) }
  } else if let slide = storeSlide, [2,3].contains(slide) {
   gRound(z:z)
  } else { gRoot(z:z) }
#else
  gRoot(z:z)
#endif
 }
 var body: some Scene {
  WindowGroup {
   WebLaunchView { link in
    entry.tint(gGreen)
     .preferredColorScheme(z.tab == 0 ? .dark : .light)
     .environment(\.locale, Locale(identifier: z.language))
     .environment(\.layoutDirection, z.language == "ar" ? .rightToLeft : .leftToRight)
     .onChange(of: link, initial: true) { _, event in
      if let url = event?.url, url.host != "native" { z.route(url) }
     }
     .onChange(of: phase) { _, phase in
      if phase == .background { gDel.plan() }
      if phase == .active { z.tick() }
     }
   }
  }
 }
}
let stadiumBlack = Color(red:0.063,green:0.069,blue:0.062)
let stadiumOrange = Color(red:1,green:0.48,blue:0.10)
let stadiumCream = Color(red:1,green:0.95,blue:0.83)

struct MatchCut: Shape {
 func path(in rect:CGRect) -> Path {
  let cut=min(rect.height*0.27,16)
  var p=Path(); p.move(to:CGPoint(x:0,y:0));p.addLine(to:CGPoint(x:rect.width,y:0))
  p.addLine(to:CGPoint(x:rect.width,y:rect.height-cut));p.addLine(to:CGPoint(x:rect.width-cut,y:rect.height))
  p.addLine(to:CGPoint(x:0,y:rect.height));p.closeSubpath();return p
 }
}
struct MatchAction: ButtonStyle {
 var primary=true
 @Environment(\.isEnabled) var enabled
 func makeBody(configuration:Configuration) -> some View {
  configuration.label.font(.custom("AvenirNextCondensed-HeavyItalic",size:21,relativeTo:.headline))
   .padding(.horizontal,16).padding(.vertical,9).foregroundStyle(primary ? stadiumBlack:stadiumCream)
   .background(primary ? stadiumOrange:stadiumBlack,in:MatchCut())
   .overlay { MatchCut().stroke(stadiumCream.opacity(primary ? 0:0.5),lineWidth:1) }
   .opacity(enabled ? (configuration.isPressed ? 0.78:1):0.55)
 }
}
struct gRoot:View {
 @ObservedObject var z:tZ
 private let names=["home","duels","ranking","settings"]
 private let icons=["soccerball","person.2.fill","chart.bar.fill","slider.horizontal.3"]
 var body:some View {
  ZStack {
   tab(0) { gHome(z:z) }
   tab(1) { gDuels(z:z,n:z.online) }
   tab(2) { gRank(z:z,n:z.online) }
   tab(3) { gSettings(z:z) }
  }.safeAreaInset(edge:.bottom,spacing:0) {
   HStack(spacing:2) { ForEach(names.indices,id:\.self) { i in
    Button { z.tab=i } label:{
     VStack(spacing:3) { Rectangle().fill(i == z.tab ? stadiumOrange:.clear).frame(height:3)
      Image(systemName:icons[i]).font(.system(size:15,weight:.heavy))
      Text(rT(names[i])).font(.custom("AvenirNextCondensed-DemiBold",size:13,relativeTo:.caption)).textCase(.uppercase)
     }.padding(.bottom,5).frame(maxWidth:.infinity,minHeight:45).foregroundStyle(i == z.tab ? stadiumOrange:stadiumCream)
    }.buttonStyle(.plain).accessibilityIdentifier("nav-"+names[i]).accessibilityAddTraits(z.tab==i ? .isSelected:[])
   }}.padding(.horizontal,8).background(stadiumBlack.shadow(.drop(radius:4)))
  }.fullScreenCover(isPresented:$z.open){gRound(z:z)}
 }
 private func tab<V:View>(_ index:Int,@ViewBuilder _ content:()->V) -> some View {
  NavigationStack {content()}.opacity(z.tab==index ? 1:0).allowsHitTesting(z.tab==index).accessibilityHidden(z.tab != index)
 }
}
struct gHome:View {
 @ObservedObject var z:tZ
 @Environment(\.horizontalSizeClass) private var width
 var body:some View {
  ScrollView {
   VStack(spacing:0) {
    ZStack(alignment:.bottomLeading) {
     GeometryReader { geo in
      HStack(spacing:0) {
       if width == .regular { Spacer(minLength:0) }
       Image("Touchline").resizable().scaledToFill()
        .frame(width:width == .regular ? min(geo.size.width,geo.size.height*1.3):geo.size.width,height:geo.size.height,alignment:.top).clipped()
      }.frame(width:geo.size.width,height:geo.size.height).background(stadiumBlack).allowsHitTesting(false).accessibilityHidden(true)
     }
     LinearGradient(stops:[.init(color:.black.opacity(0.13),location:0),.init(color:.clear,location:0.46),.init(color:.black.opacity(0.91),location:1)],startPoint:.top,endPoint:.bottom)
     VStack(alignment:.leading,spacing:0) {
      Text("Betaorda").textCase(.uppercase).font(.custom("AvenirNextCondensed-HeavyItalic",size:width == .regular ? 100:73,relativeTo:.largeTitle))
       .tracking(-3).foregroundStyle(stadiumCream).lineLimit(1).minimumScaleFactor(0.65)
      Text(rT("headline")).font(.custom("AvenirNextCondensed-DemiBold",size:22,relativeTo:.headline)).foregroundStyle(stadiumOrange)
     }.padding(.horizontal,20).padding(.bottom,15)
    }.frame(height:width == .regular ? 390:285)
    NavigationLink { TrainingGround(quiz:z) } label:{
     HStack {
      VStack(alignment:.leading,spacing:1) {
       Text(rT("training")).textCase(.uppercase).font(.custom("AvenirNextCondensed-HeavyItalic",size:33,relativeTo:.title))
       Text(rT("trainingSummary")).font(.caption.monospaced().bold())
      };Spacer();Image(systemName:"arrow.up.right").font(.largeTitle.bold())
     }.padding(.horizontal,18).padding(.vertical,13).foregroundStyle(stadiumBlack).background(stadiumOrange)
    }.buttonStyle(.plain).accessibilityIdentifier("training-ground")
    VStack(alignment:.leading,spacing:20) {
     HStack(spacing:0) {
      stat(rT("streak"),z.state.streak)
      Rectangle().fill(stadiumOrange).frame(width:1,height:42)
      stat(rT("best"),z.state.best)
      Rectangle().fill(stadiumOrange).frame(width:1,height:42)
      stat(rT("season"),z.state.season)
     }
     if z.state.active != nil { Button(rT("resume")){z.open=true}.buttonStyle(MatchAction()).accessibilityIdentifier("resume") }
     Button {z.daily()} label:{
      VStack(alignment:.leading,spacing:6) {
       HStack {Text(rT("daily")).textCase(.uppercase).font(.caption.monospaced().bold());Spacer();Image(systemName:z.state.daily.contains(rDay()) ? "checkmark":"arrow.up.right")}.foregroundStyle(stadiumOrange)
       Text(rDaily()?.ask(z.language) ?? "").font(.custom("AvenirNextCondensed-Bold",size:23,relativeTo:.title3)).multilineTextAlignment(.leading)
      }.padding(.vertical,12).overlay(alignment:.top){Rectangle().fill(stadiumCream).frame(height:1)}
     }.buttonStyle(.plain).disabled(z.state.daily.contains(rDay())).accessibilityIdentifier("daily-start")
     Text(rT("categories")).textCase(.uppercase).font(.custom("AvenirNextCondensed-HeavyItalic",size:29,relativeTo:.title))
     Text(rT("roundInfo")).font(.caption.monospaced())
     LazyVGrid(columns:[GridItem(.adaptive(minimum:145),spacing:8)],spacing:8) {
      ForEach(rCats,id:\.self){k in Button {z.begin(k)} label:{
       HStack{Text(rT(k));Spacer();Image(systemName:"arrow.up.right").font(.caption)}
      }.buttonStyle(MatchAction(primary:false)).accessibilityIdentifier("cat-"+k)}
     }
     Button {z.event()} label:{
      HStack{VStack(alignment:.leading){Text(rT("events")).font(.caption.monospaced());Text(rEvent()?.name[z.language] ?? rT("eventTitle"))};Spacer();Image(systemName:"flag.checkered")}
     }.buttonStyle(MatchAction()).accessibilityIdentifier("event-start")
     Text(rT("calendarNote")).font(.caption)
     Button {z.tab=2} label:{HStack{Text(rT("season"));Spacer();Text("\(z.state.season) / 5 600");Image(systemName:"arrow.right")}}.buttonStyle(MatchAction(primary:false))
    }.padding(18).foregroundStyle(stadiumCream)
   }.frame(maxWidth:920)
  }.frame(maxWidth:.infinity).background(stadiumBlack).toolbar(.hidden,for:.navigationBar)
 }
 private func stat(_ title:String,_ n:Int)->some View {
  VStack(alignment:.leading,spacing:0){Text(verbatim:String(format:"%02d",n)).font(.custom("AvenirNextCondensed-HeavyItalic",size:35,relativeTo:.title))
   Text(title).font(.caption2.monospaced().bold()).textCase(.uppercase)}.frame(maxWidth:.infinity,alignment:.leading).padding(.leading,9)
 }
}
struct gDuels:View {
 @ObservedObject var z:tZ;@ObservedObject var n:nZ
 @Environment(\.horizontalSizeClass) var width
 @Environment(\.dynamicTypeSize) var typeSize
 var body:some View {
  ScrollView {LazyVGrid(columns:width == .regular && !typeSize.isAccessibilitySize ? [GridItem(.flexible(),alignment:.top),GridItem(.flexible(),alignment:.top)] : [GridItem(.flexible())],alignment:.leading,spacing:20){
   VStack(alignment:.leading,spacing:18){Image(systemName:"person.2.circle.fill").font(.system(size:50)).foregroundStyle(gGreen);Text(rT("localDuel")).font(.custom("AvenirNextCondensed-HeavyItalic",size:32,relativeTo:.title));Text(rT("localInfo")).foregroundStyle(stadiumCream.opacity(0.85));HStack{Label(rT("player1"),systemImage:"person.fill");Spacer();Text(rT("versus")).font(.caption.bold());Spacer();Label(rT("player2"),systemImage:"person.fill")}.font(.subheadline);Button(rT("start")){z.begin("duels",kind:"local",questions:Array(rLibrary().shuffled().prefix(10)))}.buttonStyle(MatchAction()).accessibilityIdentifier("local-start")}.padding(24).frame(maxWidth:.infinity,alignment:.leading).background(stadiumBlack,in:MatchCut()).foregroundStyle(stadiumCream)
Duel14x4(ids:rLibrary().map(\.id)){ids in let bank=rLibrary();let cards=ids.compactMap{id in bank.first{$0.id==id}};if cards.count==10 {z.begin("duels",kind:"solo",questions:cards)}}
  }.padding(20).frame(maxWidth:1100).frame(maxWidth:.infinity)}.background(gPaper).navigationTitle(rT("duels"))
 }
}
struct gRank:View {
 @ObservedObject var z:tZ;@ObservedObject var n:nZ
 var body:some View {ScrollView{VStack(alignment:.leading,spacing:20){
  VStack(alignment:.leading,spacing:12){Label(rT("season"),systemImage:"trophy.fill").font(.title3.bold());Text(rSeasonText()).font(.subheadline);Text("\(z.state.season) / 5 600").font(.system(size:36,weight:.black,design:.rounded));Text(rT("seasonInfo")).font(.subheadline);ForEach(rCats,id:\.self){k in let best=z.state.cup(k);HStack{Text(rT(k));Spacer();Text("\(best) / 1 400").monospacedDigit()}.font(.subheadline)}}.padding(24).background(stadiumOrange,in:MatchCut())
Rankeb456(points:["★":z.state.best],slips:z.state.history.compactMap{row in guard let ids=row.reviewIDs,let picks=row.reviewPicks else{return nil};return Sealeb456.Slip(ids:ids,picks:picks,time:row.reviewTime ?? Array(repeating:0,count:picks.count))},answers:Dictionary(rLibrary().map{($0.id,$0.answer)},uniquingKeysWith:{a,_ in a}))
  Text(rT("localRank")).font(.title2.bold())
  if z.state.history.isEmpty {ContentUnavailableView(rT("emptyRank"),systemImage:"flag.checkered")}
  ForEach(Array(z.state.history.filter{$0.count==10}.sorted{$0.score>$1.score}.prefix(5).enumerated()),id:\.element.id){i,h in HStack{Text(String(format:"%02d",i+1)).font(.title2.bold()).foregroundStyle(gGreen);VStack(alignment:.leading){Text(rT(h.cat)).font(.headline);Text(rDate(h.date)).font(.caption).foregroundStyle(.secondary)};Spacer();Text("\(h.score)").font(.title2.bold()).monospacedDigit()}.padding(18).overlay(alignment:.top){Rectangle().fill(stadiumBlack).frame(height:1)}}
  if !z.state.history.isEmpty {Text(rT("history")).font(.title2.bold());ForEach(z.state.history.prefix(20)){h in HStack{VStack(alignment:.leading){Text(rT(h.cat)).font(.headline);Text(rDate(h.date,true)).font(.caption).foregroundStyle(.secondary);if !h.who.isEmpty {Text(rT(h.who)).font(.caption)}};Spacer();VStack(alignment:.trailing){Text("\(h.hits) / \(h.count)").bold();Text("\(h.score) "+rT("points")).font(.caption)}}.padding().overlay(alignment:.top){Rectangle().fill(stadiumBlack).frame(height:1)}}}
  Text(rT("scoring")).font(.caption).foregroundStyle(.secondary)
 }.padding(20).frame(maxWidth:900).frame(maxWidth:.infinity)}.background(gPaper).navigationTitle(rT("ranking"))}
}
struct gSettings:View {
 @ObservedObject var z:tZ;@State private var erase=false
 let names=["English","Português (Brasil)","Español","Deutsch","Français","Italiano","العربية","繁體中文"]
 var body:some View {Form{
  Section {Picker(rT("language"),selection:Binding(get:{z.language},set:{z.lang($0)})){ForEach(Array(rLangs.enumerated()),id:\.element){i,k in Text(names[i]).tag(k)}}.accessibilityIdentifier("language")}
  Section(rT("reminders")){Text(rT("reminderInfo")).font(.subheadline);Button(rT(z.reminders ? "disable":"enable")){Task{await z.toggleReminders()}}.accessibilityIdentifier("notifications");if z.denied{Text(rT("denied")).font(.caption)}}
  Section(rT("updates")){Text(rT("updateInfo")).font(.subheadline);Toggle(rT("background"),isOn:Binding(get:{rBox().bool(forKey:"bgUpdates")},set:{v in rBox().set(v,forKey:"bgUpdates");gDel.plan();z.objectWillChange.send()}));Text(rT("backgroundInfo")).font(.caption);Button{Task{await z.update()}}label:{HStack{Text(rT("download"));if z.busy{Spacer();ProgressView()}}}.disabled(z.busy).accessibilityIdentifier("download");if !z.note.isEmpty{Text(z.note).font(.caption)};if !z.imported.isEmpty{Button(rT("englishPack")+" (\(z.imported.count))"){z.begin("extra",kind:"extra",questions:Array(z.imported.shuffled().prefix(10)))}.accessibilityIdentifier("extra-start")}}
  Section {NavigationLink(rT("widgetTitle")){gGallery().navigationTitle(rT("widgetTitle"))}}
  Section(rT("sources")){Text(rT("sourceInfo"));Text("FIFA · CBF · Open Trivia DB").font(.caption);Text("Open Trivia DB: CC BY-SA 4.0\nopentdb.com · creativecommons.org/licenses/by-sa/4.0/").font(.caption).textSelection(.enabled);Text(rT("calendarNote"));Text(rT("scoring"))}
  Section(rT("privacy")){Text(rT("privacyInfo")).font(.subheadline);Button(rT("reset"),role:.destructive){erase=true}.accessibilityIdentifier("erase")}
  Section {HStack{Image(systemName:"soccerball").foregroundStyle(gGreen);Text("Betaorda");Spacer();Text("1.4.4 (144)").foregroundStyle(.secondary)}.font(.caption)}
 }.navigationTitle(rT("settings")).confirmationDialog(rT("resetConfirm"),isPresented:$erase,titleVisibility:.visible){Button(rT("reset"),role:.destructive){z.erase()};Button(rT("cancel"),role:.cancel){}}}
}
private struct QuizPress:ButtonStyle {
 func makeBody(configuration:Configuration)->some View {configuration.label.scaleEffect(configuration.isPressed ? 0.985:1)}
}
struct gRound:View {
 @ScaledMetric(relativeTo:.title2) private var questionSize:CGFloat=27
 func gL(_ key:String)->String {rT(key,z.language)}
 @ObservedObject var z:tZ
 @Environment(\.horizontalSizeClass) var width
 @Environment(\.dynamicTypeSize) var typeSize
 @State private var pulse=Date()
 let clock=Timer.publish(every:0.25,on:.main,in:.common).autoconnect()
 var body:some View {NavigationStack{
  ScrollView {if let x=z.state.active {
   VStack(alignment:.leading,spacing:22){
    if z.state.history.contains(where:{$0.id==x.id}) {result(x)}else {question(x)}
   }.padding(22).frame(maxWidth:920).frame(maxWidth:.infinity)
  }}.frame(maxWidth:.infinity).background(stadiumBlack).foregroundStyle(stadiumCream).navigationTitle(z.state.active?.eventName?[z.language] ?? gL(z.state.active?.cat ?? "round")).navigationBarTitleDisplayMode(.inline)
  .toolbar{ToolbarItem(placement:.topBarLeading){Button{z.save();z.open=false}label:{Image(systemName:"xmark")}.accessibilityLabel(gL("leave")).accessibilityIdentifier("round-leave")}}
 }.preferredColorScheme(.dark).tint(stadiumOrange).environment(\.locale,Locale(identifier:z.language)).interactiveDismissDisabled().onReceive(clock){d in pulse=d;z.tick()}.onAppear{z.tick()}}
 @ViewBuilder func question(_ x:rRun)->some View {
  let pick=x.items[x.at]
  let remains=max(0,Int(ceil(x.deadline.timeIntervalSince(pulse))))
  if x.kind=="local" {HStack{player("player1",active:!x.second,score:z.state.firstScore);player("player2",active:x.second,score:z.state.secondScore)}}
  HStack(alignment:.bottom) {
   VStack(alignment:.leading){Text(gL("question")).font(.caption.monospaced().bold()).textCase(.uppercase)
    Text(String(format:"%02d",x.at+1)+" / "+String(format:"%02d",x.items.count)).font(.custom("AvenirNextCondensed-HeavyItalic",size:38,relativeTo:.title))}
   Spacer()
   Label("\(remains)",systemImage:"stopwatch.fill").font(.title.monospacedDigit().bold()).foregroundStyle(remains<6 ? Color(red:1,green:0.46,blue:0.40):stadiumOrange).accessibilityLabel("\(remains) "+gL("seconds"))
  }
  HStack(spacing:3){ForEach(x.items.indices,id:\.self){i in Rectangle().fill(i <= x.at ? stadiumOrange:stadiumCream.opacity(0.25)).frame(height:5)}}
  Text(pick.q.ask()).font(.custom("AvenirNextCondensed-HeavyItalic",size:width == .regular ? 43:34,relativeTo:.title)).fixedSize(horizontal:false,vertical:true).accessibilityIdentifier("question-text")
  LazyVGrid(columns:width == .regular && !typeSize.isAccessibilitySize ? [GridItem(.flexible()),GridItem(.flexible())]:[GridItem(.flexible())],spacing:9){
   ForEach(Array(pick.order.enumerated()),id:\.element){i,index in
    let right=pick.resolved && index==pick.q.answer
    Button{z.answer(index)}label:{
     HStack(spacing:15){
      Text(["A","B","C","D"][i]).font(.custom("AvenirNextCondensed-HeavyItalic",size:29)).foregroundStyle(right ? stadiumCream:stadiumOrange).frame(width:36)
      Text(pick.q.choices()[index]).font(.headline).multilineTextAlignment(.leading);Spacer()
      if right {Image(systemName:"checkmark.circle.fill")} else if pick.chosen==index {Image(systemName:"xmark.circle.fill")}
     }.padding(.vertical,11).padding(.horizontal,12).frame(maxWidth:.infinity,minHeight:56)
      .background(right ? Color(red:0.12,green:0.38,blue:0.21):stadiumBlack,in:MatchCut())
      .overlay {MatchCut().stroke(stadiumCream.opacity(0.65))}
    }.buttonStyle(QuizPress()).disabled(pick.resolved).accessibilityIdentifier("answer-\(i)")
   }
  }
  if pick.resolved {
   VStack(alignment:.leading,spacing:8){Text(gL(pick.correct ? "correct":pick.chosen==nil ? "timeout":"incorrect")).font(.headline).foregroundStyle(stadiumOrange)
    Text(gL("correctAnswer")+": "+pick.q.choices()[pick.q.answer]).font(.subheadline)
    Button(gL(x.complete ? "finish":"next")){z.next()}.buttonStyle(MatchAction()).accessibilityIdentifier("next")
   }
  }
 }
 func player(_ key:String,active:Bool,score:Int?)->some View {VStack(alignment:.leading,spacing:8){Label(gL(key),systemImage:"person.fill").font(.headline);Text(score.map{String($0)+" "+gL("points")} ?? (active ? gL("myTurn"):gL("waiting"))).font(.caption)}.padding(16).frame(maxWidth:.infinity,alignment:.leading).background(active ? stadiumOrange.opacity(0.22):stadiumBlack,in:MatchCut())}
 @ViewBuilder func result(_ x:rRun)->some View {
  VStack(alignment:.leading,spacing:12){Image(systemName:"rosette").font(.system(size:52)).foregroundStyle(stadiumBlack);Text(gL("result")).font(.largeTitle.bold());Text("\(x.score)").font(.system(size:60,weight:.black,design:.rounded)).monospacedDigit();Text("\(x.hits) / \(x.items.count) · "+gL("correct")).font(.title3)}.foregroundStyle(stadiumBlack).padding(26).frame(maxWidth:.infinity,alignment:.leading).background(stadiumOrange,in:MatchCut()).accessibilityIdentifier("result")
  if x.kind=="local",!x.second {Button(gL("handoff")){z.second()}.buttonStyle(MatchAction()).controlSize(.large).accessibilityIdentifier("handoff")}
  else {
   if x.kind=="local",let a=z.state.firstScore,let b=z.state.secondScore {Text(gL("duelResult")).font(.title2.bold());HStack{player("player1",active:a>=b,score:a);player("player2",active:b>=a,score:b)};Text(a==b ? gL("draw") : gL(a>b ? "player1":"player2")).font(.headline)}
   if x.kind=="online" {Text(gL(z.state.pending[x.match ?? ""]==nil ? "sent":"pending")).font(.subheadline)}
   Button(gL("done")){z.close()}.buttonStyle(MatchAction()).controlSize(.large).accessibilityIdentifier("result-done")
  }
  Text(gL("review")).font(.title2.bold())
  ForEach(Array(x.items.enumerated()),id:\.offset){i,p in VStack(alignment:.leading,spacing:12){Text("\(i+1). "+p.q.ask()).font(.headline);Label(gL("correctAnswer")+": "+p.q.choices()[p.q.answer],systemImage:"checkmark.circle.fill").foregroundStyle(stadiumOrange);if !p.correct {Text(gL("yourAnswer")+": "+(p.chosen.map{p.q.choices()[$0]} ?? gL("unanswered"))).foregroundStyle(.secondary)};Text(p.q.source=="fifa" ? "FIFA":(p.q.source=="cbf" ? "CBF":(p.q.source.hasPrefix("Open") ? p.q.source:gL("sources")))).font(.caption).foregroundStyle(.secondary)}.font(.subheadline).padding(20).frame(maxWidth:.infinity,alignment:.leading).background(stadiumBlack,in:MatchCut()).overlay{MatchCut().stroke(stadiumCream.opacity(0.45))}}
 }
}

import CryptoKit
private enum Sealeb456 {
 struct Slip:Codable {let ids:[String];let picks:[Int];let time:[Int]}
 struct Card:Codable,Identifiable {let id:String;var points:[String:Int];var day:String?;var slip:Slip?;var signed:Bool?}
 struct Packet:Codable {let publicKey:Data;let content:Data;let signature:Data}
 static let prefix="Betaorda-2/"
 static func owner(_ pub:Data)->String {SHA256.hash(data:pub).map{String(format:"%02x",$0)}.joined()}
 static func pack(_ card:Card,key:Curve25519.Signing.PrivateKey)throws->String {
  let data=try JSONEncoder().encode(card)
  let authenticated=Data(prefix.utf8)+data
  let packet=Packet(publicKey:key.publicKey.rawRepresentation,content:data,signature:try key.signature(for:authenticated))
  return prefix+(try JSONEncoder().encode(packet)).base64EncodedString()
 }
 static func retaining(_ incoming:Card,in history:[Card])->[Card] {
  let normalized = incoming.id.lowercased()
  let others = history.filter { $0.id.lowercased() != normalized }
  let updated = others + [incoming]
  return Array(updated.filter { $0.signed == true }.suffix(80)) +
         Array(updated.filter { $0.signed != true }.suffix(40))
 }
 static func earlier(_ raw:String,allowed:Set<String>)->Card? {
  let older=String(prefix.dropLast(3))+"-1/"
  guard raw.hasPrefix(older),raw.utf8.count<=4000,let data=Data(base64Encoded:String(raw.dropFirst(older.count))),
    let item=try? JSONDecoder().decode(Card.self,from:data),UUID(uuidString:item.id) != nil,!item.points.isEmpty,
    item.points.keys.allSatisfy(allowed.contains),item.points.values.allSatisfy({(0...1000000000).contains($0)}) else{return nil}
  return Card(id:item.id,points:item.points,day:nil,slip:nil,signed:false)
 }
 static func unpack(_ raw:String)throws->Card {
  guard raw.hasPrefix(prefix),raw.utf8.count<=16384,let data=Data(base64Encoded:String(raw.dropFirst(prefix.count))) else{throw CocoaError(.fileReadCorruptFile)}
  let packet=try JSONDecoder().decode(Packet.self,from:data)
  let publicKey=try Curve25519.Signing.PublicKey(rawRepresentation:packet.publicKey)
  guard publicKey.isValidSignature(packet.signature,for:Data(prefix.utf8)+packet.content) else{throw CocoaError(.fileReadCorruptFile)}
  var item=try JSONDecoder().decode(Card.self,from:packet.content)
  guard item.id==owner(packet.publicKey) else{throw CocoaError(.fileReadCorruptFile)}
  item.signed=true;return item
 }
 static func total(_ slip:Slip?,answers:[String:Int])->Int? {
  guard let slip,slip.ids.count==10,Set(slip.ids).count==10,slip.picks.count==10,slip.time.count==10 else{return nil}
  var result=0
  for i in slip.ids.indices {
   guard let correct=answers[slip.ids[i]],(-1...3).contains(slip.picks[i]),(0...20).contains(slip.time[i]) else{return nil}
   if slip.picks[i]==correct {result+=100 + 2 * slip.time[i]}
  };return result
 }
}
private struct Rankeb456:View {
 typealias Card=Sealeb456.Card
 let points:[String:Int]
 let slips:[Sealeb456.Slip];let answers:[String:Int]
 @AppStorage("studio.betaorda.football.scorecard.signer.v2") private var identity=Data()
 @AppStorage("studio.betaorda.football.scorecard.cards") private var saved=Data()
 @Environment(\.locale) private var locale
 @State private var entry=""
 @State private var invalid=false
  private var words:[String]{let all:[String:[String]]=["ar":["بطاقات النتائج","شارك بطاقة نتيجتك","ألصق بطاقة نتيجة","أضف البطاقة","أنت","بطاقة غير صالحة"],"zh":["成績卡","分享我的成績卡","貼上成績卡","加入成績卡","你","成績卡無效"],"en":["Scorecards","Share my scorecard","Paste a scorecard","Add scorecard","You","Invalid scorecard"],"pt":["Placares","Compartilhar placar","Cole um placar","Adicionar placar","Você","Placar inválido"],"de":["Ergebniskarten","Ergebnis teilen","Ergebniskarte einfügen","Ergebnis hinzufügen","Du","Ungültige Ergebniskarte"],"fr":["Feuilles de score","Partager mon score","Coller un score","Ajouter le score","Vous","Score non valide"],"es":["Tarjetas de puntuación","Compartir mi tarjeta","Pega una tarjeta","Añadir tarjeta","Tú","Tarjeta no válida"],"it":["Schede punteggio","Condividi il punteggio","Incolla una scheda","Aggiungi scheda","Tu","Scheda non valida"]];return all[locale.language.languageCode?.identifier ?? "en"] ?? all["en"]!}
 private var captions:[String] {let a:[String:[String]]=["ar":["بطاقة نتيجة موقّعة","بطاقات سابقة · غير موثّقة","العب جولة من عشرة أسئلة لتشارك إجاباتك.","أُعيد حساب النتيجة من عشر إجابات."],"zh":["已簽署的成績卡","舊版成績卡・未驗證","完成一輪十題問答，即可分享作答紀錄。","已根據十道題的答案重新計分。"],"en":["Signed scorecard", "Earlier cards · unverified", "Play a ten-question round to share its answers.", "Score recalculated from ten answers."],"de":["Signierte Ergebniskarte", "Frühere Karten · ungeprüft", "Spiele eine Runde mit zehn Fragen, um die Antworten zu teilen.", "Punktzahl aus zehn Antworten berechnet."],"pt":["Placar assinado", "Placares anteriores · sem verificação", "Jogue uma rodada de dez perguntas para compartilhar as respostas.", "Pontuação recalculada com dez respostas."],"fr":["Carte de score signée", "Anciennes cartes · non vérifiées", "Jouez une manche de dix questions pour partager vos réponses.", "Score recalculé à partir de dix réponses."],"es":["Tarjeta de puntuación firmada", "Tarjetas anteriores · sin verificar", "Juega una ronda de diez preguntas para compartir las respuestas.", "Puntuación recalculada a partir de diez respuestas."],"it":["Scheda punteggio firmata", "Schede precedenti · non verificate", "Gioca un turno di dieci domande per condividere le risposte.", "Punteggio ricalcolato da dieci risposte."]];return a[locale.language.languageCode?.identifier ?? "en"] ?? a["en"]!}
 private var cards:[Card]{(try? JSONDecoder().decode([Card].self,from:saved)) ?? []}
 private var day:String {""}
 private var key:Curve25519.Signing.PrivateKey?{try? .init(rawRepresentation:identity)}
 private var mine:Card? {guard let key else{return nil};let best=slips.compactMap { slip in Sealeb456.total(slip,answers:answers).map{($0,slip)} }.max{$0.0<$1.0}
 guard let best else{return nil};return Card(id:Sealeb456.owner(key.publicKey.rawRepresentation),points:["★":best.0],day:nil,slip:best.1,signed:true)}
 private var shareText:String? {guard let key,let mine else{return nil};return try? Sealeb456.pack(mine,key:key)}
 private func accept(){
  let raw=entry.trimmingCharacters(in:.whitespacesAndNewlines)
  if let legacy=Sealeb456.earlier(raw,allowed:Set(points.keys)) {
   saved=(try? JSONEncoder().encode(Sealeb456.retaining(legacy,in:cards))) ?? saved;invalid=false;entry="";return
  }
  guard let item=try? Sealeb456.unpack(raw),item.id != mine?.id,item.id != key.map({Sealeb456.owner($0.publicKey.rawRepresentation)}),!item.points.isEmpty,item.points.keys.allSatisfy({points[$0] != nil}),item.points.values.allSatisfy({(0...1000000000).contains($0)}) ,let score=Sealeb456.total(item.slip,answers:answers),item.points==["★":score] else{invalid=true;return}
  var next=item
  if let old=cards.first(where:{$0.id==item.id && $0.signed==true}) {
   if (old.points["★"] ?? 0) > (item.points["★"] ?? 0) {next=old}
  }
  saved=(try? JSONEncoder().encode(Sealeb456.retaining(next,in:cards))) ?? saved;invalid=false;entry=""
 }
 var body:some View {VStack(alignment:.leading,spacing:12){
  Label(words[0],systemImage:"person.2").font(.headline)
  ForEach(points.keys.sorted(),id:\.self){category in
   Text(category).font(.caption.bold())
   let entries=([mine].compactMap{$0}+cards.filter{$0.signed==true}).filter{card in card.points[category] != nil && (category != "☀︎" || card.day==day)}
   ForEach(entries.sorted{let a=$0.points[category] ?? 0,b=$1.points[category] ?? 0;return a==b ? $0.id<$1.id:a>b}.prefix(10)){card in
    HStack{Text(card.id==mine?.id ? words[4]:String(card.id.prefix(8)));Spacer();Text(String(card.points[category] ?? 0)).monospacedDigit()}
   }
  }
  if let shareText {ShareLink(item:shareText){Label(words[1],systemImage:"square.and.arrow.up")};Text(captions[3]).font(.caption).foregroundStyle(.secondary)}
  else {Text(captions[2]).font(.caption).foregroundStyle(.secondary)}
  if cards.contains(where:{$0.signed != true}){DisclosureGroup(captions[1]){ForEach(cards.filter{$0.signed != true}){card in Text(String(card.id.prefix(8))+" · "+card.points.keys.sorted().map{$0+" "+String(card.points[$0] ?? 0)}.joined(separator:"  "))}}}
  TextField(words[2],text:$entry).textFieldStyle(.roundedBorder).autocorrectionDisabled().textInputAutocapitalization(.never)
  Button(words[3]){accept()}.disabled(entry.isEmpty)
  if invalid{Text(words[5]).foregroundStyle(.secondary).font(.caption)}
 }.onAppear{if key==nil{identity=Curve25519.Signing.PrivateKey().rawRepresentation}}}
}

private struct Duel14x4:View {
 let ids:[String];let play:([String])->Void
 @Environment(\.locale) private var locale
 @State private var code="Betaorda-"+String(UUID().uuidString.prefix(8))
 private var words:[String] {let all:[String:[String]]=["ar":["رمز التحدي","العب هذا التحدي","شارك التحدي"],"zh":["挑戰代碼","開始這場挑戰","分享挑戰"],"en":["Challenge code","Play this challenge","Share challenge"],"de":["Duellcode","Dieses Duell spielen","Duell teilen"],"es":["Código de duelo","Jugar este duelo","Compartir duelo"],"fr":["Code du défi","Jouer ce défi","Partager le défi"],"pt":["Código do duelo","Jogar este duelo","Compartilhar duelo"],"it":["Codice sfida","Gioca la sfida","Condividi sfida"],"ro":["Codul duelului","Joacă acest duel","Distribuie duelul"],"ru":["Код дуэли","Начать дуэль","Поделиться дуэлью"],"hu":["Kihíváskód","Kihívás indítása","Kihívás megosztása"]];return all[locale.language.languageCode?.identifier ?? "en"] ?? all["en"]!}
 private var seed:String?{let s=code.trimmingCharacters(in:.whitespacesAndNewlines);guard s.hasPrefix("Betaorda-"),s.count=="Betaorda-".count+8,s.suffix(8).allSatisfy({$0.isHexDigit}) else{return nil};return s.uppercased()}
 private func order(_ id:String,_ seed:String)->UInt64 {var n:UInt64=14695981039346656037;for b in (seed+"|"+id).utf8{n=(n ^ UInt64(b)) &* 1099511628211};return n}
 var body:some View {VStack(alignment:.leading,spacing:14){
  TextField(words[0],text:$code).textFieldStyle(.roundedBorder).autocorrectionDisabled().textInputAutocapitalization(.never)
  ShareLink(item:code.trimmingCharacters(in:.whitespacesAndNewlines)){Label(words[2],systemImage:"square.and.arrow.up")}.disabled(seed==nil)
  Button(words[1]){guard let seed else{return};let sorted=Set(ids).sorted{let a=order($0,seed),b=order($1,seed);return a==b ? $0<$1:a<b};play(Array(sorted.prefix(10)))}.buttonStyle(.borderedProminent).disabled(seed==nil || Set(ids).count<10)
 }}
}

#if DEBUG
var storeSlide: Int? {
    let info = ProcessInfo.processInfo
    guard info.arguments.contains("-AppStoreScreenshots") || info.environment["APPSTORE_SCREENSHOTS"] == "1" else { return nil }
    if let index = info.arguments.firstIndex(of: "-AppStoreScreenshotScreen"), index+1 < info.arguments.count {
        return Int(info.arguments[index+1])
    }
    return Int(info.environment["APPSTORE_SCREENSHOT_SCREEN"] ?? "0")
}
#endif
