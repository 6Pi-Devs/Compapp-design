/// What a room of the Glasshouse is, which decides where the plan puts it,
/// how big it is and the furniture drawn in it.
///
/// [bedroom]s share the back strip of the house; every other kind is a common
/// area in the front strip. The app maps its own room types onto these, and a
/// type it does not know onto [other].
enum GlasshouseRoomKind { bedroom, bathroom, kitchen, livingRoom, other }
