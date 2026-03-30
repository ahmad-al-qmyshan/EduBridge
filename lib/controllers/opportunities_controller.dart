import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:edubridge/models/opportunity_model.dart';

class OpportunitiesController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // The master list of all opportunities
  final _opportunities = <OpportunityModel>[].obs;

  // The list displayed in the UI, which can be filtered
  final filteredOpportunities = <OpportunityModel>[].obs;

  final isLoading = true.obs;

  // --- Filter Observables ---
  final RxnString selectedRegion = RxnString();
  final RxnString selectedField = RxnString();
  final RxnString selectedType = RxnString();

  final Map<String, List<String>> saudiRegions = {
    'Riyadh': ['Riyadh', 'Al Kharj', 'Ad Diriyah', 'Al Majmaah', 'Wadi Ad Dawasir'],
    'Makkah': ['Makkah', 'Jeddah', 'Taif', 'Rabigh', 'Al Qunfudhah'],
    'Eastern': ['Dammam', 'Al Khobar', 'Dhahran', 'Al Ahsa', 'Jubail', 'Khafji'],
    'Asir': ['Abha', 'Khamis Mushait', 'Muhayil', 'Bisha', 'Majardah', 'Rijal Alma'],
    'Madinah': ['Madinah', 'Yanbu', 'Al Ula'],
    'Tabuk': ['Tabuk', 'NEOM', 'Tayma'],
    'Qassim': ['Buraidah', 'Unaizah', 'Ar Rass'],
    'Hail': ['Hail'],
    'Jazan': ['Jazan', 'Sabya', 'Abu Arish'],
    'Najran': ['Najran', 'Sharurah'],
    'Al Baha': ['Al Baha', 'Baljurashi'],
    'Northern Borders': ['Arar', 'Turaif', 'Rafha'],
    'Al Jouf': ['Sakaka', 'Qurayyat']
  };

  // To keep track of the search text
  String _searchText = '';

  @override
  void onInit() {
    super.onInit();
    fetchOpportunities();
  }

  Future<void> fetchOpportunities() async {
    try {
      isLoading.value = true;
      final snapshot = await _firestore
          .collection('Opportunities')
          .where('isActive', isEqualTo: true)
          .get();

      final List<OpportunityModel> opportunitiesList = [];
      for (final doc in snapshot.docs) {
        try {
          opportunitiesList.add(OpportunityModel.fromMap(doc.data(), doc.id));
        } catch (e) {
          // This will catch any parsing errors for a single document
          // and allow the rest of the list to load.
          debugPrint('Error parsing opportunity with ID ${doc.id}: $e');
        }
      }

      _opportunities.assignAll(opportunitiesList);
      filteredOpportunities.assignAll(opportunitiesList); // Initially, show all
    } catch (e) {
      Get.snackbar(
        "Error".tr,
        "Failed to load opportunities: $e",
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void search(String query) {
    _searchText = query;
    applyFilters();
  }

  void applyFilters() {
    List<OpportunityModel> tempFiltered = List.from(_opportunities);

    // 1. Filter by search text
    if (_searchText.isNotEmpty) {
      final lowerCaseQuery = _searchText.toLowerCase();
      tempFiltered = tempFiltered.where((opp) {
        bool matchesTitle = opp.title.toLowerCase().contains(lowerCaseQuery);
        bool matchesCompany = opp.companyName.toLowerCase().contains(lowerCaseQuery); 
        return matchesTitle || matchesCompany;
      }).toList();
    }

    // 2. Filter by Region
    if (selectedRegion.value != null) {
      final regionCities = saudiRegions[selectedRegion.value];
      if (regionCities != null) {
        tempFiltered = tempFiltered.where((opp) => regionCities.contains(opp.location)).toList();
      }
    }

    // 3. Filter by Field (Major)
    if (selectedField.value != null) {
      tempFiltered = tempFiltered.where((opp) => opp.major == selectedField.value).toList();
    }

    // 4. Filter by Type
    if (selectedType.value != null) {
      tempFiltered = tempFiltered.where((opp) => opp.type == selectedType.value).toList();
    }

    filteredOpportunities.assignAll(tempFiltered);
  }

  void clearFilters() {
    selectedRegion.value = null;
    selectedField.value = null;
    selectedType.value = null;
    _searchText = '';
    applyFilters();
  }
}