import 'package:compapp_design/compapp_design.dart';
import 'package:flutter_test/flutter_test.dart';

const _ana = MemberView(
  id: 'ana',
  name: 'Ana',
  initials: 'A',
  joinOrder: 0,
  semanticLabel: 'Ana',
);
const _carlos = MemberView(
  id: 'carlos',
  name: 'Carlos',
  initials: 'C',
  joinOrder: 1,
  semanticLabel: 'Carlos',
);
const _washer = ItemView(id: 'washer', name: 'Washer', icon: AppIcons.washer);

const _beacon = GlasshouseBeacon(
  item: _washer,
  user: _carlos,
  semanticLabel: 'Washer, Carlos, 24 minutes left',
  progress: 0.6,
);

const _kitchen = GlasshouseRoom(
  room: RoomView(id: 'kitchen', name: 'Kitchen'),
  kind: GlasshouseRoomKind.kitchen,
  semanticLabel: 'Kitchen, Ana is here',
  glow: true,
  occupants: [_ana],
  beacons: [_beacon],
);

const _bath = GlasshouseRoom(
  room: RoomView(id: 'bath', name: 'Bathroom'),
  kind: GlasshouseRoomKind.bathroom,
  semanticLabel: 'Bathroom',
);

void main() {
  test('a room kind is one of the five presets of the plan', () {
    expect(GlasshouseRoomKind.values.map((kind) => kind.name), [
      'bedroom',
      'bathroom',
      'kitchen',
      'livingRoom',
      'other',
    ]);
  });

  group('GlasshouseBeacon', () {
    test('two beacons with the same data are equal and hash alike', () {
      const same = GlasshouseBeacon(
        item: _washer,
        user: _carlos,
        semanticLabel: 'Washer, Carlos, 24 minutes left',
        progress: 0.6,
      );

      expect(_beacon, same);
      expect(_beacon.hashCode, same.hashCode);
      expect(_beacon.overdue, isFalse);
    });

    test('every field takes part in equality', () {
      expect(
        _beacon,
        isNot(
          const GlasshouseBeacon(
            item: _washer,
            user: _ana,
            semanticLabel: 'Washer, Carlos, 24 minutes left',
            progress: 0.6,
          ),
        ),
      );
      expect(
        _beacon,
        isNot(
          const GlasshouseBeacon(
            item: _washer,
            user: _carlos,
            semanticLabel: 'Washer, Carlos, 24 minutes left',
            progress: 0.6,
            overdue: true,
          ),
        ),
      );
      expect(
        _beacon,
        isNot(
          const GlasshouseBeacon(
            item: _washer,
            user: _carlos,
            semanticLabel: 'Washer, Carlos, 24 minutes left',
          ),
        ),
      );
    });

    test('needs a spoken label and a progress from 0 to 1', () {
      expect(
        () => GlasshouseBeacon(item: _washer, user: _ana, semanticLabel: ''),
        throwsAssertionError,
      );
      expect(
        () => GlasshouseBeacon(
          item: _washer,
          user: _ana,
          semanticLabel: 'Washer',
          progress: 1.2,
        ),
        throwsAssertionError,
      );
    });
  });

  group('GlasshouseRoom', () {
    test('two rooms with the same data are equal and hash alike', () {
      const same = GlasshouseRoom(
        room: RoomView(id: 'kitchen', name: 'Kitchen'),
        kind: GlasshouseRoomKind.kitchen,
        semanticLabel: 'Kitchen, Ana is here',
        glow: true,
        occupants: [_ana],
        beacons: [_beacon],
      );

      expect(_kitchen, same);
      expect(_kitchen.hashCode, same.hashCode);
      expect(_kitchen.id, 'kitchen');
    });

    test('the kind, the glow, the occupants and the beacons count', () {
      const plain = GlasshouseRoom(
        room: RoomView(id: 'kitchen', name: 'Kitchen'),
        kind: GlasshouseRoomKind.kitchen,
        semanticLabel: 'Kitchen, Ana is here',
      );

      expect(plain.glow, isFalse);
      expect(plain.occupants, isEmpty);
      expect(plain.beacons, isEmpty);
      expect(_kitchen, isNot(plain));
      expect(
        plain,
        isNot(
          const GlasshouseRoom(
            room: RoomView(id: 'kitchen', name: 'Kitchen'),
            kind: GlasshouseRoomKind.other,
            semanticLabel: 'Kitchen, Ana is here',
          ),
        ),
      );
    });

    test('the taken word counts', () {
      const taken = GlasshouseRoom(
        room: RoomView(id: 'bath', name: 'Bathroom'),
        kind: GlasshouseRoomKind.bathroom,
        semanticLabel: 'Bathroom',
        takenLabel: 'In use',
      );

      expect(_bath.takenLabel, isNull);
      expect(taken, isNot(_bath));
      expect(taken.hashCode, isNot(_bath.hashCode));
    });

    test('needs a spoken label', () {
      expect(
        () => GlasshouseRoom(
          room: const RoomView(id: 'a', name: 'A'),
          kind: GlasshouseRoomKind.other,
          semanticLabel: '',
        ),
        throwsAssertionError,
      );
    });
  });

  group('GlasshouseView', () {
    test('two views with the same data are equal and hash alike', () {
      const view = GlasshouseView(
        rooms: [_kitchen, _bath],
        selectedRoomId: 'bath',
      );
      const same = GlasshouseView(
        rooms: [_kitchen, _bath],
        selectedRoomId: 'bath',
      );

      expect(view, same);
      expect(view.hashCode, same.hashCode);
    });

    test('the order of the rooms and the selection count', () {
      const view = GlasshouseView(rooms: [_kitchen, _bath]);

      expect(view, isNot(const GlasshouseView(rooms: [_bath, _kitchen])));
      expect(
        view,
        isNot(
          const GlasshouseView(
            rooms: [_kitchen, _bath],
            selectedRoomId: 'bath',
          ),
        ),
      );
    });

    test('finds the selected room, or none', () {
      expect(
        const GlasshouseView(
          rooms: [_kitchen, _bath],
          selectedRoomId: 'bath',
        ).selectedRoom,
        _bath,
      );
      expect(const GlasshouseView(rooms: [_kitchen]).selectedRoom, isNull);
      expect(
        const GlasshouseView(
          rooms: [_kitchen],
          selectedRoomId: 'gone',
        ).selectedRoom,
        isNull,
      );
    });
  });
}
