import 'dart:io';
import 'package:path_provider/path_provider.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:just_audio/just_audio.dart';
import 'package:flutter/services.dart';
import 'dart:async'; // StreamSubscription을 위해 추가
import 'dart:typed_data';
import 'database_helper.dart';
import 'home.dart';
import 'constants.dart';
import 'ad_helper.dart';
import 'ad_state.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'config.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

// 학습노트 데이터 (기존과 동일)
final Map<String, Map<String, dynamic>> studyNotes = {
  "1. 감염병의 분류와 특징": {
    'description':
        '''- 감염병은 전파력, 위험도, 관리 필요성에 따라 1급, 2급, 3급 등으로 분류된다.
- 제1급 감염병은 발생 시 즉시 신고해야 하며, 집단 발생 위험이 크다(예: 콜레라, 장티푸스, 세균성이질, 디프테리아).
- 제2급 감염병은 환자 발생 시 24시간 이내 신고가 필요하며, 홍역, 성홍열, 폴리오 등이 포함된다.
- 감염병은 병원체(세균, 바이러스 등)가 인체에 침입하여 발생하는 질환으로, 당뇨병과 같은 대사성 질환은 감염병에 포함되지 않는다.
- 감염병의 관리와 신고 체계는 공중보건에서 매우 중요하다.''',
    'related_questions': [
      {'date': '2016년 4월', 'question_id': 6},
      {'date': '2016년 7월', 'question_id': 1},
      {'date': '2016년 7월', 'question_id': 3},
    ],
  },
  "2. 감염병의 전파경로 및 검역": {
    'description':
        '''- 감염병의 전파경로에는 호흡기계(비말), 경구(음식물, 물), 매개곤충, 직접 접촉 등이 있다.
- 검역은 감염병 유행지역 입국자를 대상으로 감염병 유입을 차단하기 위해 실시하는 강제적 격리 조치이다.
- 감염병의 전파경로를 이해하면 효과적인 예방 및 차단 대책을 수립할 수 있다.''',
    'related_questions': [
      {'date': '2015년 10월', 'question_id': 11},
      {'date': '2015년 10월', 'question_id': 3},
      {'date': '2015년 10월', 'question_id': 5},
      {'date': '2015년 10월', 'question_id': 6},
    ],
  },
  "3. 감염병의 감염 경로와 예방": {
    'description':
        '''- 감염병은 병원체가 인체에 침입하여 발생하며, 감염 경로에 따라 예방 방법이 달라진다.
- 폐흡충(폐디스토마)은 주로 가재나 민물게 등 갑각류를 날로 섭취할 때 감염된다. 이는 폐흡충의 유충이 갑각류에 기생하기 때문이다.
- 각 감염병의 감염 경로를 이해하면 적절한 예방 수칙(예: 익혀 먹기, 위생 관리 등)을 실천할 수 있다.
- 감염병 예방을 위해서는 감염 경로 차단, 위생적인 식품 관리, 올바른 조리법 등이 중요하다.''',
    'related_questions': [
      {'date': '2015년 7월', 'question_id': 5},
    ],
  },
  "4. 감염병 매개체와 질병": {
    'description':
        '''- 파리는 주로 장내 감염병(아메바성 이질, 장티푸스, 콜레라 등)을 매개한다.
- 발진티푸스는 이가 매개하는 질환으로, 파리와는 관련이 없다.
- 감염병은 다양한 매개체(모기, 진드기, 이 등)에 의해 전파될 수 있다.
- 각 감염병은 특정 매개체와 연결되어 있으므로, 매개체 관리가 감염병 예방의 핵심이다.
- 예: 양충병(쯔쯔가무시병)은 진드기가 매개한다.''',
    'related_questions': [
      {'date': '2015년 10월', 'question_id': 6},
      {'date': '2016년 4월', 'question_id': 3},
    ],
  },
  "5. 질병 발생의 3대 요소": {
    'description':
        '''- 질병 발생에는 병인(질병 원인체), 숙주(감염될 수 있는 사람 또는 동물), 환경(외부 요인)이 상호작용한다.
- 이 세 요소가 모두 충족될 때 질병이 발생할 수 있다.
- 질병 예방 및 관리에서는 이 세 요소 중 하나라도 차단하는 것이 중요하다.''',
    'related_questions': [
      {'date': '2015년 7월', 'question_id': 2},
    ],
  },
  "6. 역학의 개념": {
    'description':
        '''- 역학은 인간 집단을 대상으로 질병의 발생과 원인을 탐구하는 학문이다.
- 개인이 아닌 집단 단위로 질병의 분포와 원인, 경과를 분석한다.''',
    'related_questions': [
      {'date': '2016년 4월', 'question_id': 2},
    ],
  },
  "7. 미생물의 종류와 병원소": {
    'description':
        '''- 미생물에는 박테리아(세균), 바이러스, 진균(곰팡이, 효모) 등이 포함된다.
- 편모는 미생물의 이동기관이지, 미생물의 종류가 아니다.
- 병원소란 병원체가 자연적으로 존재하고 증식할 수 있는 장소(예: 가축, 보균자, 흙 등)로, 물은 일반적으로 병원소로 간주하지 않는다.''',
    'related_questions': [
      {'date': '2016년 1월', 'question_id': 2},
      {'date': '2016년 4월', 'question_id': 11},
    ],
  },
  "8. 미생물의 분류와 범위": {
    'description':
        '''- 미생물은 현미경으로 관찰 가능한 크기의 생물로, 세균, 곰팡이, 효모 등이 대표적이다.
- 미생물학은 세균, 바이러스, 원충 등 육안으로 관찰이 어려운 미생물을 연구하는 학문이다.
- 원시동물은 다세포의 비교적 큰 동물로, 미생물학의 연구 대상에 포함되지 않는다.
- 바이러스는 크기가 가장 작고, 살아있는 세포 내에서만 증식할 수 있으며, 전자현미경으로만 관찰 가능하다.
- 벼룩 등 곤충류 기생충은 육안으로 관찰할 수 있어 미생물 범주에 포함되지 않는다.''',
    'related_questions': [
      {'date': '2015년 10월', 'question_id': 9},
      {'date': '2015년 7월', 'question_id': 13},
      {'date': '2016년 1월', 'question_id': 13},
      {'date': '2016년 1월', 'question_id': 8},
    ],
  },
  "9. 바이러스와 세균의 차이 및 항생제 감수성": {
    'description':
        '''- 바이러스는 세균과 달리 생명체 내에서만 증식하며, 세균보다 훨씬 작다.
- 바이러스는 항생제에 감수성이 없으며, 항생제는 세균에만 효과가 있다.
- 바이러스성 질환에는 백신이나 항바이러스제가 사용된다.''',
    'related_questions': [
      {'date': '2015년 10월', 'question_id': 9},
      {'date': '2016년 1월', 'question_id': 8},
    ],
  },
  "10. 세균의 생존 전략: 아포(포자) 형성": {
    'description':
        '''- 세균은 불리한 환경(영양 고갈, 건조, 고온 등)에서 생존을 위해 아포(포자)를 형성한다.
- 아포는 매우 강한 내성을 가진 휴면 구조로, 극한 환경에서도 세균이 장기간 생존할 수 있게 한다.
- 협막, 세포벽, 점질층 등은 세균의 일상적인 보호 구조이지만, 아포는 생존을 위한 특수 구조이다.
- 아포의 존재는 소독 및 멸균 과정에서 특별한 주의가 필요함을 의미한다.''',
    'related_questions': [
      {'date': '2015년 7월', 'question_id': 9},
    ],
  },
  "11. 면역의 종류와 특징": {
    'description':
        '''- 면역은 외부 병원체로부터 신체를 보호하는 생체 방어기전이다.
- 자연능동면역: 실제 감염을 통해 체내에서 항체가 생성되는 면역.
- 자연수동면역: 태반이나 모유를 통해 모체의 항체가 자녀에게 전달되는 면역(출생 시 아기가 받는 면역).
- 인공능동면역: 예방접종을 통해 항체가 생성되는 면역.
- 인공수동면역: 외부에서 항체를 직접 주입받아 얻는 면역.''',
    'related_questions': [
      {'date': '2016년 7월', 'question_id': 6},
    ],
  },
  "12. 감염병의 면역과 예방접종": {
    'description':
        '''- 면역은 자연능동면역(자연 감염 후 항체 생성), 인공능동면역(백신 접종), 수동면역(항체 직접 투여)로 구분된다.
- 감염병에 걸린 후 생기는 면역은 자연능동면역이다.
- 예방접종은 인공능동면역의 대표적 방법으로, 출생 직후 B형 간염, 결핵(BCG) 등 다양한 백신이 있다.
- 예방접종은 감염병 예방 및 집단면역 형성에 필수적이다.''',
    'related_questions': [
      {'date': '2015년 7월', 'question_id': 4},
      {'date': '2016년 1월', 'question_id': 6},
      {'date': '2016년 1월', 'question_id': 7},
    ],
  },
  "13. 면역의 종류와 예방접종의 원리": {
    'description':
        '''- 면역은 인체가 병원체에 대항하는 능력으로, 자연면역과 인공면역으로 구분된다.
- 인공 능동면역: 백신 등 항원을 인위적으로 투여하여 인체가 스스로 항체를 생성하는 면역. 예방접종(장티푸스, 결핵, 파상풍 등)이 대표적이다.
- 인공 수동면역: 외부에서 이미 만들어진 항체를 직접 주입하는 방법(예: 면역글로불린 주사).
- 자연 능동면역: 자연 감염 후 인체가 항체를 생성하는 경우.
- 예방접종은 인공 능동면역을 유도하여 감염병 예방에 핵심적 역할을 한다.''',
    'related_questions': [
      {'date': '2015년 7월', 'question_id': 7},
    ],
  },
  "14. 모유수유와 신생아 건강": {
    'description':
        '''- 모유수유는 산모와 신생아 모두에게 건강상 이점이 많다.
- 모유에는 면역세포(림프구, 대식세포 등)가 포함되어 신생아 감염 예방에 효과적이다.
- 초유는 영양분과 면역체가 풍부하므로 반드시 신생아에게 먹여야 한다.
- 모유수유는 수유성 무월경을 유발하여 일시적으로 임신을 예방하는 효과가 있다.''',
    'related_questions': [
      {'date': '2016년 1월', 'question_id': 5},
    ],
  },
  "15. 소독과 멸균의 원리 및 방법": {
    'description':
        '''- 소독은 병원성 미생물을 가능한 한 제거하여 감염 위험을 줄이는 과정이며, 멸균은 모든 미생물을 완전히 제거하는 과정이다.
- 소독 방법에는 물리적(이학적) 소독법(예: 열탕 소독, 자외선 소독, 가열), 화학적 소독법(예: 알코올, 크레졸, 과산화수소 등)이 있다.
- 멸균 방법에는 고압증기멸균(오토클레이브), 건열멸균, 방사선멸균, 간헐멸균법(100℃에서 30분간 가열을 24시간 간격으로 3회 반복) 등이 있다.
- 소독제의 살균 기전은 산화작용(오존, 과산화수소 등) 또는 단백질 변성(알코올, 가열 등)으로 구분된다.
- 소독용 과산화수소의 적정 농도는 2.5~3.5%가 적합하다.
- 자외선 소독기는 빛이 직접 닿는 표면에만 효과가 있으므로, 겹쳐진 물품에는 효과가 없다.
- 금속성 기구 소독에는 70~80% 알코올이 적합하며, 소독 후에는 수분을 닦아내고 녹 방지를 위해 기름칠을 한다.''',
    'related_questions': [
      {'date': '2016년 4월', 'question_id': 10},
      {'date': '2016년 4월', 'question_id': 12},
      {'date': '2016년 4월', 'question_id': 13},
      {'date': '2016년 4월', 'question_id': 14},
      {'date': '2016년 4월', 'question_id': 8},
      {'date': '2016년 4월', 'question_id': 9},
      {'date': '2016년 7월', 'question_id': 10},
      {'date': '2016년 7월', 'question_id': 11},
      {'date': '2016년 7월', 'question_id': 12},
      {'date': '2016년 7월', 'question_id': 13},
      {'date': '2016년 7월', 'question_id': 14},
      {'date': '2016년 7월', 'question_id': 8},
      {'date': '2016년 7월', 'question_id': 9},
    ],
  },
  "16. 소독법의 분류와 특징": {
    'description':
        '''- 소독법은 물리적 소독법과 화학적 소독법으로 구분된다.
- 물리적 소독법: 열(건열 멸균, 고압증기 멸균), 자외선, 끓이기(자비 소독법) 등 물리적 힘을 이용한다.
- 화학적 소독법: 크레졸, 석탄산, 알코올 등 화학약품을 사용한다.
- 각 소독법의 적용 대상, 효과, 한계점을 이해하고 상황에 맞는 방법을 선택해야 한다.''',
    'related_questions': [
      {'date': '2015년 7월', 'question_id': 10},
    ],
  },
  "17. 소독 및 멸균의 적용대상과 방법 선택": {
    'description':
        '''- 금속성 식기, 면류 의류, 도자기 등은 내열성이 약하므로 자비소독법(100℃ 이하의 끓는 물이나 증기)이 적합하다.
- 고온, 건열, 화염멸균, 소각소독 등은 내열성이 강한 물품이나 폐기물에 적합하다.''',
    'related_questions': [
      {'date': '2016년 4월', 'question_id': 12},
    ],
  },
  "18. 다양한 재질 도구의 안전한 소독법": {
    'description':
        '''- 빗, 브러시 등 다양한 재질의 도구는 고온, 강한 화학약품 사용 시 손상될 수 있다.
- 세제로 세척한 후 자외선 소독기를 사용하는 방법이 재질에 관계없이 안전하고 효과적이다.
- 도구의 재질 특성을 고려한 소독법 선택이 위생 관리에서 매우 중요하다.''',
    'related_questions': [
      {'date': '2015년 7월', 'question_id': 14},
    ],
  },
  "19. 소독과 방부의 차이": {
    'description':
        '''- 소독은 병원성 미생물을 제거하여 감염 위험을 없애는 과정이다.
- 멸균은 모든 미생물을 완전히 제거하는 과정이다.
- 방부는 미생물의 증식을 억제하는 과정이며, 살충은 곤충류를 죽이는 방법이다.''',
    'related_questions': [
      {'date': '2016년 4월', 'question_id': 14},
    ],
  },
  "20. 소독, 멸균, 방부의 개념과 차이": {
    'description':
        '''- 소독은 병원성 미생물을 주로 제거하는 과정이며, 멸균은 모든 미생물과 포자까지 완전히 사멸 또는 제거하는 과정이다.
- 방부는 미생물의 증식을 억제하여 부패를 방지하는 방법이다.
- 정균은 미생물의 증식만을 정지시키는 것을 의미한다.
- 완전 멸균에는 고압증기멸균법(오토클레이브)이 가장 효과적이며, 아포(포자)까지 사멸시킬 수 있다.''',
    'related_questions': [
      {'date': '2015년 10월', 'question_id': 13},
      {'date': '2015년 10월', 'question_id': 8},
      {'date': '2016년 1월', 'question_id': 10},
    ],
  },
  "21. 소독제의 종류, 적정 농도, 사용 및 보존상의 주의": {
    'description':
        '''- 소독제는 종류에 따라 적정 농도가 다르며, 예를 들어 알코올은 70% 전후(60~80%)가 효과적이다.
- 소독제는 빛, 열, 금속 등에 의해 변질되거나 부식될 수 있으므로 밀폐, 냉암소 보관이 필요하다.
- 소독제의 구비조건에는 살균력, 안전성, 경제성, 사용 편의성 등이 있으며, 냄새가 강한 것은 바람직하지 않다.
- 소독제의 살균력 표준 지표로는 석탄산이 가장 많이 사용된다.''',
    'related_questions': [
      {'date': '2015년 10월', 'question_id': 12},
      {'date': '2015년 10월', 'question_id': 14},
      {'date': '2016년 1월', 'question_id': 14},
      {'date': '2016년 1월', 'question_id': 9},
    ],
  },
  "22. 소독제 및 멸균제의 선택과 적용": {
    'description':
        '''- 음용수 소독에는 인체에 해가 적고 살균력이 강한 액체염소가 사용된다.
- 이·미용업소의 쓰레기통, 하수구 소독에는 생석회, 석회유가 효과적이다.
- 도구 소독에는 승홍수, 포르말린수 등이 사용된다.
- 소독제 선택 시 적용 대상, 인체 안전성, 환경 영향 등을 고려해야 한다.''',
    'related_questions': [
      {'date': '2015년 10월', 'question_id': 10},
      {'date': '2016년 1월', 'question_id': 12},
    ],
  },
  "23. 소독제의 특성과 선택 기준": {
    'description':
        '''- 소독제는 높은 살균력, 인체 안전성, 경제성, 사용 편의성, 용해성 등의 조건을 갖추어야 한다.
- 용해성이 낮은 소독제는 사용과 효과가 떨어지므로 바람직하지 않다.
- 소독제 선택 시, 사용 목적과 대상, 환경적 요인 등을 종합적으로 고려해야 한다.''',
    'related_questions': [
      {'date': '2015년 7월', 'question_id': 12},
    ],
  },
  "24. 소독제(석탄산)의 장단점": {
    'description':
        '''- 석탄산(페놀)은 대표적인 소독제이나, 피부 자극성, 금속 부식성, 강한 독성과 냄새가 단점이다.
- 유기물(혈액, 고름 등)과 접촉해도 소독력이 크게 약화되지 않는 특징이 있다.
- 소독제의 장단점을 파악하여 적절한 상황에 맞게 사용하는 것이 중요하다.''',
    'related_questions': [
      {'date': '2015년 7월', 'question_id': 11},
    ],
  },
  "25. 계면활성제의 종류와 소독 효과": {
    'description':
        '''- 계면활성제는 세정, 유화, 살균 등 다양한 용도로 사용되며, 이온성에 따라 양이온성, 음이온성, 비이온성, 양쪽이온성으로 구분된다.
- 양이온성 계면활성제는 세포막의 음전하와 결합하여 강한 살균력을 나타낸다. 대표적으로 벤잘코늄(Quaternary ammonium compounds) 등이 있다.
- 음이온성, 비이온성, 양쪽이온성 계면활성제는 주로 세정력이나 유화력에 중점을 두며, 살균력은 양이온성에 비해 약하다.
- 소독 및 위생 관리에서 계면활성제의 종류와 특성을 이해하는 것이 중요하다.''',
    'related_questions': [
      {'date': '2015년 7월', 'question_id': 8},
    ],
  },
  "26. 이·미용실 위생관리와 소독": {
    'description':
        '''- 이·미용 작업 시 손 소독에는 피부에 자극이 적은 방법(비누, 알코올, 미온수 등)이 적합하다.
- 락스액(차아염소산나트륨)은 손 소독에 적합하지 않다.
- 이·미용 기구(가위, 레이저 등)는 70~80% 알코올로 소독하는 것이 가장 적합하다.
- 소독 후 금속 기구는 수분을 닦고 기름칠을 하여 녹을 방지한다. 탄산나트륨은 금속을 손상시킬 수 있으므로 사용하지 않는다.''',
    'related_questions': [
      {'date': '2016년 4월', 'question_id': 10},
      {'date': '2016년 7월', 'question_id': 10},
      {'date': '2016년 7월', 'question_id': 13},
    ],
  },
  "27. 이·미용업소에서의 감염병 관리": {
    'description':
        '''- 이·미용업소는 여러 사람이 사용하는 기구, 손, 수건 등을 통해 감염병이 쉽게 전파될 수 있다.
- 전염성 안질, 인플루엔자 등은 업소 내에서 쉽게 옮겨질 수 있는 대표적 감염병이다.
- 업소 내 위생관리, 도구 소독, 손 위생이 매우 중요하다.''',
    'related_questions': [
      {'date': '2015년 10월', 'question_id': 11},
      {'date': '2016년 1월', 'question_id': 11},
    ],
  },
  "28. 환경위생과 오염지표": {
    'description':
        '''- 자연적 환경요소는 기온, 기습, 소음 등 자연 그대로의 요소를 의미하며, 위생시설은 인공적(사회적) 환경요소이다.
- 실내공기 오염의 대표적 지표는 이산화탄소(CO2) 농도이다. 일산화탄소(CO)는 독성가스이지만 오염지표로는 일반적이지 않다.
- 인류 생존을 위협하는 대표적 3요소는 인구 증가, 환경오염, 빈곤이다.''',
    'related_questions': [
      {'date': '2016년 4월', 'question_id': 1},
      {'date': '2016년 7월', 'question_id': 4},
      {'date': '2016년 7월', 'question_id': 7},
    ],
  },
  "29. 식수 위생과 오염지표": {
    'description':
        '''- 상수(식수)에서 대장균 검출은 분변 오염의 지표로 사용된다.
- 대장균은 사람이나 동물의 장에 존재하는 대표적 지표미생물로, 식수의 안전성 평가에 필수적이다.
- 식수 위생관리는 감염병 예방의 기본이다.''',
    'related_questions': [
      {'date': '2015년 7월', 'question_id': 3},
    ],
  },
  "30. 영양소의 종류와 결핍증": {
    'description':
        '''- 5대 영양소는 탄수화물, 단백질, 지방, 비타민, 무기질이다.
- 비타민과 무기질은 신체의 생리기능 조절에 주로 관여한다(효소 보조인자, 면역, 대사 등).
- 단백질 결핍증인 콰시오르코르증은 탄수화물이 주가 되고 단백질이 부족한 식사를 장기간 할 때 발생한다.
- 비타민 C는 열에 매우 약해 고온 조리 시 쉽게 파괴된다.''',
    'related_questions': [
      {'date': '2016년 1월', 'question_id': 1},
      {'date': '2016년 4월', 'question_id': 5},
      {'date': '2016년 7월', 'question_id': 2},
    ],
  },
  "31. 영양소의 3대 작용": {
    'description':
        '''- 영양소는 신체의 생리기능 조절, 신체 조직 구성, 에너지(열량) 공급의 3대 작용을 한다.
- 영양소는 에너지를 공급하여 신체 활동을 돕는다.
- 에너지 열량 감소는 영양소의 기능과 반대된다.''',
    'related_questions': [
      {'date': '2015년 10월', 'question_id': 7},
    ],
  },
  "32. 인구구성 및 인구구조의 형태": {
    'description':
        '''- 인구구성은 연령별, 성별 등 인구의 구조적 특성을 의미한다.
- 종형 인구구성은 14세 이하 인구가 65세 이상 인구의 약 2배이며, 출생률과 사망률이 모두 낮은 특징이 있다.
- 피라미드형, 항아리형, 별형 등 다양한 인구구조가 존재한다.''',
    'related_questions': [
      {'date': '2016년 4월', 'question_id': 4},
    ],
  },
  "33. 인구구성 및 인구통계의 기본 개념": {
    'description':
        '''- 인구구성의 유형은 인구의 연령별, 경제활동별 분포에 따라 구분된다.
- 별형(도시형, 유입형)은 생산층 인구(15~64세)가 전체 인구의 50% 이상을 차지하는 구조로, 도시에서 주로 나타난다.
- 인구통계에서 연령 구분은 '만 나이'를 기준으로 하며, 예를 들어 5~9세 인구란 만 5세 이상~만 10세 미만을 의미한다.
- 인구구성의 유형은 사회의 경제활동, 복지정책, 보건계획 수립에 중요한 기초자료가 된다.''',
    'related_questions': [
      {'date': '2015년 10월', 'question_id': 1},
      {'date': '2016년 1월', 'question_id': 4},
    ],
  },
  "34. 국가 건강수준 비교 지표": {
    'description':
        '''- 세계보건기구(WHO)는 국가 간 건강수준을 비교하기 위한 대표 지표로 비례사망지수, 조사망율, 평균수명을 제시한다.
- 비례사망지수: 전체 사망자 중 특정 연령(예: 50세 이상)이 차지하는 비율로, 인구의 노령화 정도와 건강수준을 반영한다.
- 조사망율: 일정 기간 동안 인구 1,000명당 사망자 수로, 사망 위험의 크기를 나타낸다.
- 평균수명: 출생 시 기대할 수 있는 평균 생존 연수로, 국가의 보건의료 수준을 종합적으로 평가할 수 있다.
- 인구증가율, 국민소득, 의료시설 등은 건강수준의 보조적 지표이지만, 직접적인 비교에는 적합하지 않다.''',
    'related_questions': [
      {'date': '2015년 7월', 'question_id': 6},
    ],
  },
  "35. 사회보장제도의 종류와 특징": {
    'description':
        '''- 사회보장은 국민의 최소한의 생활과 건강을 보장하기 위한 제도적 장치이다.
- 사회보험은 소득보장(국민연금 등)과 의료보장(건강보험 등)을 포함하며, 국가가 운영하는 보험제도이다.
- 공적부조는 기초생활보장 등 국가가 직접 지원하는 제도이다.
- 각 제도의 목적과 적용 대상, 재원 조달 방식에 차이가 있다.''',
    'related_questions': [
      {'date': '2015년 10월', 'question_id': 4},
    ],
  },
  "36. 보건행정의 특성": {
    'description':
        '''- 보건행정은 공공성, 사회성, 과학성, 기술성, 조장성, 교육성 등의 특성을 가진다.
- 독립성과 독창성은 보건행정의 특성과 거리가 멀며, 협력적이고 표준화된 성격이 강조된다.''',
    'related_questions': [
      {'date': '2016년 7월', 'question_id': 5},
    ],
  },
  "37. 보건행정의 범위": {
    'description':
        '''- 보건행정은 국민 건강 증진, 질병 예방, 환경위생, 감염병 관리, 모자보건 등을 포함한다.
- 산업행정은 보건행정의 범위에 포함되지 않는다.''',
    'related_questions': [
      {'date': '2015년 7월', 'question_id': 1},
    ],
  },
  "38. 폐기물 처리방법의 위생적 우선순위": {
    'description':
        '''- 일반폐기물 처리방법 중 소각법은 고온에서 폐기물을 연소시켜 병원성 미생물과 유해물질을 완전히 파괴할 수 있어 가장 위생적이다.
- 매립법, 투기법, 비료화법 등은 소각법에 비해 위생적 측면에서 한계가 있다.''',
    'related_questions': [
      {'date': '2016년 1월', 'question_id': 3},
    ],
  },
  "39. 식물에 대한 대기오염물질의 영향": {
    'description':
        '''- 이산화황(SO₂)은 식물에 가장 큰 피해를 주는 대기오염물질로, 광합성 장애 및 세포 손상을 유발한다.
- 일산화탄소, 이산화탄소, 탄화수소 등도 오염물질이나 식물 피해는 이산화황에 비해 적다.''',
    'related_questions': [
      {'date': '2015년 10월', 'question_id': 2},
    ],
  },
  "40. 흡연의 건강 영향": {
    'description':
        '''- 흡연은 구강암, 식도암 등 각종 암의 주요 원인이다.
- 혈관 수축, 피부 온도 감소, 폐기종 등 다양한 건강상의 해로운 영향을 미친다.''',
    'related_questions': [
      {'date': '2016년 4월', 'question_id': 7},
    ],
  },
};

