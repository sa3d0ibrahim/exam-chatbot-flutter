import 'package:flutter/material.dart';
import '../constants.dart';

class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الاشتراك'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(AppConstants.primaryColor),
                    Color(AppConstants.secondaryColor),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                children: [
                  Icon(Icons.star_rounded, size: 48, color: Colors.white),
                  SizedBox(height: 12),
                  Text('Premium',
                      style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                  SizedBox(height: 8),
                  Text('استمتع بكل المميزات',
                      style: TextStyle(color: Colors.white70, fontSize: 16)),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Free plan
            _buildPlanCard(
              title: 'مجاني',
              price: '0 ج',
              period: 'للأبد',
              features: [
                'شات نصي غير محدود',
                'حفظ المحادثات',
                '❌ رفع ملفات وصور',
                '❌ الامتحانات',
                '❌ الاختبارات',
              ],
              isCurrentPlan: true,
              isPremium: false,
              onTap: null,
            ),

            const SizedBox(height: 16),

            // Premium plan
            _buildPlanCard(
              title: 'Premium',
              price: '49 ج',
              period: 'شهرياً',
              features: [
                '✅ شات نصي غير محدود',
                '✅ رفع صور وملفات',
                '✅ تحليل PDF و Word',
                '✅ كل الامتحانات',
                '✅ اختبارات تفاعلية',
              ],
              isCurrentPlan: false,
              isPremium: true,
              onTap: () => _showContactDialog(context),
            ),

            const SizedBox(height: 24),

            Text(
              'للاشتراك تواصل معنا على واتساب',
              style:
                  TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanCard({
    required String title,
    required String price,
    required String period,
    required List<String> features,
    required bool isCurrentPlan,
    required bool isPremium,
    required VoidCallback? onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Color(AppConstants.cardColor),
        borderRadius: BorderRadius.circular(20),
        border: isPremium
            ? Border.all(color: Color(AppConstants.primaryColor), width: 2)
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
                if (isPremium)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Color(AppConstants.primaryColor),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('الأفضل',
                        style: TextStyle(fontSize: 12, color: Colors.white)),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(price,
                    style: const TextStyle(
                        fontSize: 32, fontWeight: FontWeight.bold)),
                const SizedBox(width: 4),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(period,
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.6))),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...features.map((f) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(f, style: const TextStyle(fontSize: 15)),
                )),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isPremium
                      ? Color(AppConstants.primaryColor)
                      : Color(AppConstants.surfaceColor),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  isCurrentPlan ? 'خطتك الحالية' : 'اشترك الآن',
                  style: TextStyle(
                      fontSize: 16,
                      color: isPremium ? Colors.white : Colors.white60),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showContactDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('الاشتراك في Premium'),
        content: const Text(
            'تواصل معنا على واتساب لتفعيل الاشتراك\n\nسعر الاشتراك: 49 جنيه شهرياً'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('تواصل معنا'),
          ),
        ],
      ),
    );
  }
}
