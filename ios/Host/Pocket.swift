import SwiftUI
import ActivityKit
@main struct Pocket:App {
 var body:some Scene {WindowGroup{Home().preferredColorScheme(.dark)}}
}
struct Home:View {
 @Environment(\.scenePhase) var phase
 @Environment(\.accessibilityReduceMotion) var reduced
 @State private var moment=Life.make()
 @State private var live=false
 @State private var busy=false
 @State private var error=""
 @State private var bob=false
 func sync() {
  let a=Life.current
  live=a != nil
  if let a {moment=a.content.state}
 }
 func toggle() async {
  busy=true;defer{busy=false;sync()};error=""
  if live {
   for a in Activity<Orbit>.activities {await a.end(nil,dismissalPolicy:.immediate)}
   moment=Life.make();return
  }
  guard ActivityAuthorizationInfo().areActivitiesEnabled else {error="Enable Live Activities in Settings.";return}
  do{
   _ = try Activity<Orbit>.request(attributes:Orbit(),content:ActivityContent(state:moment,staleDate:nil),pushType:nil)
  } catch let problem {error=problem.localizedDescription}
 }
 func choose(_ mode:String){
  Task{
   if live {await Life.change(mode);sync()}
   else {moment=Life.make(mode,previous:moment.thought)}
  }
 }
 var body:some View {
  ZStack{
   RadialGradient(colors:[Color(red:0.06,green:0.22,blue:0.3),.black],center:UnitPoint(x:0.5,y:0.37),startRadius:0,endRadius:310).ignoresSafeArea()
   ScrollView{
    VStack(spacing:23){
     Text("E C H O I D").font(.headline).tracking(4)
     Text(live ? "●  IN ORBIT":"PREVIEW").font(.caption.monospaced()).foregroundStyle(live ? Color.cyan:Color.gray)
     Button { choose("play") } label: {
      Pet(face:moment.pose).frame(width:216,height:216).offset(y:bob && !reduced ? -8:0)
     }.buttonStyle(.plain)
     Text(moment.face.uppercased()+"    "+moment.glyph).foregroundStyle(.cyan).font(.callout.monospaced())
     Text(moment.thought).font(.title3).multilineTextAlignment(.center).frame(minHeight:58)
     HStack{
      Button("Play"){choose("play")}
      Button("Rest"){choose("rest")}
      Button("Shuffle"){choose("auto")}
     }.buttonStyle(.bordered).tint(.cyan)
     Button(live ? "End orbit":"Start orbit"){Task{await toggle()}}
      .buttonStyle(.borderedProminent).tint(.orange).foregroundStyle(.black).disabled(busy)
     Link("Open ECHOID chat",destination:URL(string:"https://echoid-o9k6.onrender.com/")!).foregroundStyle(.cyan)
     if !error.isEmpty {Text(error).foregroundStyle(.orange)}
    }.frame(maxWidth:.infinity).padding(24)
   }
  }
  .onOpenURL { _ in sync() }
  .onAppear{sync();if !reduced {withAnimation(.easeInOut(duration:2).repeatForever(autoreverses:true)){bob=true}}}
  .task(id:phase){
   guard phase == .active else{return}
   while !Task.isCancelled {
    sync()
    if moment.mode=="auto" && moment.slot != Int(Date().timeIntervalSince1970/300) {choose("auto")}
    try? await Task.sleep(nanoseconds:5_000_000_000)
   }
  }
 }
}
