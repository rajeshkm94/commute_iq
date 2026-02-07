import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/custom_card.dart';
import '../../../../shared/widgets/custom_textfield.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/state_widgets.dart';

/// Emergency contact model
class EmergencyContact {
  EmergencyContact({
    required this.id,
    required this.name,
    required this.phone,
    this.relationship,
    this.isPrimary = false,
  });
  final String id;
  final String name;
  final String phone;
  final String? relationship;
  final bool isPrimary;

  EmergencyContact copyWith({
    String? name,
    String? phone,
    String? relationship,
    bool? isPrimary,
  }) {
    return EmergencyContact(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      relationship: relationship ?? this.relationship,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }
}

/// Emergency contacts provider
class EmergencyContactsNotifier extends StateNotifier<List<EmergencyContact>> {
  EmergencyContactsNotifier() : super([]);

  void addContact(EmergencyContact contact) {
    state = [...state, contact];
  }

  void updateContact(EmergencyContact contact) {
    state = state.map((c) => c.id == contact.id ? contact : c).toList();
  }

  void removeContact(String id) {
    state = state.where((c) => c.id != id).toList();
  }

  void setPrimary(String id) {
    state = state.map((c) => c.copyWith(isPrimary: c.id == id)).toList();
  }
}

final emergencyContactsProvider =
    StateNotifierProvider<EmergencyContactsNotifier, List<EmergencyContact>>(
  (ref) => EmergencyContactsNotifier(),
);

/// Emergency contacts page
class EmergencyContactsPage extends ConsumerStatefulWidget {
  const EmergencyContactsPage({super.key});

