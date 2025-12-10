import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ancora/providers/auth_provider.dart';

class ManagerOverrideDialog extends ConsumerStatefulWidget {
  final String action;
  final String? reason;
  
  const ManagerOverrideDialog({
    super.key,
    required this.action,
    this.reason,
  });

  @override
  ConsumerState<ManagerOverrideDialog> createState() => _ManagerOverrideDialogState();
}

class _ManagerOverrideDialogState extends ConsumerState<ManagerOverrideDialog> {
  final _nameController = TextEditingController();
  String _pin = '';
  String _reason = '';
  bool _isLoading = false;
  String? _error;
  final _reasonController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _reason = widget.reason ?? '';
    _reasonController.text = _reason;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  void _onNumberPressed(String number) {
    if (_pin.length < 4) {
      setState(() {
        _pin += number;
        _error = null;
      });

      // Auto-submit when 4 digits entered and reason is provided
      if (_pin.length == 4 && _reason.isNotEmpty) {
        _submitOverride();
      }
    }
  }

  void _onBackspace() {
    if (_pin.isNotEmpty) {
      setState(() {
        _pin = _pin.substring(0, _pin.length - 1);
        _error = null;
      });
    }
  }

  void _onClear() {
    setState(() {
      _pin = '';
      _error = null;
    });
  }

  Future<void> _submitOverride() async {
    final name = _nameController.text.trim();
    
    if (name.isEmpty) {
      setState(() {
        _error = 'Please enter manager name';
      });
      return;
    }
    
    if (_pin.length != 4) {
      setState(() {
        _error = 'Please enter a 4-digit PIN';
      });
      return;
    }

    if (_reason.isEmpty) {
      setState(() {
        _error = 'Please provide a reason';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    final success = await ref.read(authProvider.notifier).requestManagerOverride(name, _pin);

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop({
        'approved': true,
        'reason': _reason,
        'managerName': name,
        'pin': _pin,
      });
    } else {
      setState(() {
        _error = 'Invalid manager credentials';
        _pin = '';
        _isLoading = false;
      });
    }
  }

  Widget _buildPinDot(int index) {
    final isFilled = index < _pin.length;
    return Container(
      width: 16,
      height: 16,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isFilled ? const Color(0xFF6C5DD3) : Colors.transparent,
        border: Border.all(
          color: _error != null ? Colors.red : const Color(0xFF6C5DD3),
          width: 2,
        ),
      ),
    );
  }

  Widget _buildNumberButton(String number) {
    return InkWell(
      onTap: _isLoading ? null : () => _onNumberPressed(number),
      borderRadius: BorderRadius.circular(40),
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey.shade300, width: 2),
        ),
        child: Center(
          child: Text(
            number,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w500,
              color: Color(0xFF1E1E2D),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: _isLoading ? null : onPressed,
      borderRadius: BorderRadius.circular(40),
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey.shade300, width: 2),
        ),
        child: Center(
          child: Icon(
            icon,
            size: 24,
            color: const Color(0xFF6C5DD3),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        width: 450,
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              children: [
                const Icon(
                  Icons.shield,
                  color: Color(0xFF6C5DD3),
                  size: 32,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Manager Override Required',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E1E2D),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Action: ${widget.action}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop({'approved': false}),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Manager Name field
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Manager Name *',
                hintText: 'Enter manager name',
                prefixIcon: const Icon(Icons.person),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF6C5DD3), width: 2),
                ),
              ),
              onChanged: (value) => setState(() => _error = null),
            ),
            const SizedBox(height: 16),

            // Reason field
            TextField(
              controller: _reasonController,
              decoration: InputDecoration(
                labelText: 'Reason *',
                hintText: 'Enter reason for this action',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF6C5DD3), width: 2),
                ),
              ),
              maxLines: 2,
              onChanged: (value) => setState(() => _reason = value),
            ),
            const SizedBox(height: 24),

            // PIN label
            const Text(
              'Manager PIN',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E1E2D),
              ),
            ),
            const SizedBox(height: 12),

            // PIN Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                4,
                (index) => _buildPinDot(index),
              ),
            ),
            const SizedBox(height: 12),

            // Error message
            SizedBox(
              height: 20,
              child: _error != null
                  ? Text(
                      _error!,
                      style: const TextStyle(
                        color: Colors.red,
                        fontSize: 12,
                      ),
                    )
                  : null,
            ),
            const SizedBox(height: 20),

            // Loading indicator
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.only(bottom: 20),
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Color(0xFF6C5DD3),
                  ),
                ),
              ),

            // Number pad
            SizedBox(
              width: 240,
              child: Column(
                children: [
                  // Row 1-3
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildNumberButton('1'),
                      _buildNumberButton('2'),
                      _buildNumberButton('3'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Row 4-6
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildNumberButton('4'),
                      _buildNumberButton('5'),
                      _buildNumberButton('6'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Row 7-9
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildNumberButton('7'),
                      _buildNumberButton('8'),
                      _buildNumberButton('9'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Row Clear-0-Backspace
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildActionButton(
                        icon: Icons.clear,
                        onPressed: _onClear,
                      ),
                      _buildNumberButton('0'),
                      _buildActionButton(
                        icon: Icons.backspace_outlined,
                        onPressed: _onBackspace,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Submit button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (_pin.length == 4 && _reason.isNotEmpty && !_isLoading)
                    ? _submitOverride
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C5DD3),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Approve',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
