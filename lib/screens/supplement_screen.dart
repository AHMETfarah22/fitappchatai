import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../constants.dart';
import '../widgets/custom_button.dart';

class SupplementScreen extends StatefulWidget {
  const SupplementScreen({Key? key}) : super(key: key);

  @override
  State<SupplementScreen> createState() => _SupplementScreenState();
}

class _SupplementScreenState extends State<SupplementScreen> {
  // Data Model: List of Maps { 'name': 'Creatine', 'time': '08:00', 'isTaken': false }
  List<Map<String, dynamic>> _supplements = [];
  
  // Stacks Data (Still static for now, could be dynamic later)
  final List<Map<String, dynamic>> _stacks = [
    {
      "title": "Sabah Paketi",
      "items": ["Multivitamin", "Omega 3", "D3"],
      "icon": 0xeeb2, // Icons.wb_sunny_rounded
      "color": 0xFFFFD700 // Gold
    },
    {
      "title": "Antrenman Öncesi",
      "items": ["Kreatin", "Beta-Alanine", "Caffeine"],
      "icon": 0xeb43, // Icons.fitness_center_rounded
      "color": 0xFFEF5350 // Red
    },
    {
      "title": "Uyku Modu",
      "items": ["ZMA", "Magnezyum"],
      "icon": 0xf202, // Icons.nightlight_rounded
      "color": 0xFF7E57C2 // Purple
    }
  ];

  @override
  void initState() {
    super.initState();
    _loadSupplements();
  }

  Future<void> _loadSupplements() async {
    final prefs = await SharedPreferences.getInstance();
    // Reset 'isTaken' if it's a new day (simple check)
    String lastOpenDate = prefs.getString('last_supplement_date') ?? "";
    String today = DateTime.now().toIso8601String().substring(0, 10);
    
    List<String> list = prefs.getStringList('supplements') ?? [];
    List<Map<String, dynamic>> loaded = [];

    if (list.isEmpty) {
      // Default initial data
      loaded = [
        {'name': 'Multivitamin', 'time': '08:30', 'isTaken': false},
        {'name': 'Kreatin', 'time': '17:00', 'isTaken': false},
        {'name': 'Magnezyum', 'time': '22:30', 'isTaken': false},
      ];
      _saveSupplements(loaded); // Save initially
    } else {
      for (var s in list) {
        loaded.add(jsonDecode(s));
      }
    }

    // Reset daily status
    if (lastOpenDate != today) {
      for (var s in loaded) {
        s['isTaken'] = false;
      }
      prefs.setString('last_supplement_date', today);
      _saveSupplements(loaded);
    }

    setState(() {
      _supplements = loaded;
    });
  }

