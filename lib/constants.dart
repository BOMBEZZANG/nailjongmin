import 'package:flutter/material.dart';

const Color primaryColor = Color(0xFF4A90E2);
const Color secondaryColor = Color(0xFF8E9AAF);
const Color favoriteColor = Color(0xFFEC4899);

Color getPrimaryColor(bool isDarkMode) {
  return isDarkMode ? Color(0xFF8E9AAF) : Color(0xFF4A90E2);
}

final Map<int, String> reverseRoundMapping = {
  1: '2016년 7월',
  2: '2016년 4월',
  3: '2016년 1월',
  4: '2015년 10월',
  5: '2015년 7월',
  6: '2015년 4월',
  7: '2014년 11월',
};


String examSessionToRoundName(dynamic examVal) {
  int? intVal = (examVal is int) ? examVal : int.tryParse(examVal.toString());
  return reverseRoundMapping[intVal] ?? '기타';
}


final List<String> categories = [
  '공중위생학',
  '피부학',
  '공중위생법규',
  '화장품학',
  '네일 개론',
  '네일미용 기술'
];