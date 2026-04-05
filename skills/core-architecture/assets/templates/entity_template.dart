// Template for creating domain entities
// Replace placeholders: {{EntityName}}, {{properties}}, {{equatableProps}}

import 'package:equatable/equatable.dart';

/// {{EntityName}} entity
///
/// Represents a core business object in the domain layer.
/// This class should have no dependencies on external frameworks.
class {{EntityName}} extends Equatable {
  // TODO: Add entity properties
  // final String id;
  // final String name;
  // final DateTime createdAt;

  const {{EntityName}}({
    // TODO: Add constructor parameters
    // required this.id,
    // required this.name,
    // required this.createdAt,
  });

  // TODO: Add computed properties
  // bool get isValid => ...;

  // TODO: Add business logic methods
  // {{EntityName}} copyWith({...}) => ...;

  @override
  List<Object?> get props => [
        // TODO: List all properties for equality comparison
        // id,
        // name,
        // createdAt,
      ];
}
