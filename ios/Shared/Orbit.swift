import SwiftUI
import ActivityKit
struct Orbit: ActivityAttributes {
 struct ContentState: Codable, Hashable { var face:String }
 let until:Date
}
func mood(_ date:Date)->String{
 let c=Calendar(identifier:.gregorian)
 return schedule[c.component(.weekday,from:date)-1][c.component(.hour,from:date)]
}
struct Pet:View {
 let face:String
 var body: some View {Image(face).resizable().interpolation(.none).scaledToFit().accessibilityLabel("ECHOID, "+face)}
}