class SummaryLecture2Page extends StatefulWidget {
  final String dbPath;

  SummaryLecture2Page({required this.dbPath});

  @override
  _SummaryLecture2PageState createState() => _SummaryLecture2PageState();
}

class _SummaryLecture2PageState extends State<SummaryLecture2Page>
    with WidgetsBindingObserver {
  late DatabaseHelper dbHelper;
  bool isLoading = false;

  // 오디오 플레이어 관련 변수
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  bool _isAudioLoading = true;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  String _errorMessage = '';
  final List<double> _speedOptions = [0.8, 1.0, 1.2, 1.5, 2.0];
  double _currentSpeed = 1.0;
  bool _isAudioInitialized = false; // 오디오 초기화 상태 추가

  // 오디오 플레이어 리스너 구독을 관리하기 위한 변수 추가
  StreamSubscription? _playerStateSubscription;
  StreamSubscription? _durationSubscription;
  StreamSubscription? _positionSubscription;
  StreamSubscription? _processingStateSubscription;

  // 테스트 모드 관련 변수 추가
  bool _isTestMode = false;
  Timer? _testModeTimer;
  static const Duration _testModeDuration = Duration(seconds: 10);

  // 광고 관련 변수 추가
  InterstitialAd? _interstitialAd;
  bool _isInterstitialAdLoaded = false;
  int _lastAdShowTime = 0;
  final int _adInterval = 240;
  bool _isAdShowing = false;
  bool _wasPlayingBeforeAd = false;
  int _adRetryCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // 테스트 모드 감지
    _isTestMode =
        const bool.fromEnvironment('DISABLE_ADS', defaultValue: false);
    print('SummaryLecture2Page: Test mode enabled: $_isTestMode');

    dbHelper = DatabaseHelper(widget.dbPath);

    // 오디오 초기화를 별도로 실행하여 UI 렌더링을 차단하지 않도록 함
    _initAudioPlayerAsync();

    // 광고 로드는 별도로 실행
    Future.microtask(() {
      if (mounted) {
        _loadInterstitialAd();
      }
    });
  }

  // 오디오 초기화를 비동기로 처리
  void _initAudioPlayerAsync() {
    // UI는 즉시 표시되도록 하고, 오디오 초기화는 백그라운드에서 처리
    Future.microtask(() async {
      if (mounted) {
        await _initAudioPlayer();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    // 테스트 모드 타이머 정리
    _cancelTestModeTimer();

    // 가장 먼저 오디오 플레이어 중지 및 구독 취소
    _audioPlayer.stop(); // 플레이를 즉시 멈춤
    _playerStateSubscription?.cancel();
    _playerStateSubscription = null;
    _durationSubscription?.cancel();
    _durationSubscription = null;
    _positionSubscription?.cancel();
    _positionSubscription = null;
    _processingStateSubscription?.cancel();
    _processingStateSubscription = null;

    _audioPlayer.dispose(); // 그 다음 플레이어 리소스 해제
    dbHelper.dispose();
    _interstitialAd?.dispose(); // 광고 리소스 해제
    super.dispose();
  }

  // 테스트 모드 타이머 시작
  void _startTestModeTimer() {
    if (!_isTestMode) return;

    _cancelTestModeTimer(); // 기존 타이머가 있다면 취소

    print(
        'SummaryLecture2Page: Starting test mode timer: ${_testModeDuration.inSeconds} seconds');
    _testModeTimer = Timer(_testModeDuration, () {
      print('SummaryLecture2Page: Test mode timer expired - stopping audio');
      if (mounted && _isPlaying) {
        _audioPlayer.pause();
      }
    });
  }

  // 테스트 모드 타이머 취소
  void _cancelTestModeTimer() {
    if (_testModeTimer != null) {
      print('SummaryLecture2Page: Cancelling test mode timer');
      _testModeTimer!.cancel();
      _testModeTimer = null;
    }
  }

  void _loadInterstitialAd() {
    if (!mounted) return; // 메서드 시작 시 mounted 확인

    print("DEBUG: 전면 광고 로드 시도 (시도 횟수: $_adRetryCount)");
    final adState = Provider.of<AdState>(context, listen: false);
    if (adState.adsRemoved || kDisableAdsForTesting) {
      print("DEBUG: 광고 제거됨 또는 테스트 모드임");
      return;
    }

    InterstitialAd.load(
      adUnitId: AdHelper.interstitialAdUnitId,
      request: AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          if (!mounted) {
            // 콜백 내에서도 mounted 확인
            ad.dispose(); // 로드되었지만 페이지가 사라졌으면 광고도 해제
            return;
          }
          print("DEBUG: 전면 광고 로드 성공");
          setState(() {
            _interstitialAd = ad;
            _isInterstitialAdLoaded = true;
            _adRetryCount = 0;
          });

          _interstitialAd!.fullScreenContentCallback =
              FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              if (!mounted) return;
              print("DEBUG: 광고 닫힘");
              ad.dispose();
              setState(() {
                _isInterstitialAdLoaded = false;
                _isAdShowing = false;
              });

              if (_wasPlayingBeforeAd) {
                _audioPlayer.play();
              }

              if (!adState.adsRemoved && !kDisableAdsForTesting) {
                if (mounted) _loadInterstitialAd();
              }
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              if (!mounted) return;
              print("DEBUG: 광고 표시 실패: $error");
              ad.dispose();
              setState(() {
                _isInterstitialAdLoaded = false;
                _isAdShowing = false;
              });

              if (_wasPlayingBeforeAd) {
                _audioPlayer.play();
              }

              if (!adState.adsRemoved && !kDisableAdsForTesting) {
                if (mounted) _loadInterstitialAd();
              }
            },
            onAdShowedFullScreenContent: (ad) {
              print("DEBUG: 광고 전체화면으로 표시됨");
            },
          );
        },
        onAdFailedToLoad: (error) {
          if (!mounted) return;
          print('DEBUG: 전면 광고 로드 실패: $error');
          setState(() => _isInterstitialAdLoaded = false);

          _adRetryCount++;
          Future.delayed(Duration(seconds: 30), () {
            if (mounted) _loadInterstitialAd();
          });

          if (_isAdShowing && _wasPlayingBeforeAd) {
            if (mounted) {
              setState(() => _isAdShowing = false);
              _audioPlayer.play();
            }
          }
        },
      ),
    );
  }

  // _initAudioPlayer 메서드를 다음과 같이 완전히 교체하세요:

  Future<void> _initAudioPlayer() async {
    try {
      print('DEBUG: 오디오 플레이어 초기화 시작');

      if (!mounted) return;

      setState(() {
        _isAudioLoading = true;
        _errorMessage = '';
      });

      // 방법 1: AssetSource 직접 사용 (가장 권장되는 방법)
      try {
        print('DEBUG: AssetSource로 오디오 로딩 시도');

        // 경로에서 'assets/' 제거하고 시도
        await _audioPlayer.setAudioSource(
          AudioSource.asset('audio/summary/lecture2.mp3'),
          preload: true,
        );
        print('DEBUG: AssetSource 오디오 로딩 성공');
      } catch (assetError) {
        print('DEBUG: AssetSource 실패: $assetError');

        // 방법 2: 다른 경로로 시도
        try {
          print('DEBUG: 전체 경로로 AssetSource 시도');
          await _audioPlayer.setAudioSource(
            AudioSource.asset('assets/audio/summary/lecture2.mp3'),
            preload: true,
          );
          print('DEBUG: 전체 경로 AssetSource 성공');
        } catch (fullPathError) {
          print('DEBUG: 전체 경로도 실패: $fullPathError');

          // 방법 3: BytesAudioSource (마지막 수단)
          try {
            print('DEBUG: BytesAudioSource로 fallback 시도');
            final ByteData data =
                await rootBundle.load('assets/audio/summary/lecture2.mp3');
            print('DEBUG: 오디오 파일 로드 성공, 크기: ${data.lengthInBytes} bytes');

            if (!mounted) return;

            final Uint8List bytes = data.buffer.asUint8List();

            // BytesAudioSource 사용 시 preload 제거
            await _audioPlayer.setAudioSource(BytesAudioSource(bytes));
            print('DEBUG: BytesAudioSource 오디오 설정 완료');
          } catch (bytesError) {
            print('DEBUG: BytesAudioSource도 실패: $bytesError');

            // 방법 4: 임시 파일로 저장 후 로드
            try {
              print('DEBUG: 임시 파일 방식 시도');
              await _loadAudioFromTempFile();
              print('DEBUG: 임시 파일 방식 성공');
            } catch (tempError) {
              print('DEBUG: 모든 방법 실패: $tempError');
              throw Exception('모든 오디오 로딩 방법이 실패했습니다: $tempError');
            }
          }
        }
      }

      if (!mounted) return;

      // 성공적으로 로드된 경우에만 리스너 설정
      await _setupAudioListeners();
      await _audioPlayer.setSpeed(_currentSpeed);

      if (!mounted) return;

      setState(() {
        _isAudioLoading = false;
        _isAudioInitialized = true;
      });

      print('DEBUG: 오디오 플레이어 초기화 완료');
    } catch (e) {
      print("DEBUG: 오디오 초기화 전체 오류: $e");
      if (mounted) {
        setState(() {
          _isAudioLoading = false;
          _errorMessage = '오디오 초기화 오류: $e';
          _isAudioInitialized = false;
        });
      }
    }
  }

