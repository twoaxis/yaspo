import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/tenant_service.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/input/themed_input_field.dart';
import 'package:yaspo_mobile/util/payment_formatters.dart';

class BillingScreen extends StatefulWidget {
  const BillingScreen({super.key, this.isOrganization = false});
  final bool isOrganization;

  @override
  State<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends State<BillingScreen> {
  Map<String, dynamic>? billing;
  bool loading = true;
  final TenantService _tenantService = GetIt.I<TenantService>();

  @override
  void initState() {
    super.initState();
    _fetchBilling();
  }

  Future<void> _fetchBilling() async {
    setState(() => loading = true);
    try {
      var data = await _tenantService.getBillingInfo();
      setState(() => billing = data);
    } catch (e) {
      if (!context.mounted) return;
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to load billing info")),
      );
    } finally {
      if (context.mounted) setState(() => loading = false);
    }
  }

  void _updateCard() {
    var nameController = TextEditingController();
    var numberController = TextEditingController();
    var expiryController = TextEditingController();
    var cvvController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Update Payment Method", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            ThemedInputField(
              controller: nameController, 
              labelText: "Cardholder Name", 
              hintText: "Mohamed Eldahtoury", 
              textInputAction: TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
              ],
            ),
            const SizedBox(height: 10),
            ThemedInputField(
              controller: numberController, 
              labelText: "Card Number", 
              hintText: "1234123412341234", 
              keyboardType: TextInputType.number, 
              textInputAction: TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(16),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: ThemedInputField(
                  controller: expiryController, 
                  labelText: "Expiry (MM/YYYY)", 
                  hintText: "06/2026", 
                  textInputAction: TextInputAction.next,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9/]')),
                    LengthLimitingTextInputFormatter(7),
                    ExpiryDateFormatter(),
                  ],
                )),
                const SizedBox(width: 10),
                Expanded(child: ThemedInputField(
                  controller: cvvController, 
                  labelText: "CVV", 
                  hintText: "123", 
                  obscureText: true, 
                  keyboardType: TextInputType.number, 
                  textInputAction: TextInputAction.done,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(3),
                  ],
                )),
              ],
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              text: "Save Card",
              onPressed: () async {
                try {
                  await _tenantService.updateCard({
                    "cardHolderName": nameController.text.trim(),
                    "cardNumber": numberController.text.trim(),
                    "expiry": expiryController.text.trim(),
                    "cvv": cvvController.text.trim(),
                  });
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  _fetchBilling();
                } catch (e) {
                  debugPrint(e.toString());
                }
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _changePlan() {
    var plans = widget.isOrganization 
        ? ["STARTER", "GROWTH", "ENTERPRISE"] 
        : ["BASIC", "PRO", "PREMIUM"];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Change Plan"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: plans.map((p) => ListTile(
            title: Text(p),
            selected: billing?['plan'] == p,
            onTap: () async {
              try {
                await _tenantService.changePlan(p);
                if (!context.mounted) return;
                Navigator.pop(context);
                _fetchBilling();
              } catch (e) {
                debugPrint(e.toString());
              }
            },
          )).toList(),
        ),
      ),
    );
  }

  void _cancelSubscription() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Cancel Subscription"),
        content: const Text("Are you sure? Your subscription will remain active until the end of the period."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("No")),
          TextButton(
            onPressed: () async {
              try {
                await _tenantService.cancelSubscription();
                if (!context.mounted) return;
                Navigator.pop(context);
                _fetchBilling();
              } catch (e) {
                debugPrint(e.toString());
              }
            },
            child: const Text("Yes, Cancel", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Billing")),
      body: loading 
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSection(
                  title: "Subscription",
                  children: [
                    _buildInfoRow("Current Plan", billing?['plan'] ?? 'N/A'),
                    _buildInfoRow("Status", billing?['status'] ?? 'N/A', 
                      color: billing?['status'] == 'CANCELED' ? Colors.red : Colors.green),
                    _buildInfoRow("Next Billing", billing?['nextBillingDate']?.toString().split('T')[0] ?? 'N/A'),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(child: PrimaryButton(text: "Change Plan", onPressed: _changePlan)),
                    if (billing?['status'] != 'CANCELED') ...[
                      const SizedBox(width: 10),
                      Expanded(child: PrimaryButton(text: "Cancel", onPressed: _cancelSubscription, danger: true)),
                    ]
                  ],
                ),
                const SizedBox(height: 30),
                _buildSection(
                  title: "Payment Method",
                  children: [
                    _buildInfoRow("Card", "${billing?['cardBrand'] ?? 'Card'} •••• ${billing?['last4'] ?? '••••'}"),
                    _buildInfoRow("Expires", billing?['cardExpiry'] ?? 'N/A'),
                    _buildInfoRow("Holder", billing?['cardHolderName'] ?? 'N/A'),
                  ],
                ),
                const SizedBox(height: 20),
                PrimaryButton(text: "Update Card", onPressed: _updateCard),
              ],
            ),
          ),
    );
  }

  Widget _buildSection({required String title, required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
