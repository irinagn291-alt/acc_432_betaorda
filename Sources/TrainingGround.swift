import SwiftUI

struct TrainingGround: View {
    @ObservedObject var quiz:tZ
    @AppStorage("passingSeason",store:rBox()) private var saved = Data()
    @State private var playing = false
    private var season:PassingSeason { (try? JSONDecoder().decode(PassingSeason.self,from:saved)) ?? PassingSeason() }
    private let kits = ["soccerball","arrow.left.and.right","point.3.connected.trianglepath.dotted","shield.lefthalf.filled","flag.checkered","trophy.fill"]
    private func edit(_ body:(inout PassingSeason)->Void) {
        var copy = season; body(&copy)
        if let data = try? JSONEncoder().encode(copy) { saved = data }
    }
    @State private var expanded: Int? = 0
    var body:some View {
#if DEBUG
        if storeSlide == 1 { pitch } else if storeSlide == 5 { trophies } else { chapters }
#else
        chapters
#endif
    }
    private var chapters:some View {
        ScrollView {
            VStack(alignment:.leading,spacing:14) {
                Text(rT("training")).textCase(.uppercase).font(.custom("AvenirNextCondensed-HeavyItalic",size:47,relativeTo:.largeTitle))
                HStack {
                    Button { playing=true } label:{Text(rT("playDrill")+" \(season.level+1)");Image(systemName:"play.fill")}.buttonStyle(MatchAction()).accessibilityIdentifier("resume-drill")
                    Spacer()
                    NavigationLink { trophies } label:{ Image(systemName:"trophy.fill").padding(12).overlay{Circle().stroke(stadiumOrange)} }.accessibilityLabel(rT("trophyRoom")).accessibilityIdentifier("football-awards")
                }
                ForEach(0..<6) { chapter in
                    Button {expanded = expanded==chapter ? nil:chapter} label:{
                        HStack {Text(String(format:"%02d",chapter+1)).font(.caption.monospaced());Text(rT("phase\(chapter)")).font(.custom("AvenirNextCondensed-HeavyItalic",size:26,relativeTo:.title2))
                            Spacer();Text("\(season.best.keys.filter{$0/12==chapter}.count)/12").font(.caption.monospaced())
                            Image(systemName:expanded==chapter ? "minus":"plus")
                        }.padding(.vertical,9).overlay(alignment:.top){Rectangle().fill(stadiumOrange).frame(height:1)}
                    }.buttonStyle(.plain)
                    if expanded==chapter {
                        LazyVGrid(columns:[GridItem(.adaptive(minimum:63))]) {
                            ForEach(chapter*12..<(chapter+1)*12,id:\.self) { i in
                                Button { if i != season.level { edit{$0.start(i)} }; playing=true } label:{
                                    VStack {Text(String(format:"%02d",i+1)).font(.title2.bold().monospacedDigit())
                                        Text(season.best[i].map{"✓ \($0)"} ?? (rT("passTarget")+" \(PassingDrill(i).par)")).font(.caption2)
                                    }.frame(maxWidth:.infinity,minHeight:52).background(i==season.level ? stadiumOrange:stadiumCream,in:MatchCut()).foregroundStyle(stadiumBlack)
                                }.buttonStyle(.plain).accessibilityLabel(rT("drill")+" \(i+1)")
                            }
                        }
                    }
                }
            }.padding(20).frame(maxWidth:760)
        }.frame(maxWidth:.infinity).background(stadiumBlack).foregroundStyle(stadiumCream)
        .navigationTitle(rT("training")).navigationBarTitleDisplayMode(.inline).toolbarColorScheme(.dark,for:.navigationBar)
        .navigationDestination(isPresented:$playing) { pitch }
    }
    private var trophies:some View {
        ScrollView {VStack(alignment:.leading,spacing:12){
            Image(systemName:"trophy.fill").font(.system(size:62)).foregroundStyle(stadiumOrange)
            Text(rT("trophyRoom")).textCase(.uppercase).font(.custom("AvenirNextCondensed-HeavyItalic",size:42,relativeTo:.largeTitle))
            medal("firstGoal",season.best.count,1);medal("playmaker",season.atPar,12)
            medal("wholePitch",Set(season.best.keys.map{$0/12}).count,6);medal("tacticsMaster",season.best.count,72)
            medal("quizAce",quiz.state.best,1200);medal("matchWeek",quiz.state.daily.count,7)
        }.padding(20).frame(maxWidth:650)}.frame(maxWidth:.infinity).background(stadiumBlack).foregroundStyle(stadiumCream)
        .navigationTitle(rT("trophyRoom")).navigationBarTitleDisplayMode(.inline).toolbarColorScheme(.dark,for:.navigationBar)
    }
    private func medal(_ key:String,_ value:Int,_ target:Int)->some View {
        HStack {Image(systemName:value >= target ? "star.fill":"star").foregroundStyle(stadiumOrange);Text(rT(key)).font(.headline);Spacer();Text(verbatim:"\(min(value,target)) / \(target)").font(.caption.monospacedDigit())}
          .padding(.vertical,10).overlay(alignment:.top){Rectangle().fill(stadiumOrange.opacity(0.55)).frame(height:1)}
    }
    private var pitch:some View {
        let game=season, drill=game.drill, available=Set(drill.receivers(from:game.ball))
        return ScrollView {
            VStack(alignment:.leading,spacing:14) {
                HStack {Text(rT("phase\(game.level/12)")).textCase(.uppercase).font(.custom("AvenirNextCondensed-HeavyItalic",size:36,relativeTo:.title))
                    Spacer();VStack(alignment:.trailing){Text(rT("passTarget")+" \(drill.par)").font(.caption.monospaced());Text(String(format:"%02d",game.trail.count)).font(.custom("AvenirNextCondensed-HeavyItalic",size:36))} }
                LazyVGrid(columns:Array(repeating:GridItem(.flexible(),spacing:0),count:5),spacing:0) {
                    ForEach(0..<25) { i in
                        let isBall=i==game.ball, reachable=available.contains(i) && !game.complete
                        Button {edit{$0.pass(to:i)}} label:{
                            ZStack {
                                if drill.cells[i] != "." {
                                    if reachable {Circle().stroke(stadiumCream,style:StrokeStyle(lineWidth:2,dash:[4,3])).padding(2)}
                                    Circle().fill(isBall ? stadiumOrange:drill.cells[i]=="X" ? stadiumBlack:stadiumCream).padding(9)
                                    if isBall || drill.cells[i]=="G" || drill.cells[i]=="X" {
                                        Image(systemName:isBall ? "soccerball":"\(drill.cells[i]=="G" ? "flag.checkered":"xmark")").font(.headline.bold()).foregroundStyle(drill.cells[i]=="X" ? stadiumCream:stadiumBlack)
                                    } else {Text(String(format:"%02d",i+1)).font(.custom("AvenirNextCondensed-HeavyItalic",size:21)).foregroundStyle(stadiumBlack)}
                                }
                            }.aspectRatio(1,contentMode:.fit).frame(maxWidth:.infinity).contentShape(Rectangle())
                        }.buttonStyle(PitchMarkerStyle()).disabled(!reachable).accessibilityIdentifier("pitch-\(i)")
                        .accessibilityLabel(rT(isBall ? "ball":drill.cells[i]=="G" ? "finisher":drill.cells[i]=="X" ? "defender":"receiver")+" \(i/5+1), \(i%5+1)").accessibilityHidden(drill.cells[i]==".")
                    }
                }.background { PitchGrass(trail:[drill.start]+game.trail) }.environment(\.layoutDirection,.leftToRight).aspectRatio(1,contentMode:.fit)
                if game.complete {
                    Text(rT(game.trail.count==drill.par ? "perfectPass":"goalScored")).font(.custom("AvenirNextCondensed-Bold",size:24,relativeTo:.title2)).foregroundStyle(stadiumOrange)
                    if game.level+1<PassingDrill.pitches.count {Button(rT("nextDrill")){edit{$0.start(game.level+1)}}.buttonStyle(MatchAction())}
                } else { Text(rT("passRules")).font(.subheadline) }
                HStack {
                    Button(rT("undoPass")){edit{_=$0.trail.popLast()}}.disabled(game.trail.isEmpty || game.complete)
                    Button(rT("restartDrill")){edit{$0.start(game.level)}}
                }.buttonStyle(MatchAction(primary:false))
            }.padding(18).frame(maxWidth:530)
        }.frame(maxWidth:.infinity).background(stadiumBlack).foregroundStyle(stadiumCream)
        .navigationTitle(rT("drill")+" \(game.level+1)").navigationBarTitleDisplayMode(.inline).toolbarColorScheme(.dark,for:.navigationBar)
    }
}
private struct PitchMarkerStyle:ButtonStyle {
    func makeBody(configuration:Configuration)->some View { configuration.label.scaleEffect(configuration.isPressed ? 0.92:1) }
}
private struct PitchGrass:View {
    let trail:[Int]
    var body:some View {
        Canvas { ctx,size in
            let w=size.width,h=size.height,white=Color.white.opacity(0.6)
            for i in 0..<10 {
                ctx.fill(Path(CGRect(x:0,y:h*CGFloat(i)/10,width:w,height:h/10+1)),with:.color(i.isMultiple(of:2) ? Color(red:0.12,green:0.38,blue:0.22):Color(red:0.09,green:0.33,blue:0.17)))
            }
            let bounds=CGRect(origin:.zero,size:size).insetBy(dx:3,dy:3)
            ctx.stroke(Path(bounds),with:.color(white),lineWidth:2)
            var lines=Path();lines.move(to:CGPoint(x:0,y:h/2));lines.addLine(to:CGPoint(x:w,y:h/2))
            for y in [3.0,h*0.82] {lines.addRect(CGRect(x:w*0.23,y:y,width:w*0.54,height:h*0.17))}
            lines.addEllipse(in:CGRect(x:w*0.36,y:h*0.36,width:w*0.28,height:h*0.28))
            ctx.stroke(lines,with:.color(white),lineWidth:1.5)
            var route=Path()
            for (index,tile) in trail.enumerated() {
                let point=CGPoint(x:(CGFloat(tile%5)+0.5)*w/5,y:(CGFloat(tile/5)+0.5)*h/5)
                if index==0 { route.move(to:point) } else { route.addLine(to:point) }
            }
            ctx.stroke(route,with:.color(stadiumOrange),style:StrokeStyle(lineWidth:4,lineCap:.round,dash:[6,5]))
        }.accessibilityHidden(true)
    }
}