// 임시 파일을 사용한 오디오 로딩 메서드 추가
  Future<void> _loadAudioFromTempFile() async {
    final ByteData data =
        await rootBundle.load('assets/audio/summary/lecture2.mp3');
    final Uint8List bytes = data.buffer.asUint8List();

    // 임시 디렉토리에 파일 저장
    final Directory tempDir = await getTemporaryDirectory();
    final File tempFile = File('${tempDir.path}/temp_lecture2.mp3');
    await tempFile.writeAsBytes(bytes);

    // 임시 파일로부터 오디오 로드
    await _audioPlayer.setAudioSource(AudioSource.file(tempFile.path));

    print('DEBUG: 임시 파일에서 오디오 로드 완료: ${tempFile.path}');
  }

// 오디오 리스너 설정을 별도 메서드로 분리
  Future<void> _setupAudioListeners() async {
    // 기존 구독이 있다면 취소
    await _cancelAudioSubscriptions();

    _playerStateSubscription = _audioPlayer.playerStateStream.listen((state) {
      if (!mounted) return;
      if (state.playing != _isPlaying) {
        setState(() {
          _isPlaying = state.playing;
        });
      }
    });

    _durationSubscription = _audioPlayer.durationStream.listen((d) {
      if (!mounted) return;
      if (d != null) {
        setState(() => _duration = d);
        print('DEBUG: 오디오 길이 설정: ${d.inMinutes}:${d.inSeconds % 60}');
      }
    });

    _positionSubscription = _audioPlayer.positionStream.listen((p) {
      if (!mounted) return;
      setState(() => _position = p);

      int currentPositionInSeconds = p.inSeconds;
      if (_isPlaying &&
          _isInterstitialAdLoaded &&
          !_isAdShowing &&
          currentPositionInSeconds > 0 &&
          currentPositionInSeconds - _lastAdShowTime >= _adInterval) {
        print(
            "DEBUG: 광고 표시 조건 충족. 현재 시간: $currentPositionInSeconds, 마지막 광고 시간: $_lastAdShowTime");
        if (mounted) {
          setState(() {
            _isAdShowing = true;
            _wasPlayingBeforeAd = _isPlaying;
          });
        }
        _audioPlayer.pause();
        _lastAdShowTime = currentPositionInSeconds;
        if (mounted) _showInterstitialAd();
      }
    });

    _processingStateSubscription =
        _audioPlayer.processingStateStream.listen((state) {
      if (!mounted) return;
      if (state == ProcessingState.completed) {
        _cancelTestModeTimer();
        setState(() {
          _isPlaying = false;
          _position = _duration;
        });
      }
    });
  }

