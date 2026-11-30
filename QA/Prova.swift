import XCTest

final class qVerde:XCTestCase {
 let app=XCUIApplication()
 func shot(_ title:String){let a=XCTAttachment(screenshot:app.screenshot());a.name=title;a.lifetime = .keepAlways;add(a)}
 func launch(_ language:String="en") {app.launchArguments=["-AppleLanguages","(\(language))","-AppleLocale",language=="pt-BR" ? "pt_BR":language];app.launch()}
 func hit(_ id:String) {let b=app.buttons[id];if !b.waitForExistence(timeout:5) {for _ in 0..<4 {app.swipeUp();if b.exists{break}}};XCTAssertTrue(b.exists,id);for _ in 0..<4 {if b.isHittable{break};if !b.frame.isEmpty && b.frame.midY<app.frame.minY+110 {app.swipeDown()}else {app.swipeUp()}};b.tap()}

 func ten() {for _ in 0..<10 {hit("answer-0");hit("next")};XCTAssertTrue(app.otherElements["result"].waitForExistence(timeout:5) || app.staticTexts["Round complete"].exists)}
 func test01RulesAndContent() throws {
  let b=Bundle(for:qVerde.self)
  let u=try XCTUnwrap(b.url(forResource:"Perguntas",withExtension:"json"));let q=try JSONDecoder().decode([rV].self,from:Data(contentsOf:u));XCTAssertEqual(q.count,48);XCTAssertEqual(Set(q.map(\.id)).count,48)
  for cat in rCats {XCTAssertGreaterThanOrEqual(q.filter{$0.cat==cat}.count,10)}
  for x in q {for l in rLangs {XCTAssertFalse(x.ask(l).isEmpty);XCTAssertEqual(x.choices(l).count,4);XCTAssertEqual(Set(x.choices(l)).count,4);XCTAssertTrue(x.choices(l).indices.contains(x.answer))}}
  var round=rRun(cat:"clubs",questions:Array(q.prefix(10)));let now=Date();round.deadline=now.addingTimeInterval(12)
  round.answer(round.items[0].q.answer,now:now);XCTAssertEqual(round.score,124);round.answer(3,now:now);XCTAssertEqual(round.score,124)
  round.advance(now:now);round.deadline=now.addingTimeInterval(-1);round.answer(round.items[1].q.answer,now:now);XCTAssertNil(round.items[1].chosen);XCTAssertEqual(round.score,124)
  let data=try JSONEncoder().encode(round);let restored=try JSONDecoder().decode(rRun.self,from:data);XCTAssertEqual(restored,round)
  var state=rState();state.record(round);state.record(round);XCTAssertEqual(state.history.count,1)
  state.daily=[rDay(),rDay(Calendar.current.date(byAdding:.day,value:-1,to:Date())!)];XCTAssertEqual(state.streak,2)
  var perfect=rRun(cat:"clubs",questions:Array(q.filter{$0.cat=="clubs"}.prefix(10)))
  for i in 0..<10 {perfect.deadline=now.addingTimeInterval(20);perfect.answer(perfect.items[i].q.answer,now:now);if i<9 {perfect.advance(now:now)}}
  XCTAssertTrue(perfect.complete);XCTAssertEqual(perfect.score,1400);XCTAssertEqual(perfect.hits,10)
  var cup=rState();cup.record(perfect);XCTAssertEqual(cup.season,1400);cup.record(perfect);XCTAssertEqual(cup.history.count,1)
  for _ in 0..<305 {var low=perfect;low.id=UUID().uuidString;for i in low.items.indices {low.items[i].chosen=nil};cup.record(low)}
  XCTAssertEqual(cup.history.count,300);XCTAssertEqual(cup.best,1400);XCTAssertEqual(cup.season,1400)
  cup.daily=[rDay(Calendar.current.date(byAdding:.day,value:-3,to:Date())!)];XCTAssertEqual(cup.streak,0)
  let wire=rWire(ids:perfect.items.map{$0.q.id},scores:["local":1400]);let copy=try JSONDecoder().decode(rWire.self,from:JSONEncoder().encode(wire));XCTAssertEqual(copy.ids.count,10);XCTAssertEqual(copy.scores["local"],1400)
  XCTAssertEqual(rMonth(Date(timeIntervalSince1970:rEpoch)),"0");XCTAssertEqual(rMonth(Date(timeIntervalSince1970:rEpoch-1)),"-1");XCTAssertEqual(rMonth(Date(timeIntervalSince1970:rEpoch+rCycle)),"1")
  let peek=rPeek(streak:3,season:1400,best:1400,friends:0,locale:"en",period:rMonth(),day:rDay())
  XCTAssertEqual(peek.at(Date()).streak,3);XCTAssertEqual(peek.at(Calendar.current.date(byAdding:.day,value:3,to:Date())!).streak,0)
  XCTAssertEqual(peek.at(rPeriod().addingTimeInterval(rCycle)).season,0)
  let packURL=try XCTUnwrap(b.url(forResource:"Pacotes",withExtension:"json"));let packs=try JSONDecoder().decode([rPack].self,from:Data(contentsOf:packURL));XCTAssertEqual(packs.count,2)
  for pack in packs {XCTAssertEqual(Set(pack.ids).count,10);XCTAssertTrue(pack.ids.allSatisfy{id in q.contains{$0.id==id}});XCTAssertEqual(Set(pack.name.keys),Set(rLangs))}
  let v=try XCTUnwrap(b.url(forResource:"Palavras",withExtension:"json"));let words=try JSONDecoder().decode([String:[String:String]].self,from:Data(contentsOf:v));for l in rLangs {XCTAssertEqual(Set(words[l]!.keys),Set(words["en"]!.keys));XCTAssertTrue(words[l]!.values.allSatisfy{!$0.isEmpty})}
 }
 func test02FullProductFlow() throws {
  continueAfterFailure=false;launch();XCTAssertTrue(app.staticTexts["Know the game."].waitForExistence(timeout:10));shot("01-home-en")
  hit("cat-clubs");XCTAssertTrue(app.staticTexts["question-text"].waitForExistence(timeout:10));shot("02-round")
  hit("answer-0");shot("03-answer-review");hit("next");hit("round-leave");app.terminate();launch();hit("resume")
  XCTAssertTrue(app.staticTexts["question-text"].exists);let timeout=app.buttons["next"];XCTAssertTrue(timeout.waitForExistence(timeout:24));shot("04-expired-timer");hit("next")
  for _ in 2..<10 {hit("answer-0");hit("next")}
  XCTAssertTrue(app.staticTexts["Round complete"].waitForExistence(timeout:5));shot("05-results");hit("result-done")
  hit("daily-start");hit("answer-0");hit("next");shot("06-daily-result");hit("result-done")
  hit("event-start");shot("06b-classics-pack");ten();hit("result-done")
  app.buttons["nav-ranking"].tap();shot("07-standings");app.swipeUp();XCTAssertTrue(app.staticTexts["On this device"].exists)
  app.buttons["nav-duels"].tap();shot("08-duels");hit("local-start");ten();hit("handoff");ten();shot("09-local-duel-result");hit("result-done")
  app.buttons["nav-settings"].tap();shot("10-settings")
  hit("Football at a glance");XCTAssertTrue(app.descendants(matching:.any)["widget-preview"].waitForExistence(timeout:5));shot("11-widget-small");app.segmentedControls.buttons["M"].tap();shot("12-widget-medium");app.segmentedControls.buttons["L"].tap();shot("13-widget-large");app.segmentedControls.buttons.element(boundBy:3).tap();shot("14-widget-lock")
 }
 func test03SixLanguages() throws {
  let b=Bundle(for:qVerde.self);let u=try XCTUnwrap(b.url(forResource:"Palavras",withExtension:"json"));let words=try JSONDecoder().decode([String:[String:String]].self,from:Data(contentsOf:u))
  for l in rLangs {launch(l);XCTAssertTrue(app.staticTexts[words[l]!["headline"]!].waitForExistence(timeout:10),l);shot("locale-"+l);if l=="en",app.frame.width>700 {XCUIDevice.shared.orientation = .landscapeLeft;shot("tablet-landscape");XCUIDevice.shared.orientation = .portrait};app.terminate()}
 }
 func test04NotificationDenial() {
  launch();app.buttons["nav-settings"].tap();hit("notifications")
  let deny=app.alerts.buttons["Don’t Allow"];let deny2=app.alerts.buttons["Don't Allow"]
  if deny.waitForExistence(timeout:5){deny.tap()}else if deny2.exists {deny2.tap()}else {let system=XCUIApplication(bundleIdentifier:"com.apple.springboard");let a=system.alerts.buttons["Don’t Allow"];let b=system.alerts.buttons["Don't Allow"];if a.exists{a.tap()}else if b.exists{b.tap()}}
  XCTAssertTrue(app.staticTexts["Notifications are off in system settings. Everything else works offline."].waitForExistence(timeout:10));shot("14-notification-denied")
 }
}