  Future<void> _saveSupplements(List<Map<String, dynamic>> list) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> strList = list.map((e) => jsonEncode(e)).toList();
    await prefs.setStringList('supplements', strList);
  }

  void _toggleSupplement(int index) {
    setState(() {
      _supplements[index]['isTaken'] = !_supplements[index]['isTaken'];
    });
    _saveSupplements(_supplements);
  }

  void _addSupplement(String name, String time, {bool closeDialog = true}) {
    setState(() {
      _supplements.add({'name': name, 'time': time, 'isTaken': false});
      // Sort by time
      _supplements.sort((a, b) => a['time'].compareTo(b['time']));
    });
    _saveSupplements(_supplements);
    if (closeDialog) {
      Navigator.pop(context); // Close dialog
    }
  }

  void _deleteSupplement(int index) {
    setState(() {
      _supplements.removeAt(index);
    });
    _saveSupplements(_supplements);
  }

  void _showAddDialog() {
    String name = "";
    String time = "08:00";
    TimeOfDay selectedTime = const TimeOfDay(hour: 8, minute: 0);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text("Yeni Takviye Ekle", style: AppTextStyles.subheading),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: "Takviye Adı (Örn: Whey)",
                  labelStyle: TextStyle(color: AppColors.textSecondary),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.surfaceLight)),
                  focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.primary)),
                ),
                onChanged: (val) => name = val,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                   Text("Saat: ${selectedTime.format(context)}", style: AppTextStyles.body),
                  const Spacer(),
                  TextButton(
                    onPressed: () async {
                      final TimeOfDay? t = await showTimePicker(
                        context: context,
                        initialTime: selectedTime,
                      );
                      if (t != null) {
                        setState(() {
                          selectedTime = t;
                           time = "${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}";
                        });
                      }
                    },
                    child: const Text("Seç", style: TextStyle(color: AppColors.primary)),
                  )
                ],
              )
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("İptal", style: TextStyle(color: AppColors.textSecondary)),
            ),
            TextButton(
              onPressed: () {
                if (name.isNotEmpty) {
                  _addSupplement(name, time);
                }
              },
              child: const Text("Ekle", style: TextStyle(color: AppColors.primary)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Takviye Takip", style: AppTextStyles.heading),
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: () { _showAddDialog(); }, 
            icon: const Icon(Icons.add, color: AppColors.primary)
          )
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTimelineSection(),
            const SizedBox(height: 28),
            Text("Önerilen Paketler", style: AppTextStyles.subheading.copyWith(
              color: AppColors.textPrimary,
            )),
            const SizedBox(height: 14),
            _buildStacksSection(),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineSection() {
    // Separate taken and not taken
    var taken = _supplements.where((e) => e['isTaken'] == true).toList();
    
    // Sort logic handled in add, but just in case
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.primary.withOpacity(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: const Icon(Icons.timeline_rounded, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 10),
              Text("Günlük Rutin", style: AppTextStyles.subheading.copyWith(
                color: AppColors.textPrimary,
              )),
              const Spacer(),
              Text("${taken.length}/${_supplements.length}", 
                style: AppTextStyles.bodySmall)
            ],
          ),
          const SizedBox(height: 20),
          
          if (_supplements.isEmpty)
             const Padding(
               padding: EdgeInsets.all(16.0),
               child: Center(child: Text("Henüz takviye eklenmemiş.\nSağ üstten + ile ekle.", textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary))),
             )
          else ...[
             // List items directly from _supplements so indices match
             ListView.builder(
               shrinkWrap: true,
               physics: const NeverScrollableScrollPhysics(),
               itemCount: _supplements.length,
               itemBuilder: (context, index) {
                 var item = _supplements[index];
                 // Determine if this is the 'next' item (first not taken)
                 // Or better logic: The first item that is NOT taken is the "Next" one.
                 bool isActuallyNext = false;
                 try {
                   var firstNotTaken = _supplements.firstWhere((e) => !e['isTaken']);
                   if (firstNotTaken == item) isActuallyNext = true;
                 } catch (e) {
                   // All taken
                 }

                 return _buildTimelineItem(index, item['time'], item['name'], item['isTaken'], isNext: isActuallyNext);
               },
             )
          ]
        ],
      ),
    );
  }

  Widget _buildTimelineItem(int index, String time, String title, bool isDone,
      {bool isNext = false}) {
    // Dismissible wrapper to allow deleting
    return Dismissible(
      key: UniqueKey(), // Use unique key for list items being removed
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(AppRadius.md)
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (direction) {
        _deleteSupplement(index);
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: InkWell(
          onTap: () => _toggleSupplement(index),
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Row(
             crossAxisAlignment: CrossAxisAlignment.center, 
            children: [
              // Time + dot column
              SizedBox(
                width: 52,
                child: Column(
                  children: [
                    Text(
                      time,
                      style: AppTextStyles.body.copyWith(
                        color: isDone
                            ? AppColors.textSecondary
                            : (isNext ? AppColors.primary : AppColors.textPrimary),
                        fontWeight: isNext ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    if (isNext && !isDone)
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.4),
                              blurRadius: 6,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDone 
                        ? AppColors.success.withOpacity(0.1) 
                        : (isNext ? AppColors.primary.withOpacity(0.08) : Colors.transparent),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: isNext && !isDone
                        ? Border.all(color: AppColors.primary.withOpacity(0.3))
                        : Border.all(color: Colors.transparent),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: AppTextStyles.body.copyWith(
                            color: isDone
                                ? AppColors.textSecondary.withOpacity(0.7)
                                : AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                            decoration:
                                isDone ? TextDecoration.lineThrough : null,
                          ),
                        ),
                      ),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: isDone
                          ? const Icon(Icons.check_circle_rounded,
                              key: ValueKey('done'),
                              color: AppColors.success, size: 22)
                          : Icon(Icons.circle_outlined,
                              key: const ValueKey('not_done'),
                              color: isNext ? AppColors.primary : AppColors.textSecondary, size: 22),
                      ),
                    ],
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStacksSection() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: _stacks.map((stack) {
          // Add margin
          return Padding(
            padding: const EdgeInsets.only(right: 14),
            child: _buildStackCard(
              stack['title'],
              (stack['items'] as List<dynamic>).map((e) => e.toString()).toList(),
              // Safe retrieving icon data
               IconData(stack['icon'] is int ? stack['icon'] : 0, 
               fontFamily: 'MaterialIcons'),
              Color(stack['color'] is int ? stack['color'] : 0xFFFFFFFF),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildStackCard(
      String title, List<String> items, IconData icon, Color color) {
    return Container(
      width: 175,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(title,
                      style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 12))), 
            ],
          ),
          const SizedBox(height: 12),
          // Limit items shown in card
          ...items.take(3).map((e) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(e,
                            style: AppTextStyles.bodySmall.copyWith(fontSize: 11), overflow: TextOverflow.ellipsis)),
                  ],
                ),
              )),
          if(items.length > 3) 
              Padding(
                padding: const EdgeInsets.only(left: 13, top: 2),
                child: Text("+${items.length - 3} daha", style: AppTextStyles.bodySmall.copyWith(fontSize: 10, color: AppColors.textSecondary))
              ),

          const SizedBox(height: 12),
          InkWell(
            onTap: () {
               // Fix: Don't call Navigator.pop because we aren't in a dialog
               // Add supplements without closing anything
               for(var item in items) {
                 _addSupplement(item, "09:00", closeDialog: false); // Default time
               }
               ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                 content: Text("$title paketi eklendi!"), 
                 duration: const Duration(milliseconds: 1500),
                 backgroundColor: color.withOpacity(0.8)
               ));
            },
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.08),
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(color: color.withOpacity(0.2)),
              ),
              child: Text("Hepsini Ekle",
                  style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w600)),
            ),
          )
        ],
      ),
    );
  }
}