  @override
  ConsumerState<EmergencyContactsPage> createState() =>
      _EmergencyContactsPageState();
}

class _EmergencyContactsPageState extends ConsumerState<EmergencyContactsPage> {
  @override
  Widget build(BuildContext context) {
    final contacts = ref.watch(emergencyContactsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Contacts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddContactDialog,
            tooltip: 'Add Contact',
          ),
        ],
      ),
      body:
          contacts.isEmpty ? _buildEmptyState() : _buildContactsList(contacts),
      floatingActionButton: contacts.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: _triggerSOS,
              icon: const Icon(Icons.emergency),
              label: const Text('Test SOS'),
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            )
          : null,
    );
  }

  Widget _buildEmptyState() {
    return EmptyState(
      icon: Icons.emergency,
      title: 'No Emergency Contacts',
      message: 'Add contacts who will be notified in case of an emergency.',
      action: PrimaryButton(
        text: 'Add Contact',
        onPressed: _showAddContactDialog,
        icon: Icons.add,
        width: 200,
      ),
    );
  }

  Widget _buildContactsList(List<EmergencyContact> contacts) {
    return ListView(
      padding: const EdgeInsets.all(AppConstants.screenPadding),
      children: [
        // SOS Info Card
        CustomCard(
          backgroundColor: AppColors.error.withValues(alpha: 0.1),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.emergency_share,
                      color: AppColors.error,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'SOS Feature',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'In case of emergency or crash detection, your primary contact will be notified with your location.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        Text(
          'Your Contacts',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),

        ...contacts.map(
          (contact) => _ContactCard(
            contact: contact,
            onEdit: () => _showEditContactDialog(contact),
            onDelete: () => _deleteContact(contact),
            onSetPrimary: () => ref
                .read(emergencyContactsProvider.notifier)
                .setPrimary(contact.id),
            onCall: () => _callContact(contact),
            onMessage: () => _messageContact(contact),
          ),
        ),
      ],
    );
  }

  void _showAddContactDialog() {
    _showContactDialog(null);
  }

  void _showEditContactDialog(EmergencyContact contact) {
    _showContactDialog(contact);
  }

  void _showContactDialog(EmergencyContact? contact) {
    final nameController = TextEditingController(text: contact?.name ?? '');
    final phoneController = TextEditingController(text: contact?.phone ?? '');
    final relationshipController =
        TextEditingController(text: contact?.relationship ?? '');
    final formKey = GlobalKey<FormState>();
    final isEditing = contact != null;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: const EdgeInsets.all(AppConstants.screenPadding),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEditing ? 'Edit Contact' : 'Add Contact',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 24),
                CustomTextField(
                  controller: nameController,
                  label: 'Name',
                  hint: 'Contact name',
                  prefixIcon: const Icon(Icons.person),
                  validator: Validators.name,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: phoneController,
                  label: 'Phone Number',
                  hint: '+91 XXXXX XXXXX',
                  prefixIcon: const Icon(Icons.phone),
                  keyboardType: TextInputType.phone,
                  validator: Validators.phone,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: relationshipController,
                  label: 'Relationship (Optional)',
                  hint: 'e.g., Spouse, Parent, Friend',
                  prefixIcon: const Icon(Icons.people),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: PrimaryButton(
                        text: 'Cancel',
                        onPressed: () => Navigator.pop(context),
                        isOutlined: true,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: PrimaryButton(
                        text: isEditing ? 'Update' : 'Add',
                        onPressed: () {
                          if (formKey.currentState!.validate()) {
                            final newContact = EmergencyContact(
                              id: contact?.id ??
                                  DateTime.now()
                                      .millisecondsSinceEpoch
                                      .toString(),
                              name: nameController.text.trim(),
                              phone: phoneController.text.trim(),
                              relationship:
                                  relationshipController.text.trim().isNotEmpty
                                      ? relationshipController.text.trim()
                                      : null,
                              isPrimary: contact?.isPrimary ?? false,
                            );

                            if (isEditing) {
                              ref
                                  .read(emergencyContactsProvider.notifier)
                                  .updateContact(newContact);
                            } else {
                              ref
                                  .read(emergencyContactsProvider.notifier)
                                  .addContact(newContact);
                            }
                            Navigator.pop(context);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _deleteContact(EmergencyContact contact) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Contact?'),
        content: Text('Remove ${contact.name} from emergency contacts?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      ref.read(emergencyContactsProvider.notifier).removeContact(contact.id);
    }
  }

  Future<void> _callContact(EmergencyContact contact) async {
    final uri = Uri.parse('tel:${contact.phone}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _messageContact(EmergencyContact contact) async {
    final uri = Uri.parse('sms:${contact.phone}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void _triggerSOS() {
    final contacts = ref.read(emergencyContactsProvider);
    final primary = contacts.firstWhere(
      (c) => c.isPrimary,
      orElse: () => contacts.first,
    );

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.emergency, color: AppColors.error),
            SizedBox(width: 12),
            Text('SOS Test'),
          ],
        ),
        content: Text(
          'This is a test. In a real emergency, ${primary.name} would be notified with your current location.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

/// Contact card widget
class _ContactCard extends StatelessWidget {
  const _ContactCard({
    required this.contact,
    required this.onEdit,
    required this.onDelete,
    required this.onSetPrimary,
    required this.onCall,
    required this.onMessage,
  });
  final EmergencyContact contact;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onSetPrimary;
  final VoidCallback onCall;
  final VoidCallback onMessage;

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: contact.isPrimary
                      ? AppColors.error.withValues(alpha: 0.1)
                      : Theme.of(context).colorScheme.surfaceContainerHighest,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.person,
                  color: contact.isPrimary ? AppColors.error : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          contact.name,
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        if (contact.isPrimary) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.error.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'PRIMARY',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: AppColors.error,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 10,
                                  ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      contact.phone,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (contact.relationship != null)
                      Text(
                        contact.relationship!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.color
                                  ?.withValues(alpha: 0.7),
                            ),
                      ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'primary':
                      onSetPrimary();
                      break;
                    case 'edit':
                      onEdit();
                      break;
                    case 'delete':
                      onDelete();
                      break;
                  }
                },
                itemBuilder: (context) => [
                  if (!contact.isPrimary)
                    const PopupMenuItem(
                      value: 'primary',
                      child: Row(
                        children: [
                          Icon(Icons.star_outline, size: 20),
                          SizedBox(width: 8),
                          Text('Set as Primary'),
                        ],
                      ),
                    ),
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 20),
                        SizedBox(width: 8),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline,
                            size: 20, color: AppColors.error,),
                        SizedBox(width: 8),
                        Text('Delete',
                            style: TextStyle(color: AppColors.error,),),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onCall,
                  icon: const Icon(Icons.call, size: 18),
                  label: const Text('Call'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onMessage,
                  icon: const Icon(Icons.message, size: 18),
                  label: const Text('Message'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
