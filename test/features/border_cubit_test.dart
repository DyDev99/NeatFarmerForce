import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/farms/domain/phone_location.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/border_cubit.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/walk_cubit.dart';

import '../support/ground.dart';

final List<MapPoint> _corners = <MapPoint>[at(0, 0), at(100, 0), at(100, 100)];

void main() {
  blocTest<BorderCubit, BorderState>(
    'three corners make a border',
    build: BorderCubit.new,
    act: (BorderCubit c) {
      _corners.forEach(c.addCorner);
      c.join();
    },
    skip: 3,
    expect: () => <BorderState>[BorderState(corners: _corners, closed: true)],
    verify: (BorderCubit c) => expect(c.state.hectares, closeTo(.5, .001)),
  );

  blocTest<BorderCubit, BorderState>(
    'two corners cannot close',
    build: BorderCubit.new,
    act: (BorderCubit c) => c
      ..addCorner(_corners[0])
      ..addCorner(_corners[1])
      ..join(),
    skip: 2,
    expect: () => const <BorderState>[],
  );

  blocTest<BorderCubit, BorderState>(
    'undo opens a closed border before it takes a corner away',
    build: () => BorderCubit(_corners),
    act: (BorderCubit c) => c
      ..undo()
      ..undo(),
    expect: () => <BorderState>[
      BorderState(corners: _corners),
      BorderState(corners: _corners.sublist(0, 2)),
    ],
  );

  blocTest<BorderCubit, BorderState>(
    'moving a corner changes only that corner',
    build: () => BorderCubit(_corners),
    act: (BorderCubit c) => c.moveCorner(1, at(110, 5)),
    verify: (BorderCubit c) =>
        expect(c.state.corners, <MapPoint>[_corners[0], at(110, 5), _corners[2]]),
  );

  test('a new corner goes between two others, and undo takes each step back', () {
    final BorderCubit c = BorderCubit(_corners)..insertAfter(0, at(50, -10));
    expect(c.state.corners, <MapPoint>[_corners[0], at(50, -10), _corners[1], _corners[2]]);
    expect(c.state.closed, isTrue);
    c
      ..startMove()
      ..moveCorner(1, at(50, -20))
      ..moveCorner(1, at(50, -30))
      ..undo();
    expect(c.state.corners[1], at(50, -10));
    c.undo();
    expect(c.state, BorderState(corners: _corners, closed: true));
    c
      ..startAgain()
      ..undo();
    expect(c.state.corners, _corners);
  });

  test('a border with crossing lines cannot be saved', () {
    final List<MapPoint> crossed = <MapPoint>[at(0, 0), at(100, 100), at(100, 0), at(0, 100)];
    expect(BorderState(corners: crossed, closed: true).canSave, isFalse);
    expect(BorderState(corners: _corners, closed: true).canSave, isTrue);
  });

  group('walking', () {
    late StreamController<LocationFix> gps;
    late WalkCubit walk;

    setUp(() {
      gps = StreamController<LocationFix>.broadcast(sync: true);
      walk = WalkCubit(_Gps(gps))..start();
    });
    tearDown(() async {
      await walk.close();
      await gps.close();
    });

    test('marks the places where the farmer stood', () {
      expect(walk.state.canMark, isFalse);
      for (final MapPoint corner in _corners) {
        gps.add(LocationFix(corner, accuracy: 4));
        walk
          ..markCorner()
          // A second press on the same corner does nothing.
          ..markCorner();
      }
      expect(walk.state.corners, _corners);
      expect(walk.state.walked, closeTo(200, .1));
      walk.finish();
      expect(walk.state.isFinished, isTrue);
      expect(walk.state.hectares, closeTo(.5, .001));
    });

    test('two corners cannot finish', () {
      for (final MapPoint corner in _corners.take(2)) {
        gps.add(LocationFix(corner, accuracy: 4));
        walk.markCorner();
      }
      walk.finish();
      expect(walk.state.isFinished, isFalse);
    });

    test('a problem keeps the corners, and trying again goes on', () {
      gps.add(LocationFix(_corners.first, accuracy: 4));
      walk.markCorner();
      gps.addError(LocationProblem.off);
      expect(walk.state.problem, LocationProblem.off);
      expect(walk.state.canMark, isFalse);
      walk.start();
      expect(walk.state.problem, isNull);
      expect(walk.state.corners, hasLength(1));
    });
  });
}

class _Gps implements PhoneLocation {
  const _Gps(this._steps);

  final StreamController<LocationFix> _steps;

  @override
  Stream<LocationFix> watch() => _steps.stream;
}
