import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/widgets/layout/main_scaffold.dart';
import '../../../../shared/widgets/common/error_display.dart';
import '../../../../shared/widgets/common/loading_widget.dart';
import '../../../../shared/widgets/common/empty_state.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/providers/auth_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_animations.dart';
import '../../../../core/network/http_client.dart';
import '../../../../core/constants/app_constants.dart';
import '../providers/staff_provider.dart';

class StaffManagementScreen extends StatefulWidget {
  const StaffManagementScreen({super.key});

  @override
  State<StaffManagementScreen> createState() => _StaffManagementScreenState();
}

class _StaffManagementScreenState extends State<StaffManagementScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      final firmId = auth.currentFirm?['id'] as int?;
      context.read<StaffProvider>().fetchStaff(firmId: firmId);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;

    return MainScaffold(
      title: l.leadLawyerStaffManagement,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: l.commonSearch,
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                    ),
                    onChanged: (v) => setState(() => _searchQuery = v),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () => _showInviteDialog(context),
                  icon: const Icon(Icons.person_add_rounded),
                  label: Text(l.leadLawyerInviteStaff),
                ),
              ],
            ),
          ),
          Expanded(
            child: Consumer<StaffProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) return const LoadingWidget();
                if (provider.error != null) {
                  return ErrorDisplay(
                    message: provider.error!,
                    onRetry: () {
                      final auth = context.read<AuthProvider>();
                      provider.fetchStaff(firmId: auth.currentFirm?['id'] as int?);
                    },
                  );
                }

                final staff = provider.staff.where((m) {
                  if (_searchQuery.isEmpty) return true;
                  final q = _searchQuery.toLowerCase();
                  return m.fullName.toLowerCase().contains(q) ||
                      m.email.toLowerCase().contains(q) ||
                      m.roleName.contains(q);
                }).toList();

                if (staff.isEmpty) {
                  return EmptyState(
                    icon: Icons.people_outline,
                    title: _searchQuery.isNotEmpty ? 'لا يوجد موظفون بهذا الاسم' : 'لا يوجد موظفون بعد',
                    actionLabel: _searchQuery.isEmpty ? l.leadLawyerInviteStaff : null,
                    onAction: _searchQuery.isEmpty ? () => _showInviteDialog(context) : null,
                  );
                }

                return RefreshIndicator(
                  onRefresh: () {
                    final auth = context.read<AuthProvider>();
                    return provider.fetchStaff(firmId: auth.currentFirm?['id'] as int?);
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: staff.length,
                    itemBuilder: (context, index) {
                      final member = staff[index];
                      return FadeIn(
                        delayMs: index * 50,
                        child: GlassCard(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: AppTheme.goldColor.withAlpha(25),
                              child: Text(member.fullName.isNotEmpty ? member.fullName[0] : '?', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.goldColor)),
                            ),
                            title: Text(member.fullName, style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(member.roleName, style: TextStyle(fontSize: 12, color: AppTheme.goldColor)),
                                if (member.email.isNotEmpty)
                                  Text(member.email, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                              ],
                            ),
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _showRoleChangeDialog(context, member);
                                } else if (value == 'remove') {
                                  _confirmRemove(context, member);
                                }
                              },
                              itemBuilder: (ctx) => [
                                const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_rounded, size: 18), SizedBox(width: 8), Text('تعديل الصلاحية')])),
                                const PopupMenuItem(value: 'remove', child: Row(children: [Icon(Icons.remove_circle_outline_rounded, size: 18, color: Colors.red), SizedBox(width: 8), Text('إزالة', style: TextStyle(color: Colors.red))])),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _confirmRemove(BuildContext context, StaffMember member) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إزالة عضو'),
        content: Text('هل أنت متأكد من إزالة "${member.fullName}" من الفريق؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(context.l10n.commonCancel)),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await HttpClient().delete('${ApiEndpoints.users}${member.id}/');
                if (context.mounted) {
                  context.read<StaffProvider>().fetchStaff(firmId: context.read<AuthProvider>().currentFirm?['id'] as int?);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('تم إزالة ${member.fullName}'), backgroundColor: Colors.green),
                  );
                }
              } catch (_) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('فشل إزالة العضو'), backgroundColor: Colors.red),
                  );
                }
              }
            },
            child: const Text('إزالة', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showRoleChangeDialog(BuildContext context, StaffMember member) {
    String newRole = member.role;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تعديل الصلاحية'),
        content: DropdownButtonFormField<String>(
          value: newRole,
          decoration: const InputDecoration(labelText: 'الصلاحية', prefixIcon: Icon(Icons.badge_rounded)),
          items: const [
            DropdownMenuItem(value: 'trainee', child: Text('متدرّب')),
            DropdownMenuItem(value: 'lead_lawyer', child: Text('محامي رئيسي')),
            DropdownMenuItem(value: 'engineer', child: Text('مهندس')),
            DropdownMenuItem(value: 'client', child: Text('عميل')),
          ],
          onChanged: (v) => newRole = v ?? newRole,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(context.l10n.commonCancel)),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await HttpClient().patch('${ApiEndpoints.users}${member.id}/', data: {'role': newRole});
                if (context.mounted) {
                  context.read<StaffProvider>().fetchStaff(firmId: context.read<AuthProvider>().currentFirm?['id'] as int?);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تحديث الصلاحية'), backgroundColor: Colors.green));
                }
              } catch (_) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('فشل تحديث الصلاحية'), backgroundColor: Colors.red));
                }
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  String _generatePassword(String email) {
    final prefix = email.split('@')[0];
    if (prefix.length >= 8) return prefix;
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final rng = Random();
    final suffix = List.generate(8 - prefix.length, (_) => chars[rng.nextInt(chars.length)]).join();
    return '$prefix$suffix';
  }

  void _showInviteDialog(BuildContext context) {
    final l = context.l10n;
    final emailController = TextEditingController();
    final nameController = TextEditingController();
    String selectedRole = 'trainee';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.leadLawyerInviteStaff),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: emailController,
              decoration: InputDecoration(
                labelText: l.commonEmail,
                prefixIcon: const Icon(Icons.email_rounded),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'الاسم',
                prefixIcon: Icon(Icons.person_rounded),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: selectedRole,
              decoration: InputDecoration(
                labelText: l.authSelectRole,
                prefixIcon: const Icon(Icons.badge_rounded),
              ),
              items: const [
                DropdownMenuItem(value: 'trainee', child: Text('متدرّب')),
                DropdownMenuItem(value: 'admin_staff', child: Text('موظف إداري')),
                DropdownMenuItem(value: 'engineer', child: Text('مهندس')),
              ],
              onChanged: (v) => selectedRole = v ?? 'trainee',
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.commonCancel)),
          ElevatedButton(
            onPressed: () async {
              final email = emailController.text.trim();
              if (email.isEmpty) return;
              Navigator.pop(ctx);
              try {
                final http = HttpClient();
                final password = _generatePassword(email);
                final firmId = context.read<AuthProvider>().currentFirm?['id'] as int?;
                await http.post(ApiEndpoints.register, data: {
                  'email': email,
                  'name': nameController.text.trim(),
                  'password': password,
                  'password2': password,
                  'role': selectedRole,
                  'firm_id': firmId,
                });
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('تمت إضافة العضو بنجاح (كلمة المرور: $password)'), backgroundColor: Colors.green),
                  );
                  final auth = context.read<AuthProvider>();
                  context.read<StaffProvider>().fetchStaff(firmId: auth.currentFirm?['id'] as int?);
                }
              } on HttpException catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(e.message), backgroundColor: Colors.red),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('حدث خطأ'), backgroundColor: Colors.red),
                  );
                }
              }
            },
            child: Text(l.leadLawyerInviteStaff),
          ),
        ],
      ),
    );
  }
}
