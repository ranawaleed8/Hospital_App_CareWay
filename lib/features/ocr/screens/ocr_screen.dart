import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_project/features/pharmacy/screens/product_details_screen.dart';
import 'package:g_project/features/pharmacy/widgets/product_row_widget.dart';
import '../providers/ocr_provider.dart';
import '../providers/medicine_provider.dart';

class OcrScreen extends ConsumerStatefulWidget {
  final File image;

  const OcrScreen({super.key, required this.image});

  @override
  ConsumerState<OcrScreen> createState() => _OcrScreenState();
}

class _OcrScreenState extends ConsumerState<OcrScreen> {
  bool _startOcr = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFFFFFF),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF11699C),
        title: const Text(
          "طلب الروشتة",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,

        leading: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 20,
          ),
        ),
      ),

      body:
          !_startOcr
              ? Padding(
                padding: const EdgeInsets.all(30),
                child: Column(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(widget.image, fit: BoxFit.contain),
                      ),
                    ),
                    SizedBox(height: 10),
                    Center(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          setState(() {
                            _startOcr = true;
                          });
                        },
                        icon: const Icon(
                          Icons.scanner,
                          color: Colors.white,
                          size: 25,
                        ),
                        label: const Text(
                          "اقرأ الروشتة",
                          style: const TextStyle(
                            color: Color(0xffffffff),
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF11699C),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 40,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              )
              : _buildOcrResult(context),
    );
  }

  Widget _buildOcrResult(BuildContext context) {
    final ocrAsync = ref.watch(ocrProvider(widget.image));

    return ocrAsync.when(
      data: (lines) {
        final medicineAsync = ref.watch(medicineProvider(lines));
        return medicineAsync.when(
          data: (meds) {
            if (meds.isEmpty) {
              return const Center(child: Text("لم يتم العثور على أدوية."));
            }
            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: ListView.separated(
                itemCount: meds.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) => ProductDetailsScreen(
                                productId: meds[index].id,
                              ),
                        ),
                      );
                    },
                    child: ProductRowWidget(product: meds[index]),
                  );
                },
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text("خطأ أثناء جلب الأدوية: $e")),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text("خطأ أثناء قراءة الصورة: $e")),
    );
  }
}

// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:g_project/features/ocr/widgets/medicine_list_widget.dart';
// import 'package:g_project/features/pharmacy/screens/product_details_screen.dart';
// import 'package:g_project/features/pharmacy/widgets/product_row_widget.dart';
// import 'package:image_picker/image_picker.dart';
// import '../providers/ocr_provider.dart';
// import '../providers/medicine_provider.dart';
//
// class OcrScreen extends ConsumerStatefulWidget {
//   final File image;
//
//   const OcrScreen({super.key, required this.image});
//
//   @override
//   ConsumerState<OcrScreen> createState() => _OcrScreenState();
// }
//
// class _OcrScreenState extends ConsumerState<OcrScreen> {
//   @override
//   Widget build(BuildContext context) {
//     final ocrAsync = ref.watch(ocrProvider(widget.image));
//
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         title: const Text("الادوية في الروشتة"),
//         centerTitle: true,
//       ),
//       body: ocrAsync.when(
//         data: (lines) {
//           final medicineAsync = ref.watch(medicineProvider(lines));
//           return medicineAsync.when(
//             data: (meds) {
//               return Padding(
//                 padding: const EdgeInsets.all(8.0),
//                 child: ListView.separated(
//                   itemCount: meds.length,
//                   separatorBuilder:
//                       (context, index) => const SizedBox(height: 10),
//                   itemBuilder: (context, index) {
//                     return GestureDetector(
//                       onTap: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder:
//                                 (_) => ProductDetailsScreen(
//                                   productId: meds[index].id,
//                                 ),
//                           ),
//                         );
//                       },
//                       child: ProductRowWidget(product: meds[index]),
//                     );
//                   },
//                 ),
//               );
//             },
//             loading: () => const Center(child: CircularProgressIndicator()),
//             error: (e, _) => Center(child: Text("Erroor: $e")),
//           );
//         },
//         loading: () => const Center(child: CircularProgressIndicator()),
//         error: (e, _) => Center(child: Text("Errorr: $e")),
//       ),
//     );
//   }
// }
