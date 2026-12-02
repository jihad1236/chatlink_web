import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/app_asset_icon.dart';
import '../../providers/wallet_provider.dart';

class TransferPointsDialog extends StatefulWidget {
  final String? preselectedRecipient;

  const TransferPointsDialog({super.key, this.preselectedRecipient});

  static Future<void> show(BuildContext context, {String? preselectedRecipient}) {
    return showDialog(
      context: context,
      builder: (_) => TransferPointsDialog(preselectedRecipient: preselectedRecipient),
    );
  }

  @override
  State<TransferPointsDialog> createState() => _TransferPointsDialogState();
}

class _TransferPointsDialogState extends State<TransferPointsDialog> {
  late final TextEditingController _recipientController;
  final TextEditingController _amountController = TextEditingController(text: '100');
  final TextEditingController _noteController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isProcessing = false;

  final List<String> _quickRecipients = ['Priya Sharma', 'Swapnil', 'Yash', 'Ananya', 'Aisha'];

  @override
  void initState() {
    super.initState();
    _recipientController = TextEditingController(text: widget.preselectedRecipient ?? 'Priya Sharma');
  }

  @override
  void dispose() {
    _recipientController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _handleTransfer() async {
    if (!_formKey.currentState!.validate()) return;
    final wallet = context.read<WalletProvider>();
    final amount = int.tryParse(_amountController.text) ?? 0;

    if (amount > wallet.pointsBalance) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Insufficient points for this transfer!')),
      );
      return;
    }

    setState(() => _isProcessing = true);
    await Future.delayed(const Duration(milliseconds: 600));

    final success = await wallet.transferPoints(
      recipientName: _recipientController.text.trim(),
      points: amount,
      note: _noteController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isProcessing = false);

    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Successfully transferred $amount Points to ${_recipientController.text.trim()}!'),
          backgroundColor: AppConstants.primaryPink,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final wallet = context.watch<WalletProvider>();

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: isDark ? const Color(0xFF1B0F2A) : Colors.white,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.send_rounded, color: AppConstants.primaryPink, size: 22),
                        SizedBox(width: 8),
                        Text('Transfer Points', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Send points to your matches for extended calls or appreciation.',
                  style: TextStyle(fontSize: 12, color: isDark ? Colors.white60 : Colors.black54),
                ),
                const SizedBox(height: 16),

                // Current Points Balance Banner
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF27153D) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Your Available Balance:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                      Text(
                        '${wallet.pointsBalance} Points',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppConstants.primaryPink, fontSize: 14),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Quick Recipient Pills
                const Text('Quick Select Recipient', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _quickRecipients.map((name) {
                      final isSelected = _recipientController.text == name;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(name, style: TextStyle(fontSize: 11, color: isSelected ? Colors.white : null)),
                          selected: isSelected,
                          selectedColor: AppConstants.primaryPink,
                          onSelected: (val) {
                            if (val) setState(() => _recipientController.text = name);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),

                // Recipient Name Field
                TextFormField(
                  controller: _recipientController,
                  decoration: InputDecoration(
                    labelText: 'Recipient Name or User ID',
                    prefixIcon: const Icon(Icons.person_outline, size: 18),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter recipient name' : null,
                ),
                const SizedBox(height: 12),

                // Amount Field
                TextFormField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Points to Transfer',
                    prefixIcon: const Icon(Icons.monetization_on_outlined, size: 18, color: Colors.amber),
                    suffixText: 'Pts',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  ),
                  validator: (v) {
                    final val = int.tryParse(v ?? '');
                    if (val == null || val <= 0) return 'Enter a valid amount';
                    if (val > wallet.pointsBalance) return 'Exceeds balance (${wallet.pointsBalance} Pts)';
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                // Note Field (optional)
                TextFormField(
                  controller: _noteController,
                  decoration: InputDecoration(
                    labelText: 'Optional message / note',
                    prefixIcon: const Padding(
                      padding: EdgeInsets.all(12),
                      child: AppAssetIcon(AppIcons.chat, size: 18),
                    ),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  ),
                ),
                const SizedBox(height: 20),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: _isProcessing ? null : _handleTransfer,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstants.primaryPink,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: _isProcessing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Text(
                            'Confirm Transfer',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
