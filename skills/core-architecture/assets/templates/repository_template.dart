// Template for creating repositories
// Replace placeholders: {{RepositoryName}}, {{EntityName}}, {{methods}}

import 'package:dartz/dartz.dart';
import 'package:pocket_pal/core/errors/failures.dart';

// ============================================
// DOMAIN LAYER - Abstract Repository Contract
// ============================================

/// Abstract repository for {{EntityName}} operations.
///
/// This interface defines the contract that the data layer must implement.
/// It uses Either type for error handling.
abstract class {{RepositoryName}} {
  /// Get all {{EntityName}}s.
  Future<Either<Failure, List<{{EntityName}}>>> getAll();

  /// Get a single {{EntityName}} by ID.
  Future<Either<Failure, {{EntityName}}>> getById(String id);

  /// Create a new {{EntityName}}.
  Future<Either<Failure, {{EntityName}}>> create({{EntityName}} entity);

  /// Update an existing {{EntityName}}.
  Future<Either<Failure, {{EntityName}}>> update({{EntityName}} entity);

  /// Delete a {{EntityName}} by ID.
  Future<Either<Failure, void>> delete(String id);

  // TODO: Add domain-specific methods
  // Stream<List<{{EntityName}}>> watch();
}

// ============================================
// DATA LAYER - Repository Implementation
// ============================================

/// Implementation of {{RepositoryName}}.
///
/// This class coordinates between data sources and handles
/// caching, error handling, and data transformation.
class {{RepositoryName}}Impl implements {{RepositoryName}} {
  final {{EntityName}}LocalDataSource _localDataSource;
  final {{EntityName}}RemoteDataSource _remoteDataSource;

  {{RepositoryName}}Impl({
    required {{EntityName}}LocalDataSource localDataSource,
    required {{EntityName}}RemoteDataSource remoteDataSource,
  })  : _localDataSource = localDataSource,
        _remoteDataSource = remoteDataSource;

  @override
  Future<Either<Failure, List<{{EntityName}}>>> getAll() async {
    try {
      final entities = await _localDataSource.getAll();
      return Right(entities.map((dto) => dto.toEntity()).toList());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, {{EntityName}}>> getById(String id) async {
    try {
      final dto = await _localDataSource.getById(id);
      if (dto == null) {
        return Left(NotFoundFailure('{{EntityName}} not found: $id'));
      }
      return Right(dto.toEntity());
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, {{EntityName}}>> create({{EntityName}} entity) async {
    try {
      final dto = {{EntityName}}Dto.fromEntity(entity);
      final created = await _localDataSource.insert(dto);
      return Right(created.toEntity());
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, {{EntityName}}>> update({{EntityName}} entity) async {
    try {
      final dto = {{EntityName}}Dto.fromEntity(entity);
      final updated = await _localDataSource.update(dto);
      return Right(updated.toEntity());
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> delete(String id) async {
    try {
      await _localDataSource.delete(id);
      return const Right(null);
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }
}