extension qVerde {
 func testPassingCampaignAndTrophies() {
  continueAfterFailure=false
  launch("en")
  shot("Betaorda-Menu")
  app.buttons["training-ground"].tap()
  shot("Betaorda-Training")
  app.buttons["resume-drill"].tap()
  shot("Betaorda-Playing")
  app.buttons["pitch-6"].tap()
  app.terminate();launch("en")
  app.buttons["training-ground"].tap()
  app.buttons["resume-drill"].tap()
  app.buttons["pitch-7"].tap()
  XCTAssertTrue(app.staticTexts["Goal in the fewest passes"].exists)
  shot("Betaorda-Goal")
  app.buttons["Next drill"].tap()
  XCTAssertTrue(app.navigationBars["Drill 2"].exists)
  app.navigationBars.buttons.element(boundBy:0).tap()
  app.buttons["football-awards"].tap()
  XCTAssertTrue(app.staticTexts["1 / 12"].exists)
  shot("Betaorda-Trophies")
 }
}

extension qVerde {
 func testRedesignedNavigationAndQuiz() {
  continueAfterFailure=false
  launch("en")
  app.buttons["nav-duels"].tap()
  XCTAssertTrue(app.buttons["local-start"].waitForExistence(timeout:5))
  app.buttons["nav-ranking"].tap()
  XCTAssertTrue(app.staticTexts["On this device"].exists)
  app.buttons["nav-settings"].tap()
  XCTAssertTrue(app.buttons["notifications"].exists)
  app.buttons["nav-home"].tap()
  hit("cat-clubs")
  XCTAssertTrue(app.staticTexts["question-text"].waitForExistence(timeout:5))
  shot("Betaorda-Quiz")
  hit("answer-0"); hit("next")
  XCTAssertTrue(app.staticTexts["question-text"].exists)
 }
}

extension qVerde {
 func testChangingLanguagePersistsAndMirrorsNavigation() {
  continueAfterFailure = false
  launch("en")
  func selectLanguage(_ name: String) {
   app.buttons["nav-settings"].tap()
   let picker = app.descendants(matching: .any).matching(identifier: "language").firstMatch
   XCTAssertTrue(picker.waitForExistence(timeout: 5))
   picker.tap()
   let choice = app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", name)).firstMatch
   XCTAssertTrue(choice.waitForExistence(timeout: 5))
   choice.tap()
  }
  for (name, headline, rtl) in [("العربية", "اختبر معرفتك بالكرة.", true), ("繁體中文", "考考你的足球知識。", false)] {
   selectLanguage(name)
   app.terminate()
   launch("en")
   XCTAssertTrue(app.staticTexts[headline].waitForExistence(timeout: 8))
   XCTAssertEqual(app.buttons["nav-home"].frame.midX > app.buttons["nav-settings"].frame.midX, rtl)
  }
  selectLanguage("English")
 }
}
