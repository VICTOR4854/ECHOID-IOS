import SwiftUI
import ActivityKit
import AppIntents

func mood(_ date:Date)->String {
 let c=Calendar(identifier:.gregorian)
 return schedule[c.component(.weekday,from:date)-1][c.component(.hour,from:date)]
}
struct Pet:View {
 let face:String
 var body:some View {
  Image(face).resizable().interpolation(.none).scaledToFit().accessibilityLabel("ECHOID, "+face)
 }
}
struct Orbit:ActivityAttributes {
 struct ContentState:Codable,Hashable {
  let face:String
  let pose:String
  let thought:String
  let mode:String
  let slot:Int
  var glyph:String {
   ["calm":"-w-","warm":"UwU","sleep":"-_-","happy":"^_^","curious":"OwO","playful":"¬‿¬"][face] ?? "•_•"
  }
 }
}
typealias Moment = Orbit.ContentState
enum Life {
 static func make(_ mode:String="auto", previous:String="")->Moment {
  let now=Date(), hour=Calendar.current.component(.hour,from:now)
  var face=mood(now)
  var scenes:[(String,String)]
  switch mode {
  case "rest":
   face="sleep"
   scenes=[("nap","Wake me when gravity takes a break."),("sleep","Five more minutes, HUMAN."),("nap","Keeping one eye on the universe. Sort of.")]
  case "play":
   face="playful"
   scenes=[("dance","You saw nothing. Especially not that spin."),("game","Best of three?"),("planet","I found a planet that fits in my pocket.")]
  default:
   switch hour {
   case 5..<9: scenes=[("coffee","My orbit starts after coffee."),("calm","One small thing at a time."),("book","Morning, HUMAN. What's the plan?")]
   case 9..<12: scenes=[("code","One clean build. That's all I ask."),("book","I saved your place."),(face,"What are we making today?")]
   case 12..<15: scenes=[("coffee","Lunch somehow made me sleepier."),("book","A quiet chapter sounds good."),(face,"Taking the scenic orbit.")]
   case 15..<18: scenes=[("game","Tiny break?"),("planet","Gravity is optional today."),(face,"I have a question about your last decision.")]
   case 18..<23: scenes=[("scope","The sky looks different from here."),("planet","Found a tiny moon. Can we keep it?"),(face,"How was your day, really?")]
   default: scenes=[("nap","Even black holes need a little quiet."),("scope","One more star, then bed."),("sleep","Still awake, HUMAN?")]
   }
  }
  let pick=scenes.filter{$0.1 != previous}.randomElement() ?? scenes[0]
  return Moment(face:face,pose:pick.0,thought:pick.1,mode:mode,slot:Int(now.timeIntervalSince1970/300))
 }
 static var current:Activity<Orbit>? {
  Activity<Orbit>.activities.first{$0.activityState == .active || $0.activityState == .stale}
 }
 static func change(_ mode:String) async {
  guard let a=current else{return}
  let state=make(mode,previous:a.content.state.thought)
  await a.update(ActivityContent(state:state,staleDate:nil))
 }
}
struct PlayOrbit:LiveActivityIntent {
 static var title:LocalizedStringResource = "Play with ECHOID"
 func perform() async throws -> some IntentResult {await Life.change("play");return .result()}
}
struct RestOrbit:LiveActivityIntent {
 static var title:LocalizedStringResource = "Let ECHOID rest"
 func perform() async throws -> some IntentResult {await Life.change("rest");return .result()}
}
struct AutoOrbit:LiveActivityIntent {
 static var title:LocalizedStringResource = "Choose another activity"
 func perform() async throws -> some IntentResult {await Life.change("auto");return .result()}
}
struct OrbitControls:View {
 var body:some View {
  HStack(spacing:10){
   Button(intent:PlayOrbit()){Text("Play")}
   Button(intent:RestOrbit()){Text("Rest")}
   Button(intent:AutoOrbit()){Text("Shuffle")}
  }.font(.subheadline.weight(.medium)).buttonStyle(.bordered).tint(.cyan)
 }
}
