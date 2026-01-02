import 'package:flutter/material.dart';

class InstantEarningsDetailsPage extends StatelessWidget {
  const InstantEarningsDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFE082), // Light Yellow
      appBar: AppBar(
        backgroundColor: const Color(0xFF193C8D),
        title: const Text("Weekly Earnings"),
        centerTitle: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            color: const Color(0xFFFFC107),
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Column(
              children: const [
                Text("25 May to 31 May",
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black)),
                SizedBox(height: 10),
                Text(
                  "Total Instant Earnings",
                  style: TextStyle(fontSize: 14),
                ),
                SizedBox(height: 5),
                Text("₹0",
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    )),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(12.0),
            child: Text(
              "Note: Earnings shown is provisional & subject to verification, reconciliation & TDS deduction at the end of every month",
              style: TextStyle(fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text("Daily Details",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text("0 consultations",
                  style: TextStyle(fontSize: 14, fontStyle: FontStyle.italic)),
            ),
          ),
          const Expanded(
            child: Center(
              child: Text(
                "No consultation for selected period.",
                style: TextStyle(fontSize: 14),
              ),
            ),
          )
        ],
      ),
    );
  }
}
