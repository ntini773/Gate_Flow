import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/database_service.dart';
import '../models/visitor_pass_model.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import 'visitor_pass_request_screen.dart';
import 'visitor_detail_screen.dart';

class VisitorDashboardScreen extends StatelessWidget {
  final DatabaseService _db = DatabaseService();

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AppAuthProvider>(context);
    final user = authProvider.firebaseUser;

    if (user == null)
      return Scaffold(body: Center(child: Text("Please Login")));

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppTheme.backgroundLight,
        appBar: AppBar(
          title: Text("Visitor Passes"),
          flexibleSpace: Container(decoration: BoxDecoration(gradient: AppTheme.sunsetGradient)),
          bottom: TabBar(
            indicatorColor: AppTheme.accentSecondary,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            indicatorWeight: 3,
            tabs: [
              Tab(text: "ACTIVE"),
              Tab(text: "HISTORY"),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: AppTheme.accentPrimary,
          icon: Icon(Icons.add),
          label: Text("New Pass"),
          onPressed:
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => VisitorPassRequestScreen()),
              ),
        ),
        body: StreamBuilder<List<VisitorPassModel>>(
          stream: _db.getUserVisitorPasses(user.uid),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(child: Text("Error: ${snapshot.error}"));
            }
            if (!snapshot.hasData)
              return Center(child: CircularProgressIndicator());

            final allPasses = snapshot.data!;
            final activePasses =
                allPasses
                    .where(
                      (p) => p.status == 'created' || p.status == 'checked_in',
                    )
                    .toList();
            final historyPasses =
                allPasses
                    .where(
                      (p) => p.status != 'created' && p.status != 'checked_in',
                    )
                    .toList();

            return TabBarView(
              children: [
                _buildPassList(context, activePasses, true),
                _buildPassList(context, historyPasses, false),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildPassList(
    BuildContext context,
    List<VisitorPassModel> passes,
    bool isActive,
  ) {
    if (passes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isActive ? Icons.confirmation_number_outlined : Icons.history,
              size: 60,
              color: Colors.grey[300],
            ),
            SizedBox(height: 16),
            Text(
              isActive ? "No active visitor passes" : "No pass history found",
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 80),
      itemCount: passes.length,
      itemBuilder: (context, index) {
        final pass = passes[index];
        return _buildModernPassCard(context, pass);
      },
    );
  }

  Widget _buildModernPassCard(BuildContext context, VisitorPassModel pass) {
    final dateFormat = DateFormat('MMM d, h:mm a');
    final dateStr = dateFormat.format(pass.plannedEntryTime.toDate());

    Color statusColor = Colors.grey;
    IconData statusIcon = Icons.help;
    
    switch (pass.status) {
      case 'created':
        statusColor = Colors.blue;
        statusIcon = Icons.qr_code;
        break;
      case 'checked_in':
        statusColor = Colors.green;
        statusIcon = Icons.login;
        break;
      case 'checked_out':
        statusColor = Colors.purple;
        statusIcon = Icons.logout;
        break;
      case 'expired':
        statusColor = Colors.orange;
        statusIcon = Icons.timer_off;
        break;
      case 'cancelled':
        statusColor = Colors.red;
        statusIcon = Icons.cancel;
        break;
    }

    return Card(
      elevation: 3,
      margin: EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => VisitorDetailScreen(pass: pass)),
        ),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(statusIcon, color: statusColor, size: 30),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pass.visitorName,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryDark,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "Arrival: $dateStr",
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                    SizedBox(height: 8),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        pass.status.toUpperCase(),
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
