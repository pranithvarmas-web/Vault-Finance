/// Base contract for a single unit of business logic.
///
/// [T] is the success result; [Params] carries inputs (use [NoParams] when
/// there are none). Failures surface as thrown exceptions caught in the BLoC,
/// so the return type is a plain `Future<T>`.
abstract class UseCase<T, Params> {
  Future<T> call(Params params);
}

/// Placeholder for use cases that take no arguments.
class NoParams {
  const NoParams();
}
