import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_staff/abstract/tenant_service.dart';
import 'package:yaspo_staff/cubit/user/user_cubit.dart';
import 'package:yaspo_staff/model/tenant/tenant.dart';
import 'package:yaspo_staff/model/user/user.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/ui/app/class_settings/screen/delete_class.dart';
import 'package:yaspo_staff/ui/common/input/custom_text_field.dart';
import 'package:yaspo_staff/ui/common/input/primary_button.dart';
import 'package:yaspo_staff/values/spaces.dart';

class ClassInfo extends StatefulWidget {
  const ClassInfo({super.key});

  @override
  State<ClassInfo> createState() => _ClassInfoState();
}

class _ClassInfoState extends State<ClassInfo> {
  GlobalKey<FormState> formKey = GlobalKey();
  TextEditingController textFieldController = TextEditingController();

  bool isButtonEnabled = false;
  bool isSubmitting = false;

  void checkInput() {
    setState(() {
      isButtonEnabled = textFieldController.text.trim().isNotEmpty;
    });
  }

  Future<void> updateTenant() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => isSubmitting = true);

    try {
      await GetIt.I<TenantService>().updateTenant(
        className: textFieldController.text.trim(),
      );

      if (mounted) {
        final userCubit = context.read<UserCubit>();
        final currentUser = userCubit.state;

        final updatedUser = User(
          tenant: Tenant(
            id: currentUser!.tenant!.id,
            name: textFieldController.text.trim(),
            type: currentUser.tenant!.type,
          ),
          name: currentUser.name,
          email: currentUser.email,
          type: currentUser.type,
          id: currentUser.id,
          permissions: currentUser.permissions,
        );

        userCubit.setUserModel(updatedUser);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Updated tenant successfully'),
            backgroundColor: colorScheme.tertiary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update tenant'),
            backgroundColor: colorScheme.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      setState(() => isSubmitting = false);
    }
  }

  @override
  void initState() {
    textFieldController.addListener(checkInput);
    final user = context.read<UserCubit>().state;
    final tenantName = user?.tenant?.name ?? '';
    textFieldController.text = tenantName;
    super.initState();
  }

  @override
  void dispose() {
    textFieldController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(fullscreenSpacing),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 27),
              Row(
                children: [
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: Icon(
                      Icons.arrow_back,
                      color: colorScheme.onPrimary,
                      size: 25,
                    ),
                  ),
                  Text(
                    'Class Info',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 27),
              const Text("Name:"),
              const SizedBox(height: 5),
              BlocBuilder<UserCubit, User?>(
                builder: (context, state) {
                  return CustomTextField(
                    controller: textFieldController,
                    obscureText: false,
                    textInputAction: TextInputAction.next,
                    hintText: 'Class Name',
                    validator: (input) {
                      if (input == null || input.isEmpty) {
                        return 'Class name is required.';
                      }
                      return null;
                    },
                  );
                },
              ),
              SizedBox(height: 59),
              Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => DeleteClass()),
                    );
                  },
                  child: Text(
                    'Delete class permanently.',
                    style: TextStyle(color: colorScheme.primary, fontSize: 15),
                  ),
                ),
              ),
              Spacer(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(fullscreenSpacing),
        child: PrimaryButton(
          text: isSubmitting ? "Saving..." : "Save Changes",
          onPressed: updateTenant,
          enabled: isButtonEnabled && !isSubmitting,
        ),
      ),
    );
  }
}
