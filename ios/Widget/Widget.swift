import SwiftUI
import WidgetKit
import ActivityKit
struct Entry: TimelineEntry {let date:Date}
struct Clock:TimelineProvider {
 func placeholder(in context:Context)->Entry {Entry(date:.now)}
 func getSnapshot(in context:Context,completion:@escaping(Entry)->Void){completion(Entry(date:.now))}
 func getTimeline(in context:Context,completion:@escaping(Timeline<Entry>)->Void){
  let now=Date()
  let start=Calendar.current.dateInterval(of:.hour,for:now)?.start ?? now
  let entries=[Entry(date:now)]+(1...24).map{Entry(date:start.addingTimeInterval(Double($0)*3600))}
  completion(Timeline(entries:entries,policy:.atEnd))
 }
}
struct Tile:View{
 let date:Date
 var content:some View{
  VStack(spacing:0){Pet(face:mood(date));Text(mood(date).uppercased()).font(.caption.monospaced()).foregroundStyle(.cyan)}
 }
 @ViewBuilder var body:some View{
  if #available(iOS 17.0,*){content.containerBackground(for:.widget){Color.black}}
  else{content.padding().frame(maxWidth:.infinity,maxHeight:.infinity).background(Color.black)}
 }
}
struct Companion:Widget{
 var body:some WidgetConfiguration{
  StaticConfiguration(kind:"PocketMood",provider:Clock()){entry in Tile(date:entry.date)}
   .configurationDisplayName("ECHOID").description("A companion for each hour.").supportedFamilies([.systemSmall])
 }
}
struct Focus:Widget{
 var body:some WidgetConfiguration{
  ActivityConfiguration(for:Orbit.self){c in
   HStack{Pet(face:c.state.face).frame(width:70,height:70);Text("Focus orbit");Spacer()
    if c.isStale {Text("Complete")}else{Text(timerInterval:Date.distantPast...c.attributes.until,countsDown:true).monospacedDigit().frame(width:70)}
   }.padding().activityBackgroundTint(.black).foregroundColor(.white)
  } dynamicIsland:{c in
   DynamicIsland{
    DynamicIslandExpandedRegion(.leading){Pet(face:c.state.face).frame(width:60,height:60)}
    DynamicIslandExpandedRegion(.trailing){Text(timerInterval:Date.distantPast...c.attributes.until,countsDown:true).frame(width:75)}
    DynamicIslandExpandedRegion(.bottom){Text(c.isStale ? "Orbit complete":"ECHOID • Focus orbit").foregroundColor(.cyan)}
   } compactLeading:{Pet(face:c.state.face).frame(width:25,height:25)}
   compactTrailing:{Text(timerInterval:Date.distantPast...c.attributes.until,countsDown:true).frame(width:47).font(.caption.monospacedDigit())}
   minimal:{Pet(face:c.state.face)}
  }
 }
}
@main struct BundleOfPets:WidgetBundle{
 var body:some Widget {Companion(); Focus()}
}
