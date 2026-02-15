import 'package:flutter/material.dart';
import '../constants.dart';
import '../widgets/custom_button.dart';
import 'package:flutter/services.dart';

class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({Key? key}) : super(key: key);

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  // MobileScannerController scannerController = MobileScannerController();

  Future<void> _mockScan() async {
    // Mocking a successful scan for demonstration
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ProductDetailScreen(barcode: "123456789")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Barkod Tarayıcı", style: AppTextStyles.heading),
        backgroundColor: Colors.transparent,
      ),
      body: Stack(
        children: [
            // Scanner View Placeholder
            Center(
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.primary, width: 2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text("Kamera Açılıyor...", style: AppTextStyles.body),
                  )
                ),
            ),
            
            Positioned(
              bottom: 40,
              left: 20,
              right: 20,
              child: CustomButton(
                label: "Simüle Et: Barkod Oku", 
                onTap: _mockScan,
              ),
            )
        ],
      ),
    );
  }
}

class ProductDetailScreen extends StatelessWidget {
  final String barcode;
  const ProductDetailScreen({Key? key, required this.barcode}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Ürün Detayı", style: AppTextStyles.subheading),
        backgroundColor: Colors.transparent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: Colors.grey[800],
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Center(child: Icon(Icons.image, size: 50, color: Colors.grey)),
            ),
            const SizedBox(height: 16),
            Text("Protein Bar (Çikolatalı)", style: AppTextStyles.heading),
            Text("Barkod: $barcode", style: AppTextStyles.body.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.redAccent),
              ),
              child: Column(
                children: [
                   Row(
                     children: [
                       Icon(Icons.warning, color: Colors.redAccent),
                       const SizedBox(width: 8),
                       Text("AI Uyarısı", style: AppTextStyles.subheading.copyWith(color: Colors.redAccent)),
                     ],
                   ),
                   const SizedBox(height: 8),
                   Text(
                     "Bu üründe yüksek miktarda Maltitol (tatlandırıcı) var. Şişkinlik yapabilir. Alternatif olarak Şekersiz Fıstık Ezmesi öneririm.",
                     style: AppTextStyles.body,
                   ),
                ],
              ),
            ),
            const SizedBox(height: 24),
             CustomButton(label: "Yine de Ekle", onTap: () {
               Navigator.pop(context);
               Navigator.pop(context);
             }),
          ],
        ),
      ),
    );
  }
}
