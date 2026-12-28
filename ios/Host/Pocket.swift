import SwiftUI
import ActivityKit
@main struct Pocket:App {
 var body: some Scene {WindowGroup{Home().preferredColorScheme(.dark)}}
}
struct Home:View {
 @State private var note="Add ECHOID to your Home Screen from the widget gallery."
 @State private var busy=false
 @State private var bounced=false
 @Environment(\.scenePhase) var phase
 func stop() async {
  for a in Activity<Orbit>.activities {await a.end(nil,dismissalPolicy:.immediate)}
 }
 func refresh() async {
  for a in Activity<Orbit>.activities {
   if a.attributes.until <= Date(){await a.end(nil,dismissalPolicy:.immediate)}
   else {await a.update(ActivityContent(state:Orbit.ContentState(face:mood(Date())),staleDate:a.attributes.until))}
  }
 }
 var body: some View {
  VStack(spacing:22){
   Text("E C H O I D").font(.headline)
   TimelineView(.periodic(from:.now,by:60)){t in
    Pet(face:bounced ? "happy":mood(t.date)).frame(height:165).offset(y:bounced ? -12:0)
     .onTapGesture{withAnimation(.spring()){bounced=true};DispatchQueue.main.asyncAfter(deadline:.now()+0.55){withAnimation(.spring()){bounced=false}}}
   }
   Button("Start 25-minute focus orbit"){
    busy=true
    Task {
     defer{busy=false}
     guard ActivityAuthorizationInfo().areActivitiesEnabled else{note="Enable Live Activities in Settings.";return}
     await stop()
     let end=Date().addingTimeInterval(1500)
     do{
      _ = try Activity<Orbit>.request(attributes:Orbit(until:end),content:ActivityContent(state:Orbit.ContentState(face:mood(Date())),staleDate:end),pushType:nil)
      note="Focus orbit started. Tap the Live Activity to return."
     }catch{note=error.localizedDescription}
    }
   }.buttonStyle(.borderedProminent).disabled(busy)
   Button("End orbit"){Task{await stop();note="Orbit ended."}}.disabled(busy)
   Link("Open ECHOID chat",destination:URL(string:"https://echoid-o9k6.onrender.com/")!)
   Text(note).font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
  }.tint(.cyan).padding().onChange(of:phase){p in if p == .active{Task{await refresh()}}}
  .task{while !Task.isCancelled {await refresh();try? await Task.sleep(nanoseconds:60_000_000_000)}}
 }
}
