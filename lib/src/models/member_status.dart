/// Where a member is, as a member row or a room draws it.
///
/// [home] adds nothing to the member's pebble. [away], [invited] and [unknown]
/// change it: a moon badge, a dashed outline and a neutral body with a solid
/// ring, from the pebble's own rules. [unknown] is a member who has never said
/// whether they are home: the caller names them generically, and a member row
/// shows no status dot, as for [invited].
enum MemberStatus { home, away, invited, unknown }
