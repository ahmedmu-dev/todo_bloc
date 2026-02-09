/// Base interface for all use cases in the app.
///
/// Keeps the domain layer framework-agnostic and encourages a consistent
/// pattern for orchestrating business logic.
abstract class UseCase<T, Params> {
  Future<T> call(Params params);
}

/// Represents the absence of parameters for a use case.
class NoParams {
  const NoParams();
}
