import Foundation
// The capability must be requested for a free account, and nothing else may change.
let k = Entitlement(rawValue: "com.apple.developer.healthkit")
precondition(Feature(entitlement: k)?.rawValue == "HK421J6T7P", "not mapped")
precondition(Feature.freeFeatures.contains(.healthKit) && k.isFreeAllowed, "not allowed on free accounts")
precondition(Feature.freeFeatures.count == 3, "unexpected free features")
let json = #"{"name":"A","appIdId":"1","identifier":"x.y","features":{"HK421J6T7P":true,"push":false,"dataProtection":"complete","list":[]}}"#
let app = try JSONDecoder().decode(AppID.self, from: Data(json.utf8))
precondition(app.features[.healthKit] == "true" && app.features.count == 3, "mixed features not read")
print("HealthKit OK")
