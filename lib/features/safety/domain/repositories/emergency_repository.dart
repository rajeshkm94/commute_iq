import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/emergency_contact.dart';

/// Repository interface for emergency contacts
abstract class EmergencyRepository {
  /// Get all emergency contacts
  Future<Either<Failure, List<EmergencyContact>>> getContacts();

  /// Get a single contact by ID
  Future<Either<Failure, EmergencyContact>> getContactById(String id);

  /// Get the primary contact
  Future<Either<Failure, EmergencyContact?>> getPrimaryContact();

  /// Save a new contact
  Future<Either<Failure, EmergencyContact>> saveContact(
      EmergencyContact contact,);

  /// Update an existing contact
  Future<Either<Failure, EmergencyContact>> updateContact(
      EmergencyContact contact,);

  /// Delete a contact
  Future<Either<Failure, void>> deleteContact(String id);

  /// Set primary contact
  Future<Either<Failure, void>> setPrimaryContact(String id);
}
