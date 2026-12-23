import 'package:blocx_core/blocx_core.dart';

/// Convenience mixin exposing typed [BlocxEventHub] streams on a
/// [BlocxBaseBloc].
///
/// Pass `<E, S>` matching the enclosing `BlocxBaseBloc<E, S>` subclass to
/// avoid `conflicting_generic_interfaces`:
///
/// ```dart
/// class MyBloc extends BlocxBaseBloc<MyEvent, MyState>
///     with BlocxEventHubMixin<MyEvent, MyState> {
///   @override
///   final BlocxEventHub eventHub;
///   MyBloc(this.eventHub) : super(const MyInitialState());
/// }
/// ```
mixin BlocxEventHubMixin<E extends BlocxBaseEvent, S extends BlocxBaseState>
    on BlocxBaseBloc<E, S> {
  BlocxEventHub get eventHub;

  Stream<BlocxAppEvent> get systemEvents => eventHub.stream();

  Stream<T> systemEventsOfType<T extends BlocxAppEvent>() =>
      eventHub.ofType<T>();

  Stream<BlocxEntityEvent<T>> entityEventsOfType<T extends BlocxBaseEntity>({
    Iterable<BlocxCommandType>? commands,
  }) => eventHub.onEntity<T>(commands: commands);
}
