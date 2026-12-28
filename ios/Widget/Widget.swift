import SwiftUI
import WidgetKit
import ActivityKit

struct Entry: TimelineEntry {
 let date:Date
 let pose:String
}
struct Clock:TimelineProvider {
 func placeholder(in context:Context)->Entry { Entry(date:Date(),pose:"happy") }
 func getSnapshot(in context:Context,completion:@escaping(Entry)->Void){
  let now=Date()
  completion(Entry(date:now,pose:mood(now)))
 }
 func poses(_ date:Date)->[String] {
  let hour=Calendar.current.component(.hour,from:date)
  let base=mood(date)
  switch hour {
  case 5..<9: return [base,"coffee","book","warm","coffee"]
  case 9..<12: return [base,"code","curious","book","code","happy"]
  case 12..<15: return [base,"coffee","nap","calm","book"]
  case 15..<18: return [base,"dance","game","playful","planet","code"]
  case 18..<23: return [base,"scope","planet","dance","warm","game"]
  default: return ["sleep","nap","sleep","scope","calm","nap"]
  }
 }
 func getTimeline(in context:Context,completion:@escaping(Timeline<Entry>)->Void){
  let now=Date()
  var entries=[Entry]()
  for i in 0..<96 {
   let date=now.addingTimeInterval(Double(i)*900)
   let choices=poses(date).filter{$0 != entries.last?.pose}
   entries.append(Entry(date:date,pose:choices.randomElement() ?? mood(date)))
  }
  completion(Timeline(entries:entries,policy:.after(now.addingTimeInterval(6*3600))))
 }
}
struct Tile:View {
 let pose:String
 var body:some View {
  Pet(face:pose)
   .padding(3)
   .frame(maxWidth:.infinity,maxHeight:.infinity)
   .contentShape(Rectangle())
   .widgetURL(URL(string:"echoid-pocket://open"))
   .containerBackground(for:.widget){
    ZStack {
     RadialGradient(colors:[Color(red:0.11,green:0.29,blue:0.39),Color(red:0.025,green:0.05,blue:0.095),Color.black],center:.center,startRadius:2,endRadius:115)
     Canvas { ctx,size in
      for n in 1...43 {
       let x=CGFloat((n*43)%101)/101
       let y=CGFloat((n*n*17)%103)/103
       let d:CGFloat=n%8 == 0 ? 2:1
       let rect=CGRect(x:x*size.width,y:y*size.height,width:d,height:d)
       ctx.fill(Path(ellipseIn:rect),with:.color(.white.opacity(n%8 == 0 ? 0.72:0.32)))
      }
     }
    }
   }
 }
}
struct Companion:Widget {
 var body:some WidgetConfiguration {
  StaticConfiguration(kind:"PocketMood",provider:Clock()){entry in Tile(pose:entry.pose)}
   .configurationDisplayName("ECHOID")
   .description("A little black hole with a life of its own.")
   .supportedFamilies([.systemSmall])
   .contentMarginsDisabled()
 }
}
struct Focus:Widget {
 var body:some WidgetConfiguration {
  ActivityConfiguration(for:Orbit.self){ c in
   HStack(spacing:8){
    Pet(face:c.state.pose).frame(width:78,height:78)
    VStack(alignment:.leading,spacing:6){
     Text("ECHOID   /   "+c.state.face.uppercased()).font(.caption2.monospaced()).foregroundStyle(.cyan)
     Text(c.state.thought).font(.subheadline).lineLimit(2).minimumScaleFactor(0.8)
     OrbitControls()
    }.frame(maxWidth:.infinity,alignment:.leading)
   }.padding(12).activityBackgroundTint(Color(red:0.025,green:0.04,blue:0.065)).foregroundColor(.white)
  } dynamicIsland:{c in
   DynamicIsland {
    DynamicIslandExpandedRegion(.leading){Pet(face:c.state.pose).frame(width:55,height:55)}
    DynamicIslandExpandedRegion(.trailing){Text(c.state.glyph).font(.title3.monospaced()).foregroundStyle(.cyan)}
    DynamicIslandExpandedRegion(.bottom){
     VStack(spacing:5){
      Text(c.state.thought).font(.subheadline).lineLimit(2).multilineTextAlignment(.center)
      OrbitControls()
     }
    }
   } compactLeading:{Pet(face:c.state.pose).frame(width:26,height:26)}
   compactTrailing:{Text(c.state.glyph).font(.caption.monospaced()).foregroundStyle(.cyan)}
   minimal:{Pet(face:c.state.face).frame(width:24,height:24)}
   .keylineTint(.orange)
  }
 }
}
@main struct BundleOfPets:WidgetBundle{
 var body:some Widget {Companion(); Focus()}
}
