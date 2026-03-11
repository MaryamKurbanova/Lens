import 'package:flutter/material.dart';

class StealthBillingInfo extends StatelessWidget {
  const StealthBillingInfo({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text('Stealth Billing', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
          SizedBox(height: 10),
          Text(
            'For user discretion, subscription charges can appear as "Growth Tracker" on statements.',
          ),
          SizedBox(height: 6),
          Text('Annual: \$39.99 • Weekly: \$6.99 • 7-day free trial available'),
        ],
      ),
    );
  }
}
