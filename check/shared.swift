// Checks the move from the private folder to the App Group (appended to the patched enum by the workflow).
func write(_ s: String, _ u: URL) throws {
    try FileManager.default.createDirectory(at: u.deletingLastPathComponent(), withIntermediateDirectories: true)
    try s.write(to: u, atomically: true, encoding: .utf8)
}
func read(_ u: URL) -> String? { try? String(contentsOf: u, encoding: .utf8) }
let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)

// 1. Empty Database in the group is replaced, other group files win, leftovers are redone.
var old = root.appendingPathComponent("a/SideStoreShared"), group = root.appendingPathComponent("a/group")
try write("db", old.appendingPathComponent("Database/SideStore.sqlite"))
try write("wal", old.appendingPathComponent("Database/SideStore.sqlite-wal"))
try write("app", old.appendingPathComponent("Apps/x/Info.plist"))
try write("old", old.appendingPathComponent("widget.log"))
try write("new", group.appendingPathComponent("widget.log"))
try write("half", group.appendingPathComponent("Apps.migrating/y"))
try FileManager.default.createDirectory(at: group.appendingPathComponent("Database"), withIntermediateDirectories: true)
try PrivateSharedFolder.move(from: old, to: group)
precondition(read(group.appendingPathComponent("Database/SideStore.sqlite")) == "db")
precondition(read(group.appendingPathComponent("Database/SideStore.sqlite-wal")) == "wal")
precondition(read(group.appendingPathComponent("Apps/x/Info.plist")) == "app")
precondition(read(group.appendingPathComponent("widget.log")) == "new")
precondition(!FileManager.default.fileExists(atPath: group.appendingPathComponent("Apps.migrating").path))
precondition(!FileManager.default.fileExists(atPath: old.path))
precondition(read(root.appendingPathComponent("a/SideStoreShared-migrated/Database/SideStore.sqlite")) == "db")
try PrivateSharedFolder.move(from: old, to: group) // nothing left to move: no error

// 2. A real database already in the group is never replaced.
old = root.appendingPathComponent("b/SideStoreShared"); group = root.appendingPathComponent("b/group")
try write("old", old.appendingPathComponent("Database/SideStore.sqlite"))
try write("new", group.appendingPathComponent("Database/SideStore.sqlite"))
try PrivateSharedFolder.move(from: old, to: group)
precondition(read(group.appendingPathComponent("Database/SideStore.sqlite")) == "new")
print("Shared folder OK")
