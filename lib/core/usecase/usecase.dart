import '../resources/data_state.dart';

/// Base class for all use cases in the domain layer.
///
/// `T` — return type, `P` — params type. Use [NoParams] when the use
/// case takes no input.
abstract class UseCase<T, P> {
  const UseCase();
  Future<DataState<T>> call(P params);
}

/// Sentinel for use cases that need no parameters.
class NoParams {
  const NoParams();
}
