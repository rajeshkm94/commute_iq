import 'dart:convert';
import 'package:hive/hive.dart';
import '../../domain/entities/emergency_contact.dart';

/// Local data source for emergency contacts using Hive
class EmergencyLocalDatasource {
  EmergencyLocalDatasource(this._box);
  final Box<dynamic> _box;

  /// Get all contacts
  Future<List<EmergencyContact>> getContacts() async {
    final contacts = <EmergencyContact>[];

    for (final key in _box.keys) {
      final data = _box.get(key);
      if (data != null) {
        contacts.add(EmergencyContact.fromJson(
            jsonDecode(data as String) as Map<String, dynamic>,),);
      }
    }

    // Sort by creation date
    contacts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return contacts;
  }

  /// Get contact by ID
  Future<EmergencyContact?> getContactById(String id) async {
    final data = _box.get(id);
    if (data == null) return null;
    return EmergencyContact.fromJson(
        jsonDecode(data as String) as Map<String, dynamic>,);
  }

  /// Get primary contact
  Future<EmergencyContact?> getPrimaryContact() async {
    final allContacts = await getContacts();
    try {
      return allContacts.firstWhere((c) => c.isPrimary);
    } catch (_) {
      return allContacts.isNotEmpty ? allContacts.first : null;
    }
  }

  /// Save contact
  Future<void> saveContact(EmergencyContact contact) async {
    await _box.put(contact.id, jsonEncode(contact.toJson()));
  }

  /// Delete contact
  Future<void> deleteContact(String id) async {
    await _box.delete(id);
  }

  /// Set primary contact
  Future<void> setPrimaryContact(String id) async {
    final contacts = await getContacts();

    for (final contact in contacts) {
      final updated = contact.copyWith(
        isPrimary: contact.id == id,
        updatedAt: DateTime.now(),
      );
      await saveContact(updated);
    }
  }
}
