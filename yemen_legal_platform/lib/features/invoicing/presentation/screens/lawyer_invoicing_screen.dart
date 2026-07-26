import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../dashboard/presentation/screens/main_layout.dart';

class LawyerInvoicingScreen extends StatefulWidget {
  const LawyerInvoicingScreen({super.key});

  @override
  State<LawyerInvoicingScreen> createState() => _LawyerInvoicingScreenState();
}

class _LawyerInvoicingScreenState extends State<LawyerInvoicingScreen> {
  final List<Map<String, dynamic>> _invoices = [
    {'id': '#INV-2026-001', 'client': 'شركة الأمل للتجارة', 'amount': '450,000 ريال', 'status': 'مدفوعة', 'date': '2026-07-20', 'gateway': 'الكريمي'},
    {'id': '#INV-2026-002', 'client': 'مؤسسة السعيد القابضة', 'amount': '1,200,000 ريال', 'status': 'معلقة', 'date': '2026-07-22', 'gateway': 'جوالي'},
    {'id': '#INV-2026-003', 'client': 'محمد عبدالله القاضي', 'amount': '250,000 ريال', 'status': 'متأخرة', 'date': '2026-06-15', 'gateway': 'نقداً'},
    {'id': '#INV-2026-004', 'client': 'شركة اليمن للصناعة', 'amount': '850,000 ريال', 'status': 'مدفوعة', 'date': '2026-07-24', 'gateway': 'جيب'},
  ];

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header & Action
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('الإدارة المالية والفواتير', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.textHeading)),
                    SizedBox(height: 4),
                    Text('متابعة الإيرادات، المدفوعات عبر القنوات اليمنية، وإصدار الفواتير الرسمية', style: TextStyle(color: AppTheme.textSubtitle, fontSize: 13)),
                  ],
                ),
                GoldGradientButton(
                  text: 'إنشاء فاتورة جديدة',
                  icon: Icons.add_rounded,
                  onPressed: () => _showNewInvoiceModal(context),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Metric Highlight Cards
            _buildMetricsGrid(),
            const SizedBox(height: 28),
            // Analytics Chart & Gateway Distribution
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: _buildRevenueChartCard()),
                const SizedBox(width: 24),
                Expanded(flex: 2, child: _buildGatewayDistributionCard()),
              ],
            ),
            const SizedBox(height: 28),
            // Invoices Table
            _buildInvoicesTable(),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsGrid() {
    return GridView.count(
      crossAxisCount: 4,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 2.2,
      children: const [
        _MetricCard(title: 'إجمالي الإيرادات المحصلة', amount: '2,750,000 ر.ي', subtitle: '+18% عن الشهر الماضي', color: AppTheme.successGreen, icon: Icons.trending_up_rounded),
        _MetricCard(title: 'الرصيد المعلق (غير المحصل)', amount: '1,200,000 ر.ي', subtitle: '3 فواتير مستحقة', color: AppTheme.warningAmber, icon: Icons.hourglass_top_rounded),
        _MetricCard(title: 'رسوم الضرائب والرسوم', amount: '275,000 ر.ي', subtitle: '10% ضريبة خدمات', color: AppTheme.goldPrimary, icon: Icons.account_balance_wallet_rounded),
        _MetricCard(title: 'صافي الأرباح التشغيلية', amount: '2,475,000 ر.ي', subtitle: 'بعد خصم المصاريف', color: AppTheme.successGreen, icon: Icons.savings_rounded),
      ],
    );
  }

  Widget _buildRevenueChartCard() {
    return GlassmorphicCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('تحليل الإيرادات الشهرية', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textHeading)),
          const SizedBox(height: 20),
          SizedBox(
            height: 260,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 3000,
                barTouchData: BarTouchData(enabled: true),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        const months = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو'];
                        if (value.toInt() >= 0 && value.toInt() < months.length) {
                          return Text(months[value.toInt()], style: const TextStyle(color: AppTheme.textSubtitle, fontSize: 11));
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: [
                  _makeBarGroup(0, 1200),
                  _makeBarGroup(1, 1500),
                  _makeBarGroup(2, 1800),
                  _makeBarGroup(3, 1400),
                  _makeBarGroup(4, 2200),
                  _makeBarGroup(5, 2500),
                  _makeBarGroup(6, 2800),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  BarChartGroupData _makeBarGroup(int x, double y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          gradient: AppTheme.goldGradient,
          width: 16,
          borderRadius: BorderRadius.circular(6),
        ),
      ],
    );
  }

  Widget _buildGatewayDistributionCard() {
    return GlassmorphicCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('توزيع المدفوعات عبر القنوات اليمنية', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textHeading)),
          const SizedBox(height: 20),
          SizedBox(
            height: 260,
            child: PieChart(
              PieChartData(
                sectionsSpace: 4,
                centerSpaceRadius: 40,
                sections: [
                  PieChartSectionData(color: AppTheme.goldPrimary, value: 45, title: 'الكريمي\n45%', radius: 60, titleStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.bgPrimary)),
                  PieChartSectionData(color: Colors.blueAccent, value: 25, title: 'جوالي\n25%', radius: 55, titleStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
                  PieChartSectionData(color: Colors.teal, value: 15, title: 'جيب\n15%', radius: 50, titleStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
                  PieChartSectionData(color: Colors.purpleAccent, value: 10, title: 'فلوسك\n10%', radius: 45, titleStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
                  PieChartSectionData(color: Colors.orange, value: 5, title: 'نقداً\n5%', radius: 40, titleStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInvoicesTable() {
    return GlassmorphicCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('سجل الفواتير الصادرة', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textHeading)),
          const SizedBox(height: 16),
          Table(
            columnWidths: const {
              0: FlexColumnWidth(1.5),
              1: FlexColumnWidth(2.5),
              2: FlexColumnWidth(2),
              3: FlexColumnWidth(1.5),
              4: FlexColumnWidth(1.5),
              5: FlexColumnWidth(1.5),
            },
            children: [
              const TableRow(
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: AppTheme.goldBorder))),
                children: [
                  Padding(padding: EdgeInsets.all(12), child: Text('رقم الفاتورة', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.goldPrimary))),
                  Padding(padding: EdgeInsets.all(12), child: Text('اسم الموكل / العميل', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.goldPrimary))),
                  Padding(padding: EdgeInsets.all(12), child: Text('المبلغ', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.goldPrimary))),
                  Padding(padding: EdgeInsets.all(12), child: Text('طريقة الدفع', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.goldPrimary))),
                  Padding(padding: EdgeInsets.all(12), child: Text('الحالة', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.goldPrimary))),
                  Padding(padding: EdgeInsets.all(12), child: Text('الإجراءات', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.goldPrimary))),
                ],
              ),
              ..._invoices.map((inv) => TableRow(
                decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppTheme.cardBorder))),
                children: [
                  Padding(padding: const EdgeInsets.all(12), child: Text(inv['id'], style: const TextStyle(color: AppTheme.textBody))),
                  Padding(padding: const EdgeInsets.all(12), child: Text(inv['client'], style: const TextStyle(color: AppTheme.textHeading, fontWeight: FontWeight.w600))),
                  Padding(padding: const EdgeInsets.all(12), child: Text(inv['amount'], style: const TextStyle(color: AppTheme.textBody))),
                  Padding(padding: const EdgeInsets.all(12), child: Text(inv['gateway'], style: const TextStyle(color: AppTheme.textSubtitle))),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: inv['status'] == 'مدفوعة' ? AppTheme.successGreen.withAlpha(30) : inv['status'] == 'معلقة' ? AppTheme.warningAmber.withAlpha(30) : AppTheme.errorRed.withAlpha(30),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        inv['status'],
                        style: TextStyle(
                          color: inv['status'] == 'مدفوعة' ? AppTheme.successGreen : inv['status'] == 'معلقة' ? AppTheme.warningAmber : AppTheme.errorRed,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: IconButton(
                      icon: const Icon(Icons.picture_as_pdf_rounded, color: AppTheme.goldPrimary, size: 20),
                      onPressed: () => showDialog(
                        context: context,
                        builder: (context) => DynamicPDFModal(
                          title: 'فاتورة رسمية ${inv['id']}',
                          documentUrl: '',
                          onPrint: () {},
                          onExport: () {},
                        ),
                      ),
                    ),
                  ),
                ],
              )),
            ],
          ),
        ],
      ),
    );
  }

  void _showNewInvoiceModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.bgSecondary,
        title: const Text('إنشاء فاتورة قانونية جديدة', style: TextStyle(color: AppTheme.textHeading)),
        content: SizedBox(
          width: 500,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const TextField(decoration: InputDecoration(labelText: 'اسم العميل / الموكل')),
              const SizedBox(height: 12),
              const TextField(decoration: InputDecoration(labelText: 'قيمة الأتعاب أو الخدمات (ر.ي)')),
              const SizedBox(height: 12),
              const TextField(decoration: InputDecoration(labelText: 'وصف الخدمات القانونية')),
              const SizedBox(height: 20),
              GoldGradientButton(
                text: 'حفظ وإصدار الفاتورة وتصدير PDF',
                icon: Icons.check_rounded,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String amount;
  final String subtitle;
  final Color color;
  final IconData icon;

  const _MetricCard({required this.title, required this.amount, required this.subtitle, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return GlassmorphicCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontSize: 12, color: AppTheme.textSubtitle, fontWeight: FontWeight.w600)),
              Icon(icon, color: color, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Text(amount, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textHeading)),
          const SizedBox(height: 4),
          Text(subtitle, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
