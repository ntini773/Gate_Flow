
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/database_service.dart';
import '../../models/out_pass_model.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class TicketAnalyticsScreen extends StatefulWidget {
  @override
  _TicketAnalyticsScreenState createState() => _TicketAnalyticsScreenState();
}

class _TicketAnalyticsScreenState extends State<TicketAnalyticsScreen> {
  final DatabaseService _db = DatabaseService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Ticket Analytics & Management", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        iconTheme: IconThemeData(color: Colors.black),
        elevation: 0,
      ),
      body: StreamBuilder<List<OutPassModel>>(
        stream: _db.getAllPasses(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text("No Tickets Found"));
          }

          final allPasses = snapshot.data!;
          // Analytics Calculation
          final today = DateTime.now();
          final ticketsToday = allPasses.where((p) {
             final d = p.createdAt.toDate();
             return d.year == today.year && d.month == today.month && d.day == today.day;
          }).toList();
          
          final int openedToday = ticketsToday.length;
          // Rough approximation: "Closed" means returned_to_hostel
          final int closedToday = ticketsToday.where((p) => p.status == 'returned_to_hostel').length;

          return SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Stats Row
                Row(
                  children: [
                    Expanded(child: _buildStatCard("Tickets Today", "$openedToday", Colors.blue)),
                    SizedBox(width: 10),
                    Expanded(child: _buildStatCard("Closed Today", "$closedToday", Colors.green)),
                  ],
                ),
                SizedBox(height: 20),
                Text("Last 7 Days Trend", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(height: 10),
                Container(
                  height: 200,
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                  child: _buildWeeklyChart(allPasses),
                ),
                SizedBox(height: 20),
                // Active/Unclosed Tickets Section
                _buildSectionHeader("Active Tickets (Unclosed)"),
                SizedBox(height: 10),
                ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: allPasses.where((p) => p.status != 'returned_to_hostel').length,
                  itemBuilder: (context, index) {
                    final activePasses = allPasses.where((p) => p.status != 'returned_to_hostel').toList();
                    if (activePasses.isEmpty) return Text("No active tickets.");
                    return _buildTicketTile(activePasses[index], isHighlited: true);
                  },
                ),
                SizedBox(height: 20),

                _buildSectionHeader("All Tickets"),
                SizedBox(height: 10),
                ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: allPasses.length,
                  itemBuilder: (context, index) {
                    return _buildTicketTile(allPasses[index]);
                  },
                )
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold));
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withOpacity(0.5))),
      child: Column(
        children: [
           Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
           Text(title, style: TextStyle(fontSize: 14, color: Colors.grey[700])),
        ],
      ),
    );
  }

  Widget _buildWeeklyChart(List<OutPassModel> passes) {
    // Basic Bar Chart Implementation
    // Calculate counts for last 7 days
    List<BarChartGroupData> barGroups = [];
    final now = DateTime.now();
    
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final count = passes.where((p) {
        final d = p.createdAt.toDate();
        return d.year == date.year && d.month == date.month && d.day == date.day;
      }).length;
      
      barGroups.add(
        BarChartGroupData(
          x: 6 - i, 
          barRods: [BarChartRodData(toY: count.toDouble(), color: Colors.blue, width: 14, borderRadius: BorderRadius.circular(4))]
        )
      );
    }

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: (barGroups.map((g) => g.barRods[0].toY).reduce((a, b) => a > b ? a : b) + 5),
        barTouchData: BarTouchData(enabled: false),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, getTitlesWidget: (val, meta) {
               // specific logic to show Day abbreviation (M, T, W etc)
               return Text("D${val.toInt()}", style: TextStyle(fontSize: 10)); 
            }),
          ),
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barGroups: barGroups,
      )
    );
  }

  Widget _buildTicketTile(OutPassModel pass, {bool isHighlited = false}) {
    return Card(
      elevation: isHighlited ? 4 : 1,
      color: isHighlited ? Colors.blue.withOpacity(0.05) : Colors.white,
      margin: EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text("Ref: ${pass.id.substring(0, 5)}..."),
        subtitle: Text("${pass.destination} - ${pass.status.toUpperCase()}"),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
             IconButton(
               icon: Icon(Icons.edit, color: Colors.blue),
               onPressed: () => _showManualOverrideDialog(pass),
             ),
             IconButton(
               icon: Icon(Icons.delete, color: Colors.red),
               onPressed: () => _deleteTicket(pass),
             ),
          ],
        ),
      ),
    );
  }

  void _showManualOverrideDialog(OutPassModel pass) {
    String selectedStatus = pass.status;
    final List<String> statuses = ['pending', 'departed_hostel', 'departed_campus', 'returned_to_campus', 'returned_to_hostel'];
    
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text("Manual Status Override"),
              content: DropdownButton<String>(
                value: statuses.contains(selectedStatus) ? selectedStatus : null,
                hint: Text("Select Status"),
                isExpanded: true,
                items: statuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (val) => setState(() => selectedStatus = val!),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
                ElevatedButton(
                  onPressed: () async {
                     final authProvider = Provider.of<AppAuthProvider>(context, listen: false);
                     final adminId = authProvider.firebaseUser?.uid ?? 'unknown_admin';
                     await _db.forceUpdatePassStatus(passId: pass.id, newStatus: selectedStatus, adminId: adminId);
                     Navigator.pop(context);
                     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Status Overridden")));
                  },
                  child: Text("Update"),
                )
              ],
            );
          }
        );
      }
    );
  }

  void _deleteTicket(OutPassModel pass) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Delete Ticket?"),
        content: Text("This action cannot be undone. Are you sure?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await _db.deletePass(pass.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Ticket Deleted")));
            },
            child: Text("Delete"),
          )
        ],
      )
    );
  }
}
