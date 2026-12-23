import 'package:blocx_core/blocx_core.dart';
import 'package:test/test.dart';

import '../helpers/helpers.dart';

final class _SampleEvent extends BlocxBaseEvent {
  const _SampleEvent();
}

final class _SampleState extends BlocxBaseState {
  const _SampleState() : super(shouldRebuild: true, shouldListen: false);
}

final class _TypedHubBloc extends BlocxBaseBloc<_SampleEvent, _SampleState>
    with BlocxEventHubMixin<_SampleEvent, _SampleState> {
  @override
  final BlocxEventHub eventHub;

  _TypedHubBloc(this.eventHub) : super(const _SampleState());
}

final class _CustomSystemEvent extends BlocxAppEvent {
  final String label;

  _CustomSystemEvent(this.label, {super.origin});
}

void main() {
  group('BlocxEventHubMixin & BlocxEventOrigin', () {
    test(
      'typed BlocxBaseBloc<E, S> mixes in BlocxEventHubMixin<E, S>',
      () async {
        final hub = BlocxSimpleEventHub();
        final bloc = _TypedHubBloc(hub);

        final entityFuture = bloc
            .entityEventsOfType<TestItem>(commands: [BlocxCommandType.update])
            .first;
        final sysFuture = bloc.systemEventsOfType<_CustomSystemEvent>().first;

        const item = TestItem(id: '1', title: 'Updated');
        hub.emitEntity(item, BlocxCommandType.update);
        hub.emit(
          _CustomSystemEvent(
            'ping',
            origin: const BlocxEventOrigin(
              feature: 'bills',
              source: 'BillBloc',
            ),
          ),
        );

        final entityEvent = await entityFuture;
        final sysEvent = await sysFuture;

        expect(entityEvent.entity.id, equals('1'));
        expect(entityEvent.command, equals(BlocxCommandType.update));
        expect(sysEvent.label, equals('ping'));

        await bloc.close();
        hub.dispose();
      },
    );

    test('BlocxEventOrigin implements value equality and hashCode', () {
      // Non-const instances to verify structural equality rather than identity.
      final a = BlocxEventOrigin(feature: 'bills', source: 'BillBloc');
      final b = BlocxEventOrigin(feature: 'bills', source: 'BillBloc');
      final c = BlocxEventOrigin(feature: 'bills', source: 'OtherBloc');

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
      expect(a.toString(), contains('bills'));
      expect(a.toString(), contains('BillBloc'));
    });
  });
}
