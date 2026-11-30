import SwiftUI
import WidgetKit

struct eTick:TimelineEntry {var date:Date;var peek:rPeek;var question:rV?}
struct eFeed:TimelineProvider {
 func placeholder(in context:Context)->eTick {entry(.now)}
 func getSnapshot(in context:Context,completion:@escaping(eTick)->Void){completion(entry(.now))}
 func getTimeline(in context:Context,completion:@escaping(Timeline<eTick>)->Void){var rows=[entry(.now)];let c=Calendar.current;let midnight=c.startOfDay(for:.now);for i in 1...3 {if let d=c.date(byAdding:.day,value:i,to:midnight){rows.append(entry(d))}};completion(Timeline(entries:rows,policy:.atEnd))}
 func entry(_ d:Date)->eTick {let p=rBox().data(forKey:"peek").flatMap{try? JSONDecoder().decode(rPeek.self,from:$0)} ?? rPeek(streak:0,season:0,best:0,friends:0,locale:rLocale());return eTick(date:d,peek:p.at(d),question:rDaily(d))}
}
struct eView:View {
 @Environment(\.widgetFamily) var systemFamily
 var entry:eTick
 var preview:WidgetFamily?=nil
 var family:WidgetFamily {preview ?? systemFamily}
 let ink=Color(red:0.08,green:0.07,blue:0.065)
 let sun=Color(red:1,green:0.58,blue:0.07)
 func t(_ k:String)->String{rT(k,entry.peek.locale)}
 var body:some View {
  Group {switch family {
  case .accessoryInline:Text("⚽ "+t(entry.peek.day==rDay(entry.date) ? "answered":"ready"))
  case .accessoryCircular:ZStack{AccessoryWidgetBackground();VStack(spacing:2){Image(systemName:"soccerball");Text("?").font(.headline)}}
  case .accessoryRectangular:VStack(alignment:.leading){Label(t("daily"),systemImage:"soccerball").font(.headline);Text(t(entry.peek.day==rDay(entry.date) ? "answered":"ready")).font(.caption)}
  case .systemSmall:VStack(alignment:.leading,spacing:10){HStack{Image(systemName:"soccerball").foregroundStyle(sun);Spacer();Text("BR").font(.caption2.bold())};Text(t("daily")).font(.caption.bold()).foregroundStyle(sun);Text(entry.question?.ask(entry.peek.locale) ?? t(entry.peek.day==rDay(entry.date) ? "answered":"ready")).font(.system(.subheadline,design:.rounded).bold()).lineLimit(5);Spacer(minLength:0)}
  case .systemMedium:HStack(spacing:20){VStack(alignment:.leading,spacing:8){Label(t("season"),systemImage:"trophy.fill").font(.subheadline.bold());Text("\(entry.peek.season)").font(.system(size:34,weight:.black,design:.rounded)).foregroundStyle(sun);Text(t("points")).font(.caption)}.frame(maxWidth:.infinity,alignment:.leading);Divider().overlay(.white.opacity(0.3));VStack(alignment:.leading,spacing:8){Image(systemName:"flame.fill").font(.title2).foregroundStyle(sun);Text("\(entry.peek.streak)").font(.title.bold());Text(t("streak")).font(.caption)}}
  default:VStack(alignment:.leading,spacing:15){Label("Betaorda",systemImage:"soccerball").font(.headline).foregroundStyle(sun);Text(t("daily")).font(.caption);Text(entry.question?.ask(entry.peek.locale) ?? "").font(.headline).lineLimit(3);HStack{Text(t("streak")+": \(entry.peek.streak)");Spacer();Text("\(entry.peek.season) "+t("points"))}.font(.caption);Divider().overlay(.white.opacity(0.3));LazyVGrid(columns:[GridItem(.flexible()),GridItem(.flexible())],alignment:.leading,spacing:10){ForEach(rCats,id:\.self){k in Link(destination:URL(string:"\(rU)://category/\(k)")!){Label(t(k),systemImage:"circle.fill").font(.caption.bold())}}};Link(destination:URL(string:"\(rU)://duels")!){Label(t("friendLeague"),systemImage:"person.2.fill").font(.subheadline.bold())};Link(destination:URL(string:"\(rU)://events")!){Label(t("events"),systemImage:"sparkles").font(.caption).foregroundStyle(sun)};Spacer(minLength:0)}
  }}.containerBackground(for:.widget){if family == .systemSmall || family == .systemMedium || family == .systemLarge {ink}}
  .foregroundStyle(family == .systemSmall || family == .systemMedium || family == .systemLarge ? Color.white:Color.primary)
  .environment(\.layoutDirection,entry.peek.locale == "ar" ? .rightToLeft : .leftToRight)
  .widgetURL(URL(string:"\(rU)://\(family == .systemMedium ? "rank":"daily")"))
 }
}
#if FOOTBALL_WIDGET
@main struct eUnit:Widget {
 var body:some WidgetConfiguration {StaticConfiguration(kind:"FutebolDia",provider:eFeed()){eView(entry:$0)}.configurationDisplayName(rT("widgetTitle")).description(rT("widgetInfo")).supportedFamilies([.systemSmall,.systemMedium,.systemLarge,.accessoryInline,.accessoryCircular,.accessoryRectangular])}
}
#else
struct gGallery:View {
 @State private var family=WidgetFamily.systemSmall
 var body:some View {ScrollView {VStack(spacing:24){Picker(rT("widgetTitle"),selection:$family){Text(rT("widgetSmall")).tag(WidgetFamily.systemSmall);Text(rT("widgetMedium")).tag(WidgetFamily.systemMedium);Text(rT("widgetLarge")).tag(WidgetFamily.systemLarge);Image(systemName:"lock.fill").tag(WidgetFamily.accessoryRectangular)}.pickerStyle(.segmented)
  eView(entry:eFeed().entry(.now),preview:family).environment(\.colorScheme,.dark).padding(18).frame(width:family == .systemSmall ? 170:330,height:family == .systemLarge ? 355:(family == .accessoryRectangular ? 90:170)).background(Color(red:0.08,green:0.07,blue:0.065),in:RoundedRectangle(cornerRadius:25)).clipped().accessibilityElement(children:.contain).accessibilityIdentifier("widget-preview")
  Text(rT("widgetInfo")).font(.subheadline);Text(rT("calendarNote")).font(.caption).foregroundStyle(.secondary)
 }.padding(22)}}
}
#endif
