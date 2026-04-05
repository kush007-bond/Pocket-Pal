// Template for creating use cases
// Replace placeholders: {{UseCaseName}}, {{InputType}}, {{OutputType}}, {{description}}

import 'package:dartz/dartz.dart';
import 'package:pocket_pal/core/errors/failures.dart';

/// {{UseCaseName}}
///
/// {{description}}
///
/// This use case follows the Single Responsibility Principle -
/// it does one thing and does it well.
class {{UseCaseName}} {
  // TODO: Inject required dependencies
  // final SomeRepository _repository;
  // final SomeService _service;

  {{UseCaseName}}({
    // TODO: Add constructor parameters
    // required SomeRepository repository,
    // required SomeService service,
  });
  // : _repository = repository,
  //   _service = service;

  /// Execute the use case.
  ///
  /// Returns [Either] with [Failure] on error or [{{OutputType}}] on success.
  Future<Either<Failure, {{OutputType}}>> execute({{InputType}} input) async {
    try {
      // TODO: Implement use case logic

      // Step 1: Validate input
      // final validationResult = _validateInput(input);
      // if (validationResult.isLeft()) return validationResult;

      // Step 2: Perform business logic
      // final result = await _repository.someOperation(input);

      // Step 3: Transform and return result
      // return result.map((data) => _transformOutput(data));

      throw UnimplementedError('Use case not implemented');
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  // TODO: Add helper methods
  // Either<Failure, void> _validateInput({{InputType}} input) { ... }
  // {{OutputType}} _transformOutput(SomeData data) { ... }
}

// ============================================
// Use Case with No Input (Query Use Cases)
// ============================================

/// Example: Get all items use case
class GetAll{{OutputType}}sUseCase {
  final SomeRepository _repository;

  GetAll{{OutputType}}sUseCase({required SomeRepository repository})
      : _repository = repository;

  Future<Either<Failure, List<{{OutputType}}>>> execute() async {
    return _repository.getAll();
  }
}

// ============================================
// Use Case with Streaming Output
// ============================================

/// Example: Watch items use case (real-time updates)
class Watch{{OutputType}}sUseCase {
  final SomeRepository _repository;

  Watch{{OutputType}}sUseCase({required SomeRepository repository})
      : _repository = repository;

  Stream<Either<Failure, List<{{OutputType}}>>> execute() {
    return _repository.watchAll().map((items) => Right(items)).handleError(
          (error) => Left(UnexpectedFailure(error.toString())),
        );
  }
}
