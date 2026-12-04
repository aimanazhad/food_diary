import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'add_food_page.dart';

class EditFoodPage extends StatelessWidget {
  final QueryDocumentSnapshot<Map<String, dynamic>> meal;

  const EditFoodPage({
    super.key,
    required this.meal,
  });

  @override
  Widget build(BuildContext context) {
    return AddFoodPage(meal: meal);
  }
}