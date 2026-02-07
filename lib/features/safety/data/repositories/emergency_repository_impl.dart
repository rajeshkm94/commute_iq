import 'package:dartz/dartz.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/emergency_contact.dart';
import '../../domain/repositories/emergency_repository.dart';
import '../datasources/emergency_local_datasource.dart';

/// Implementation of EmergencyRepository
class EmergencyRepositoryImpl implements EmergencyRepository {
  EmergencyRepositoryImpl(this._localDatasource);
  final EmergencyLocalDatasource _localDatasource;

  @override
  Future<Either<Failure, List<EmergencyContact>>> getContacts() async {
    try {
      final contacts = await _localDatasource.getContacts();
      return Right(contacts);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, EmergencyContact>> getContactById(String id) async {
    try {
      final contact = await _localDatasource.getContactById(id);
      if (contact == null) {
        return const Left(NotFoundFailure(message: 'Contact not found'));
      }
      return Right(contact);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, EmergencyContact?>> getPrimaryContact() async {
    try {
      final contact = await _localDatasource.getPrimaryContact();
      return Right(contact);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, EmergencyContact>> saveContact(
      EmergencyContact contact,) async {
    try {
      await _localDatasource.saveContact(contact);
      return Right(contact);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, EmergencyContact>> updateContact(
      EmergencyContact contact,) async {
    try {
      await _localDatasource.saveContact(contact);
      return Right(contact);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteContact(String id) async {
    try {
      await _localDatasource.deleteContact(id);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> setPrimaryContact(String id) async {
    try {
      await _localDatasource.setPrimaryContact(id);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }
}