// 구독 취소 메서드
  Future<void> _cancelAudioSubscriptions() async {
    _playerStateSubscription?.cancel();
    _playerStateSubscription = null;
    _durationSubscription?.cancel();
    _durationSubscription = null;
    _positionSubscription?.cancel();
    _positionSubscription = null;
    _processingStateSubscription?.cancel();
    _processingStateSubscription = null;
  }

  void _showInterstitialAd() {
    if (!mounted) return; // 메서드 시작 시 mounted 확인

    final adState = Provider.of<AdState>(context, listen: false);
    if (adState.adsRemoved || kDisableAdsForTesting) {
      print("DEBUG: 광고 표시 스킵 - 광고 제거됨 또는 테스트 모드");
      if (mounted) setState(() => _isAdShowing = false);
      if (_wasPlayingBeforeAd) {
        _audioPlayer.play();
      }
      return;
    }

    if (!_isInterstitialAdLoaded || _interstitialAd == null) {
      print("DEBUG: 광고 표시 실패 - 광고가 로드되지 않음");
      if (mounted) setState(() => _isAdShowing = false);
      if (_wasPlayingBeforeAd) {
        _audioPlayer.play();
      }
      if (mounted) _loadInterstitialAd();
      return;
    }

    print("DEBUG: 전면 광고 표시 시도");
    _interstitialAd!.show().catchError((error) {
      print("DEBUG: 광고 표시 중 오류 발생: $error");
      if (mounted) {
        setState(() => _isAdShowing = false);
        if (_wasPlayingBeforeAd) {
          _audioPlayer.play();
        }
        _loadInterstitialAd();
      }
    });
  }

  void _playPause() {
    if (!mounted || !_isAudioInitialized) return;

    if (_audioPlayer.playing) {
      // 일시정지 시 타이머 취소
      _cancelTestModeTimer();
      _audioPlayer.pause();
    } else {
      // 재생 시 테스트 모드에서 타이머 시작
      _audioPlayer.play();
      if (_isTestMode) {
        _startTestModeTimer();
      }
    }
  }

  void _changePlaybackSpeed(double speed) {
    if (!mounted || !_isAudioInitialized) return;
    setState(() {
      _currentSpeed = speed;
    });
    _audioPlayer.setSpeed(speed);
  }

