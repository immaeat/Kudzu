/// Location of the user's Trash.
enum TrashFolder {
    static let name = ".Trash"

    static func path(inHome home: String) -> String {
        home + "/" + name
    }
}
