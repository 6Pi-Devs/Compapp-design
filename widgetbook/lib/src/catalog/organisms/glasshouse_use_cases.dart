import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

/// The most rooms of one kind the playground adds: five kinds of six make
/// the thirty rooms the API allows.
const _maxPerKind = 6;

const GlasshouseRoomKind _bedroom = GlasshouseRoomKind.bedroom;
const GlasshouseRoomKind _bathroom = GlasshouseRoomKind.bathroom;
const GlasshouseRoomKind _kitchen = GlasshouseRoomKind.kitchen;
const GlasshouseRoomKind _livingRoom = GlasshouseRoomKind.livingRoom;
const GlasshouseRoomKind _other = GlasshouseRoomKind.other;

/// The homes of the static layer: one room, four, the home of the Dashboard
/// artboard (three bedrooms, a bathroom, a kitchen and a living room), eight,
/// twelve (the most the house draws before it is crowded) and one room of
/// every kind, so each furniture preset is drawn.
WidgetbookComponent buildGlasshouse() {
  return WidgetbookComponent(
    name: 'Glasshouse',
    useCases: [
      _playground(),
      _home('one-room', [_bedroom]),
      _home('four-rooms', [_bedroom, _bedroom, _kitchen, _livingRoom]),
      _home('reference', [
        _bedroom,
        _bedroom,
        _bedroom,
        _bathroom,
        _kitchen,
        _livingRoom,
      ]),
      _home('eight-rooms', [
        _bedroom,
        _bedroom,
        _bedroom,
        _bedroom,
        _kitchen,
        _livingRoom,
        _bathroom,
        _other,
      ]),
      _home('twelve-rooms', [
        ...List.filled(6, _bedroom),
        _kitchen,
        _livingRoom,
        _bathroom,
        _bathroom,
        _other,
        _other,
      ]),
      _home('every-kind', [_bedroom, _bathroom, _kitchen, _livingRoom, _other]),
    ],
  );
}

/// A fixed use case of the static layer for a home of [kinds].
WidgetbookUseCase _home(String variant, List<GlasshouseRoomKind> kinds) {
  return WidgetbookUseCase(
    name: '$variant-static',
    builder: (context) => _house(context, kinds),
  );
}

/// The house in a column of [barStoryWidth], which it fills.
Widget _house(BuildContext context, List<GlasshouseRoomKind> kinds) {
  final counts = <GlasshouseRoomKind, int>{};
  return barFrame(
    child: Glasshouse(
      view: GlasshouseView(
        rooms: [
          for (final (index, kind) in kinds.indexed)
            _room(
              context,
              'room-$index',
              kind,
              counts[kind] = (counts[kind] ?? 0) + 1,
            ),
        ],
      ),
    ),
  );
}

/// The [number]th room of [kind], named as the app would.
GlasshouseRoom _room(
  BuildContext context,
  String id,
  GlasshouseRoomKind kind,
  int number,
) {
  final name = switch (kind) {
    GlasshouseRoomKind.bedroom => context.sample(
      en: 'Bedroom $number',
      es: 'Dormitorio $number',
    ),
    GlasshouseRoomKind.bathroom => context.sample(
      en: 'Bathroom $number',
      es: 'Baño $number',
    ),
    GlasshouseRoomKind.kitchen => context.sample(
      en: 'Kitchen $number',
      es: 'Cocina $number',
    ),
    GlasshouseRoomKind.livingRoom => context.sample(
      en: 'Living room $number',
      es: 'Salón $number',
    ),
    GlasshouseRoomKind.other => context.sample(
      en: 'Study $number',
      es: 'Estudio $number',
    ),
  };
  return GlasshouseRoom(
    room: RoomView(id: id, name: name),
    kind: kind,
    semanticLabel: name,
  );
}

/// Every prop of [Glasshouse]: its view, as how many rooms of each kind the
/// home has, in creation order bedrooms first. It starts as the home of the
/// artboard.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      int count(String label, String description, int initial) => context
          .knobs
          .int
          .slider(
            label: label,
            description: description,
            initialValue: initial,
            max: _maxPerKind,
            divisions: _maxPerKind,
          )
          .clamp(0, _maxPerKind);
      final bedrooms = count('bedrooms', 'Bedrooms, in the back strip', 3);
      final bathrooms = count('bathrooms', 'Bathrooms, in the front strip', 1);
      final kitchens = count('kitchens', 'Kitchens, in the front strip', 1);
      final livingRooms = count(
        'livingRooms',
        'Living rooms, in the front strip',
        1,
      );
      final others = count(
        'otherRooms',
        'Rooms of no known kind, in the front strip',
        0,
      );
      return _house(context, [
        ...List.filled(bedrooms, _bedroom),
        ...List.filled(bathrooms, _bathroom),
        ...List.filled(kitchens, _kitchen),
        ...List.filled(livingRooms, _livingRoom),
        ...List.filled(others, _other),
      ]);
    },
  );
}