// summary_lecture1.dart 파일

void _showQuestionDialog(BuildContext context, String date, int questionId) async {
  if (!mounted) return;

  // --- 제안해주신 로직 시작 ---

  // 1. 날짜 문자열 정규화 (예: '2022년 04월' -> '2022년 4월')
  // '04월'과 '4월'의 불일치 가능성을 처리합니다.
  final normalizedDate = date.replaceAll(' 0', ' ');

  // 2. 맵핑(constants.dart)을 통해 DB 파일 번호(examSession) 찾기
  int? examSession;
  // reverseRoundMapping은 constants.dart에 정의되어 있다고 가정합니다.
  // 이 파일이 import 되어 있는지 확인하세요. 예: import 'constants.dart';
  reverseRoundMapping.forEach((key, value) {
    if (value == normalizedDate) {
      examSession = key;
    }
  });

  // 맵핑되는 DB가 없으면 사용자에게 알림
  if (examSession == null) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('오류: "$date"에 해당하는 시험 회차 정보를 찾을 수 없습니다.')),
    );
    return;
  }

  try {
    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }

    // 3. 해당 DB 파일 경로 지정 (예: question1.db)
    String dbPath = 'assets/question$examSession.db';
    DatabaseHelper questionDb = DatabaseHelper.getInstance(dbPath);

    // 4. 새로 추가한 getQuestion 메서드 호출 (Question_id만 사용)
    final question = await questionDb.getQuestion(questionId);
    
    // --- 로직 종료 ---

    if (!mounted) {
      // questionDb.dispose(); // 개별 인스턴스 dispose는 필요시 사용
      return;
    }

    setState(() {
      isLoading = false;
    });

    if (question != null) {
      // 다이얼로그를 보여주는 코드는 기존과 동일하게 작동합니다.
      // ... (기존 다이얼로그 코드) ...
       final correctOption = question['Correct_Option'] != null
            ? int.tryParse(question['Correct_Option'].toString())
            : null;

      if (!mounted) return;
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: Theme.of(context).brightness == Brightness.dark
              ? Colors.grey[800]
              : Colors.white,
          title: Row(
            children: [
              Icon(Icons.play_circle_fill, color: Colors.blue),
              SizedBox(width: 8),
              Flexible(
                child: Text(
                  '$date - Question $questionId',
                  style: TextStyle(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.white
                        : Colors.black,
                    fontSize: 18,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (question['Big_Question'] != null &&
                    question['Big_Question'].toString().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: _buildContent(
                      question['Big_Question'],
                      context,
                      isBold: true,
                    ),
                  ),
                if (question['Question'] != null &&
                    question['Question'].toString().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: _buildContent(
                      question['Question'],
                      context,
                    ),
                  ),
                if (question['Image'] != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: _buildContent(
                      question['Image'],
                      context,
                      isImage: true,
                    ),
                  ),
                ...List.generate(4, (index) {
                  final optionKey = 'Option${index + 1}';
                  final optionData = question[optionKey];
                  if (optionData == null ||
                      (optionData is String && optionData.isEmpty)) {
                    return SizedBox.shrink();
                  }
                  final isCorrect = correctOption == index + 1;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${['➀', '➁', '➂', '➃'][index]} ',
                          style: TextStyle(
                            fontSize: 16,
                            color: isCorrect
                                ? Colors.blue
                                : (Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? Colors.white
                                    : Colors.black),
                            fontWeight: isCorrect
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                        Expanded(
                          child: _buildContent(
                            optionData,
                            context,
                            isCorrect: isCorrect,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                Divider(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey[600]
                      : Colors.grey[300],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 12.0),
                  child: Text(
                    '정답 설명',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.blue
                          : Colors.blue[700],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    question['Answer_description']?.toString() ?? '설명 없음',
                    style: TextStyle(
                      fontSize: 15,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.white70
                          : Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                '닫기',
                style: TextStyle(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.white70
                        : Colors.grey[600]),
              ),
            ),
          ],
        ),
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text('question$examSession.db에서 Question_id $questionId에 해당하는 문제를 찾을 수 없습니다.'),
          backgroundColor: Colors.red,
        ),
      );
    }
    // 데이터베이스 인스턴스는 앱 전체에서 관리되므로 여기서 개별적으로 닫지 않는 것이 좋습니다.
    // DatabaseHelper.disposeInstance(dbPath); 
  } catch (e) {
    if (mounted) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('문제 데이터를 로드하는 중 오류가 발생했습니다: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

  Widget _buildContent(dynamic data, BuildContext context,
      {bool isBold = false, bool isCorrect = false, bool isImage = false}) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    Uint8List? imageBytes;

    try {
      if (data is Uint8List) {
        imageBytes = data;
      } else if (data is List<dynamic>) {
        try {
          imageBytes = Uint8List.fromList(data.cast<int>());
        } catch (e) {
          // 변환 실패 시 아무것도 하지 않음
        }
      }
    } catch (e) {
      // 데이터 변환 중 오류 발생 시 아무것도 하지 않음
    }

    if (imageBytes != null && imageBytes.length > 100) {
      bool isValidImage = false;
      if (imageBytes.length > 4) {
        if (imageBytes[0] == 0xFF &&
            imageBytes[1] == 0xD8 &&
            imageBytes[2] == 0xFF) {
          // JPEG
          isValidImage = true;
        } else if (imageBytes[0] == 0x89 &&
            imageBytes[1] == 0x50 &&
            imageBytes[2] == 0x4E &&
            imageBytes[3] == 0x47) {
          // PNG
          isValidImage = true;
        } else if (imageBytes[0] == 0x47 &&
            imageBytes[1] == 0x49 &&
            imageBytes[2] == 0x46) {
          // GIF
          isValidImage = true;
        }
      }

      if (isValidImage) {
        return Container(
          constraints: BoxConstraints(maxWidth: 280, maxHeight: 400),
          child: Image.memory(
            imageBytes,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Text('이미지를 표시할 수 없습니다.',
                  style: TextStyle(color: Colors.red, fontSize: 14));
            },
          ),
        );
      } else {
        return Text('[이미지 데이터 - 표시할 수 없음]',
            style: TextStyle(
                fontSize: 15,
                fontStyle: FontStyle.italic,
                color: isDarkMode ? Colors.grey : Colors.grey[700]));
      }
    } else {
      String text = data?.toString() ?? '';
      if (text.length > 100 && RegExp(r'^\d+$').hasMatch(text)) {
        return Text('[이미지 데이터로 추정됨]',
            style: TextStyle(
                fontSize: 15,
                fontStyle: FontStyle.italic,
                color: isDarkMode ? Colors.grey : Colors.grey[700]));
      }
      return Text(
        text,
        style: TextStyle(
          fontSize: 16,
          color: isCorrect
              ? Colors.blue
              : (isDarkMode ? Colors.white : Colors.black),
          fontWeight: isBold
              ? FontWeight.bold
              : (isCorrect ? FontWeight.bold : FontWeight.normal),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '비법노트',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: isDarkMode ? Color(0xFF3A4A68) : Color(0xFF4A90E2),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.home, color: Colors.white),
            onPressed: () {
              if (!mounted) return; // 네비게이션 전 mounted 확인
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => HomePage()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      backgroundColor: isDarkMode ? Color(0xFF1C1C28) : Color(0xFFF8F9FA),
      body: SafeArea(
        child: Column(
          children: [
            // 테스트 모드 표시 배너 추가
            if (_isTestMode)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8.0),
                color: Colors.orange.withOpacity(0.8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.info, color: Colors.white, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      '테스트 모드: 10초 자동 정지',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            // 오디오 플레이어 UI - 항상 표시
            Container(
              color: isDarkMode ? Color(0xFF252535) : Colors.grey[100],
              padding: EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // 타이틀
                  Text(
                    "강의 듣기",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode ? Colors.white : Colors.black87,
                    ),
                  ),
                  SizedBox(height: 12),

                  // 오디오 상태에 따른 UI 표시
                  if (_isAudioLoading)
                    // 로딩 중
                    Column(
                      children: [
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isDarkMode ? Colors.blue[300]! : Colors.blue,
                          ),
                        ),
                        SizedBox(height: 12),
                        Text(
                          '오디오를 준비하고 있습니다...',
                          style: TextStyle(
                            fontSize: 14,
                            color:
                                isDarkMode ? Colors.white70 : Colors.grey[600],
                          ),
                        ),
                      ],
                    )
                  else if (_errorMessage.isNotEmpty)
                    // 오류 발생
                    Column(
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 48,
                          color: Colors.red,
                        ),
                        SizedBox(height: 12),
                        Text(
                          _errorMessage,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.red,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _errorMessage = '';
                              _isAudioLoading = true;
                            });
                            _initAudioPlayer();
                          },
                          child: Text('다시 시도'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    )
                  else
                    // 정상 오디오 플레이어 UI
                    Column(
                      children: [
                        // 재생/일시정지 버튼
                        ElevatedButton(
                          onPressed: _isAudioInitialized ? _playPause : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isDarkMode
                                ? Colors.blueGrey[700]
                                : Color(0xFF4A90E2),
                            minimumSize: Size(double.infinity, 45),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _isPlaying ? Icons.pause : Icons.play_arrow,
                                color: Colors.white,
                              ),
                              SizedBox(width: 8),
                              Text(
                                _isPlaying ? '일시정지' : '강의 재생',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 12),

                        // 컨트롤
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${_position.inMinutes}:${(_position.inSeconds % 60).toString().padLeft(2, '0')}',
                              style: TextStyle(
                                fontSize: 14,
                                color: isDarkMode
                                    ? Colors.white70
                                    : Colors.grey[800],
                              ),
                            ),
                            Row(
                              children: [
                                Text(
                                  '재생 속도: ',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isDarkMode
                                        ? Colors.white70
                                        : Colors.grey[800],
                                  ),
                                ),
                                DropdownButton<double>(
                                  value: _currentSpeed,
                                  isDense: true,
                                  underline: Container(),
                                  icon: Icon(
                                    Icons.arrow_drop_down,
                                    color: isDarkMode
                                        ? Colors.white70
                                        : Colors.grey[800],
                                  ),
                                  dropdownColor: isDarkMode
                                      ? Colors.grey[800]
                                      : Colors.white,
                                  onChanged: _isAudioInitialized
                                      ? (double? newValue) {
                                          if (newValue != null) {
                                            _changePlaybackSpeed(newValue);
                                          }
                                        }
                                      : null,
                                  items: _speedOptions
                                      .map<DropdownMenuItem<double>>(
                                          (double value) {
                                    return DropdownMenuItem<double>(
                                      value: value,
                                      child: Text(
                                        '${value}x',
                                        style: TextStyle(
                                          color: isDarkMode
                                              ? Colors.white
                                              : Colors.black,
                                          fontSize: 14,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                            Text(
                              '${_duration.inMinutes}:${(_duration.inSeconds % 60).toString().padLeft(2, '0')}',
                              style: TextStyle(
                                fontSize: 14,
                                color: isDarkMode
                                    ? Colors.white70
                                    : Colors.grey[800],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),

                        // 슬라이더
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor:
                                isDarkMode ? Colors.blue[300] : Colors.blue,
                            inactiveTrackColor: isDarkMode
                                ? Colors.grey[700]
                                : Colors.grey[300],
                            thumbColor:
                                isDarkMode ? Colors.blue[300] : Colors.blue,
                            overlayColor: isDarkMode
                                ? Colors.blue.withAlpha(32)
                                : Colors.blue.withAlpha(32),
                            thumbShape:
                                RoundSliderThumbShape(enabledThumbRadius: 8),
                            overlayShape:
                                RoundSliderOverlayShape(overlayRadius: 16),
                          ),
                          child: Slider(
                            value: _position.inSeconds.toDouble(),
                            max: _duration.inSeconds.toDouble() > 0
                                ? _duration.inSeconds.toDouble()
                                : 1.0,
                            onChanged: _isAudioInitialized
                                ? (value) async {
                                    if (!mounted) return; // seek 전 mounted 확인
                                    await _audioPlayer
                                        .seek(Duration(seconds: value.toInt()));
                                  }
                                : null,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),

            // 노트 내용
            Expanded(
              child: Stack(
                children: [
                  SingleChildScrollView(
                    padding: EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: studyNotes.entries.map((mainTopicEntry) {
                        final mainTopic = mainTopicEntry.key;
                        final mainValue = mainTopicEntry.value;
                        final mainDesc = mainValue['description'] as String;
                        List<Map<String, dynamic>> relatedQuestions = [];
                        if (mainValue.containsKey('related_questions') &&
                            mainValue['related_questions'] != null) {
                          final rawQuestions =
                              mainValue['related_questions'] as List<dynamic>;
                          if (rawQuestions.isNotEmpty) {
                            relatedQuestions = rawQuestions
                                .map((q) => q as Map<String, dynamic>)
                                .toList();
                          }
                        }
                        return Card(
                          margin: EdgeInsets.only(bottom: 24),
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          color: isDarkMode ? Color(0xFF2A2A3C) : Colors.white,
                          child: Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: _getTopicColor(mainTopic),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Center(
                                        child: Text(
                                          mainTopic.split('.').first,
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        mainTopic.split('. ').last,
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: isDarkMode
                                              ? Colors.white
                                              : Colors.black87,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Divider(
                                    height: 24,
                                    color: isDarkMode
                                        ? Colors.grey[700]
                                        : Colors.grey[300]),
                                Padding(
                                  padding: EdgeInsets.only(bottom: 16),
                                  child: Text(
                                    mainDesc,
                                    style: TextStyle(
                                      fontSize: 15,
                                      color: isDarkMode
                                          ? Colors.white70
                                          : Colors.grey[800],
                                    ),
                                  ),
                                ),
                                if (relatedQuestions.isNotEmpty)
                                  Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: isDarkMode
                                          ? Color(0xFF22222E)
                                          : Colors.grey[100],
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.play_circle_fill,
                                              size: 16,
                                              color: isDarkMode
                                                  ? Colors.blue[300]
                                                  : Colors.blue[700],
                                            ),
                                            SizedBox(width: 6),
                                            Text(
                                              '관련 문제',
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold,
                                                color: isDarkMode
                                                    ? Colors.blue[300]
                                                    : Colors.blue[700],
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 8),
                                        Wrap(
                                          spacing: 8.0,
                                          runSpacing: 8.0,
                                          children:
                                              relatedQuestions.map((question) {
                                            final date = question['date'];
                                            final questionId =
                                                question['question_id'];
                                            final shortDate = date
                                                .toString()
                                                .replaceAll('년 ', '.')
                                                .replaceAll('월', '');
                                            return InkWell(
                                              onTap: () => _showQuestionDialog(
                                                  context, date, questionId),
                                              child: Container(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 6),
                                                decoration: BoxDecoration(
                                                  color: isDarkMode
                                                      ? Colors.blueGrey[800]
                                                      : Colors.blue[50],
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                ),
                                                child: Text(
                                                  '$shortDate (#$questionId)',
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    color: isDarkMode
                                                        ? Colors.blue[200]
                                                        : Colors.blue[700],
                                                  ),
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  if (isLoading)
                    Container(
                      color: Colors.black.withOpacity(0.3),
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getTopicColor(String topic) {
    int topicNumber = int.tryParse(topic.split('.').first) ?? 0;
    switch (topicNumber) {
      case 1:
        return Colors.blue;
      case 2:
        return Colors.green;
      case 3:
        return Colors.purple;
      case 4:
        return Colors.orange;
      case 5:
        return Colors.pink;
      case 6:
        return Colors.teal;
      default:
        return Colors.blue;
    }
  }
}

class BytesAudioSource extends StreamAudioSource {
  final Uint8List _buffer;

  BytesAudioSource(this._buffer);

  @override
  Future<StreamAudioResponse> request([int? start, int? end]) async {
    start = start ?? 0;
    end = end ?? _buffer.length;
    return StreamAudioResponse(
      sourceLength: _buffer.length,
      contentLength: end - start,
      offset: start,
      stream: Stream.value(_buffer.sublist(start, end)),
      contentType: 'audio/mpeg',
    );
  }
}
