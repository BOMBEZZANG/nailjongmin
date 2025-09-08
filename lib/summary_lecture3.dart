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
  "1. 네일의 어원과 네일미용의 역사": {
    'description':
        '''- 매니큐어(Manicure)는 라틴어 'Manus(손)'와 'Cura(관리, 돌봄)'에서 유래한 용어로, 손톱을 아름답게 가꾸고 관리하는 행위를 의미한다.
- 페디큐어(Pedicure)는 'Pedis(발)'와 'Cura(관리)'에서 유래했다.
- 네일 용어는 각각의 시술 부위, 재료, 관리 방법에 따라 구분되며, 용어의 정확한 이해가 시술 및 고객 상담에 필수적이다.
- 네일 팁, 페디큐어, 아크릴릭 등은 각각 손톱 연장, 발 관리, 인조 손톱 재료를 의미한다.
- 네일미용의 역사는 고대 이집트, 그리스, 중국 등에서 시작되었으며, 각 시대와 문화별로 관리 방법과 사용 재료가 다르다.
- 고대 이집트에서는 주로 여성들이 네일 관리를 했으며, 남성에 대한 기록은 명확하지 않다.
- 고대 그리스에서는 천연 염료나 오일을 사용하였으며, 계란 흰자와 고무나무 수액을 사용했다는 기록은 없다.
- 한국에서는 고려시대에 봉선화 물들이기(염지갑화) 풍습이 부녀자와 처녀들 사이에서 유행하였다.
- 한국의 네일미용은 고려시대 주술적 의미에서 시작되었고, 1990년대 이후 본격적으로 대중화되었다.
- 1960년대 중반은 미국과 일본에서 네일 산업이 성장한 시기이며, 한국의 본격적인 성장과는 시기가 다르다.
- 미국의 네일문화는 20세기 이후 발전하였으며, 손톱을 길게 길러 문을 긁는 풍습은 사실이 아니다.
- 네일 산업의 발전에는 1885년 니트로셀룰로즈(폴리시의 필름형성제) 개발 등 기술적 진보가 중요한 역할을 했다.
- 손톱 뿌리에 문신 바늘로 색소를 주입하는 풍습은 한국 네일미용 역사와 무관하다.
- 네일의 역사는 시대별로 주요 트렌드와 기술의 발전이 있었다. 1930년대 인조네일 개발, 1950년대 페디큐어의 등장, 1970년대 스퀘어형 네일 유행, 1990년대 네일 시장의 급성장 등으로 구분된다.
- 각 시대별 유행 형태와 기술의 발전을 이해하면 고객 상담 및 트렌드 분석에 도움이 된다.''',
    'related_questions': [
      {'date': '2015년 10월', 'question_id': 36},
      {'date': '2015년 10월', 'question_id': 49},
      {'date': '2015년 7월', 'question_id': 36},
      {'date': '2015년 7월', 'question_id': 38},
      {'date': '2016년 1월', 'question_id': 39},
      {'date': '2016년 1월', 'question_id': 49},
      {'date': '2016년 4월', 'question_id': 37},
      {'date': '2016년 4월', 'question_id': 46},
      {'date': '2016년 7월', 'question_id': 36},
      {'date': '2016년 7월', 'question_id': 37},
    ],
  },
  "2. 손톱과 발톱의 구조 및 주요 성분": {
    'description':
        '''- 손톱과 발톱의 주성분은 케라틴(단백질)으로, 이는 죽은 세포로 구성되어 있다.
- 손톱은 약 12~18%의 수분을 함유하여 유연성과 탄력을 유지한다.
- 건강한 네일은 약 15~18%의 수분과 5~7%의 유분을 함유하며, 유연성과 부착력, 자연스러운 색상과 내구성을 갖추어야 한다.
- 손톱의 주요 구조로는 조근(네일 루트), 조모(매트릭스), 조상(네일 베드), 조체(네일 바디), 반월(루눌라), 큐티클, 에포니키움, 하조피(하이포니키움) 등이 있다.
- 네일 매트릭스(조모)는 손톱이 자라는 근원 부분으로, 모세혈관, 림프, 신경조직이 풍부하게 분포한다.
- 네일 베드(조상)는 네일 플레이트를 지지하며 영양을 공급하지만, 손톱의 신진대사를 직접적으로 담당하지는 않는다.
- 에포니키움은 손톱 뿌리 부분을 덮는 피부 조직이며, 이 부분이 각질화되어 큐티클이 된다.
- 큐티클은 손톱 주위를 덮는 얇은 각질층으로 외부로부터 손톱 뿌리를 보호한다.
- 하조피(하이포니키움)는 자유연(프리에지) 밑의 피부로, 외부 이물질 침투를 막는다.
- 손톱 밑의 구조에는 조근(네일 루트)은 포함되지 않는다(피부 속에 위치).
- 손톱의 구조적 명칭(기절골, 중절골, 말절골 등)과 손가락 뼈(수지골) 구분이 필요하다.
- 손가락뼈(수지골)는 각 손가락마다 3개(엄지는 2개)씩 총 14개로 구성된다.
- 손과 발의 뼈 구조는 각각의 기능에 따라 구분되며, 발목뼈는 7개, 발바닥뼈(중족골)는 5개로 구성된다.''',
    'related_questions': [
      {'date': '2015년 10월', 'question_id': 37},
      {'date': '2015년 10월', 'question_id': 39},
      {'date': '2015년 10월', 'question_id': 40},
      {'date': '2015년 10월', 'question_id': 41},
      {'date': '2015년 7월', 'question_id': 39},
      {'date': '2015년 7월', 'question_id': 42},
      {'date': '2015년 7월', 'question_id': 43},
      {'date': '2015년 7월', 'question_id': 45},
      {'date': '2015년 7월', 'question_id': 46},
      {'date': '2015년 7월', 'question_id': 47},
      {'date': '2016년 1월', 'question_id': 43},
      {'date': '2016년 1월', 'question_id': 46},
      {'date': '2016년 4월', 'question_id': 38},
      {'date': '2016년 4월', 'question_id': 40},
      {'date': '2016년 4월', 'question_id': 47},
      {'date': '2016년 4월', 'question_id': 49},
      {'date': '2016년 4월', 'question_id': 50},
      {'date': '2016년 7월', 'question_id': 39},
    ],
  },
  "3. 손톱과 발톱의 성장 및 건강": {
    'description':
        '''- 손톱의 성장 속도는 계절, 연령, 호르몬 변화 등 다양한 요인에 영향을 받으며, 피부 유형(예: 지성피부)과는 직접적인 연관이 없다.
- 손톱의 성장 속도는 손가락마다 다르며, 중지 손톱이 가장 빠르게 자란다.
- 남성이 여성보다 손톱 성장 속도가 빠르며, 여름철에 성장 속도가 증가한다.
- 발톱은 손톱보다 성장 속도가 느리다(약 절반).
- 건강한 손톱은 반투명하고 적당한 아치형, 표면이 매끈하며 윤기가 있고, 단단하고 탄력 있어야 한다.
- 건강한 손톱은 적당한 두께, 매끄러운 표면, 적당한 루눌라 크기, 균일한 색을 가진다.
- 반월(루눌라)의 크기와 두께는 건강과 직접적인 연관이 없다.
- 손톱의 성장과 건강은 네일 매트릭스(조근)의 기능과 밀접하게 연관된다.
- 손톱을 너무 짧게 자르면 내성발톱(오니코크립토시스)이 발생할 수 있다.
- 손톱의 주요 기능은 손끝 보호, 감각 보조, 물건을 잡거나 긁는 데 도움을 주는 것이며, 노폐물 분비 기능은 없다.''',
    'related_questions': [
      {'date': '2016년 1월', 'question_id': 43},
      {'date': '2016년 1월', 'question_id': 46},
      {'date': '2016년 1월', 'question_id': 47},
      {'date': '2016년 4월', 'question_id': 39},
      {'date': '2016년 4월', 'question_id': 41},
      {'date': '2016년 4월', 'question_id': 45},
      {'date': '2016년 7월', 'question_id': 46},
    ],
  },
  "4. 손톱의 이상증상 및 질환": {
    'description':
        '''- 교조증(Onychophagy)은 손톱을 물어뜯는 습관으로 인해 손톱이 정상적으로 자라지 못하는 증상이다.
- 교조증은 인조손톱 관리나 매니큐어 시술을 통해 습관 개선이 가능하다.
- 조갑비대증, 조갑위축증, 조내생증 등은 각각 손톱의 두꺼워짐, 위축, 살 속으로 파고드는 증상을 의미한다.
- 조갑박리증(오니코리시스)은 손톱이 네일베드에서 분리되는 증상으로, 감염 위험이 높아 네일 시술이 금지된다.
- 조갑종렬증(오니코렉시스)은 손톱이 세로로 갈라지거나 부서지는 증상으로, 영양 결핍이나 외부 자극, 노화 등이 원인이다.
- 기타 손톱 이상 증상(조갑위측증, 조갑비대증, 조갑익상편 등)은 감염이 동반되지 않으면 제한적으로 시술이 가능하다.
- 손톱 및 네일 주변의 다양한 질환(예: 오니키아, 오니코파지, 계란껍질 네일, 조갑종렬증, 조갑연화증 등)은 원인과 증상에 따라 구분된다.
- 감염성 질환(오니키아 등)은 위생처리가 미흡할 때 발생하며, 시술이 금지된다.
- 비감염성 질환(행네일, 조갑종렬증, 조갑연화증, 모반점 등)은 증상에 따라 시술 가능 여부가 다르다.
- 네일 병변의 원인은 영양 결핍, 질병, 습관(손톱 물어뜯기), 외상, 순환 장애 등 다양하다.
- 각 병변의 특징과 관리 방법(예: 인조손톱 부착, 영양 공급 등)을 숙지해야 한다.''',
    'related_questions': [
      {'date': '2015년 10월', 'question_id': 42},
      {'date': '2015년 10월', 'question_id': 50},
      {'date': '2015년 7월', 'question_id': 41},
      {'date': '2015년 7월', 'question_id': 48},
      {'date': '2015년 7월', 'question_id': 50},
      {'date': '2016년 1월', 'question_id': 37},
      {'date': '2016년 1월', 'question_id': 42},
      {'date': '2016년 1월', 'question_id': 50},
      {'date': '2016년 4월', 'question_id': 48},
      {'date': '2016년 7월', 'question_id': 45},
    ],
  },
  "5. 네일 기본 관리 작업과정 및 도구 사용": {
    'description':
        '''- 네일 기본 관리 과정은 손 소독 → 네일 폴리시 제거 → 프리에지 모양 만들기 → 큐티클 정리 → 컬러 도포 → 마무리 순서로 진행한다.
- 손톱 표면의 거칠음과 기복을 제거하여 자연네일을 매끄럽게 만들기 위해서는 샌딩 파일을 사용한다.
- 파일의 거칠기는 그릿(Grit) 숫자로 구분하며, 숫자가 낮을수록 거칠고 높을수록 미세하다.
- 네일파일은 다공성 재질로 알코올 소독 용기에 담가 소독하는 것이 적절하지 않다.
- 큐티클 니퍼와 네일 푸셔는 금속 재질이므로 자외선 소독기에 소독할 수 있다.
- 폴리시 바르는 기법 중 프리월은 네일을 가늘어 보이게 하는 효과가 있다(네일 양쪽을 남기고 중앙만 도포).
- 큐티클 오일은 네일과 주변 피부에 트리트먼트(영양, 보습, 보호) 효과를 주기 위해 사용한다.
- 각 도구(큐티클 니퍼, 아크릴릭 브러시, 팁 커터 등)는 용도에 맞게 정확히 사용해야 한다.
- 네일 도구는 용도에 따라 정확히 구분하여 사용해야 하며, 예를 들어 클리퍼는 손톱·발톱 전용, 팁 커터는 인조팁 전용이다.
- 네일 팁의 재질에는 아세테이트, 플라스틱, 나일론 등이 있으며, 아크릴은 팁 재질이 아니라 인조 손톱 제작에 사용되는 재료이다.
- 각 재료의 특성과 용도를 정확히 이해해야 시술의 안전성과 완성도를 높일 수 있다.''',
    'related_questions': [
      {'date': '2015년 10월', 'question_id': 43},
      {'date': '2015년 7월', 'question_id': 49},
      {'date': '2016년 1월', 'question_id': 36},
      {'date': '2016년 1월', 'question_id': 40},
      {'date': '2016년 1월', 'question_id': 41},
      {'date': '2016년 4월', 'question_id': 43},
      {'date': '2016년 7월', 'question_id': 40},
      {'date': '2016년 7월', 'question_id': 42},
      {'date': '2016년 7월', 'question_id': 47},
    ],
  },
  "6. 네일숍 위생 및 감염 예방": {
    'description':
        '''- 작업장 내 커튼은 먼지와 오염물질이 쌓이기 쉬우므로 자주 세탁하거나 청결을 유지해야 한다.
- 작업장 내에서 음식 섭취는 교차오염의 위험이 있으므로 금지해야 하며, 환기에 유의한다고 해도 위생에 적합하지 않다.
- 타월은 세탁·소독, 화학제품은 밀폐 보관, 금속 도구는 자외선 소독, 일회용 도구의 적절한 사용 등 위생관리가 필수적이다.
- 위생 처리가 미흡하면 감염성 질환이 발생할 수 있으므로, 도구의 소독과 위생 관리가 필수적이다.
- 소독에는 적절한 농도의 소독제(알코올 70%, 과산화수소 3% 등)를 사용해야 하며, 저농도(알코올 30%)는 효과가 없다.
- 네일 샵에서는 스프레이 형태의 화학물질 사용을 자제하고, 화학물질이 피부에 닿지 않도록 주의한다.
- 고객과 시술자의 안전을 위해 보호장갑 착용 등 안전수칙을 준수해야 한다.''',
    'related_questions': [
      {'date': '2015년 10월', 'question_id': 38},
      {'date': '2015년 10월', 'question_id': 43},
      {'date': '2015년 10월', 'question_id': 48},
      {'date': '2016년 1월', 'question_id': 48},
      {'date': '2016년 1월', 'question_id': 50},
      {'date': '2016년 7월', 'question_id': 38},
      {'date': '2016년 7월', 'question_id': 43},
      {'date': '2016년 7월', 'question_id': 47},
    ],
  },
  "7. 손과 발의 근육 및 뼈의 구조와 기능": {
    'description':
        '''- 손의 근육은 손가락의 움직임(벌림, 모음, 맞섬 등)을 담당하며, 자세 유지와 같은 지지대 역할은 하지 않는다.
- 엎침근(회내근)은 팔의 근육으로 손의 근육과 직접적인 관련이 없다.
- 반힘줄근(반건양근)은 다리의 근육이다.
- 손가락뼈(수지골)는 총 14개로 구성되어 있으며, 손가락의 운동과 지지 기능을 한다.
- 손가락 뼈의 주요 기능은 지지, 보호, 운동 가능하게 하는 것이며, 흡수기능은 없다.
- 발의 벌레근(충양근)은 발허리뼈 관절을 굴곡시키고, 외측 4개 발가락의 지골간관절을 신전시키는 역할을 한다.
- 손목과 손가락의 굽힘 운동은 굴근이 담당하며, 회내근과 회외근은 각각 손바닥을 위·아래로 돌리는 운동에 관여한다.
- 복재신경은 다리의 안쪽을 따라 분포하며, 종아리 뒤 바깥쪽이나 발뒤꿈치의 바깥쪽에 분포하지 않는다.
- 신경 및 근육의 정확한 위치와 기능을 이해하는 것은 시술 시 안전과 효과를 높이는 데 필수적이다.''',
    'related_questions': [
      {'date': '2015년 7월', 'question_id': 37},
      {'date': '2015년 7월', 'question_id': 40},
      {'date': '2016년 4월', 'question_id': 36},
      {'date': '2016년 4월', 'question_id': 42},
      {'date': '2016년 4월', 'question_id': 49},
      {'date': '2016년 7월', 'question_id': 41},
      {'date': '2016년 7월', 'question_id': 44},
      {'date': '2016년 7월', 'question_id': 49},
    ],
  },
  "8. 인체 및 손·발의 해부학적 구조": {
    'description':
        '''- 인체는 세포 → 조직 → 기관 → 계통 → 인체의 순서로 구성된다.
- 손가락의 뼈(수지골)는 기절골, 중절골, 말절골로 구성되며, 엄지는 중절골이 없다.
- 손의 근육에는 외전근(손가락을 벌림), 내전근(손가락을 모음), 대립근(엄지의 대립), 벌레근(중간근), 족배근(발의 근육) 등이 있다.
- 뼈의 구조는 골막, 골수, 골조직 등으로 구분되며, 골질은 뼈의 성분을 의미한다.''',
    'related_questions': [
      {'date': '2015년 10월', 'question_id': 41},
      {'date': '2015년 10월', 'question_id': 44},
      {'date': '2015년 10월', 'question_id': 47},
      {'date': '2016년 1월', 'question_id': 38},
      {'date': '2016년 1월', 'question_id': 44},
      {'date': '2016년 1월', 'question_id': 45},
    ],
  },
  "9. 네일숍 고객관리 및 서비스 마인드": {
    'description':
        '''- 고객의 잘못된 관리방법을 제품 판매로 연결하는 것은 바람직하지 않으며, 고객의 요구와 상태를 파악하고 맞춤형 관리방법을 제안해야 한다.
- 고객이 서비스에 불만족할 경우, 우선적으로 불만족 원인을 파악하고 해결방안을 모색하는 것이 중요하다.
- 고객관리카드에는 서비스와 직접적으로 관련된 정보만 기록해야 하며, 은행 계좌정보나 월수입 등은 기재하지 않는다.
- 고객관리카드에는 손·발의 질병 및 이상증상, 시술 시 주의사항, 고객이 원하는 서비스 종류 및 시술 내용 등 시술과 직접적으로 관련된 정보만 기록한다.
- 고객의 학력, 가족사항 등은 시술과 무관하며, 개인정보 보호 측면에서도 기록 대상이 아니다.
- 고객과의 소통은 서비스 품질 향상에 필수적이며, 관리 중에도 적절한 대화를 통해 고객의 요구와 상태를 파악해야 한다.
- 네일 제품 사용 시 알레르기 반응이 나타나면 즉시 원인 제품 사용을 중단해야 한다.
- 고객의 안전과 만족을 위해 위생적이고 전문적인 관리가 요구된다.''',
    'related_questions': [
      {'date': '2015년 10월', 'question_id': 45},
      {'date': '2015년 10월', 'question_id': 46},
      {'date': '2015년 7월', 'question_id': 44},
      {'date': '2016년 4월', 'question_id': 44},
      {'date': '2016년 7월', 'question_id': 48},
      {'date': '2016년 7월', 'question_id': 50},
    ],
  },
  "10. 네일 및 손톱의 구조와 기능": {
    'description':
        '''- 손톱은 여러 부위(조근, 조반월, 하조피 등)로 구성되어 있으며, 각 부위는 손톱의 성장, 보호, 미적 기능에 관여한다.
- 조근(네일 매트릭스)은 손톱이 자라기 시작하는 부위로, 세포 분열이 활발하게 일어난다.
- 루눌라(조반월)는 손톱 뿌리 쪽의 반달 모양 부분으로, 지나치게 선명하거나 크면 건강 이상을 시사할 수 있다.
- 손톱의 주요 기능은 손끝 보호, 미적·장식적 역할, 방어 기능 등이며, 분비기능은 없다.''',
    'related_questions': [
      {'date': '2015년 10월', 'question_id': 37},
      {'date': '2015년 10월', 'question_id': 39},
      {'date': '2015년 10월', 'question_id': 40},
      {'date': '2015년 10월', 'question_id': 41},
      {'date': '2016년 1월', 'question_id': 43},
      {'date': '2016년 1월', 'question_id': 46},
    ],
  },
};

class SummaryLecture3Page extends StatefulWidget {
  final String dbPath;

  SummaryLecture3Page({required this.dbPath});

  @override
  _SummaryLecture3PageState createState() => _SummaryLecture3PageState();
}

class _SummaryLecture3PageState extends State<SummaryLecture3Page>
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
    print('SummaryLecture3Page: Test mode enabled: $_isTestMode');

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
        'SummaryLecture3Page: Starting test mode timer: ${_testModeDuration.inSeconds} seconds');
    _testModeTimer = Timer(_testModeDuration, () {
      print('SummaryLecture3Page: Test mode timer expired - stopping audio');
      if (mounted && _isPlaying) {
        _audioPlayer.pause();
      }
    });
  }

  // 테스트 모드 타이머 취소
  void _cancelTestModeTimer() {
    if (_testModeTimer != null) {
      print('SummaryLecture3Page: Cancelling test mode timer');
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
          AudioSource.asset('audio/summary/lecture3.mp3'),
          preload: true,
        );
        print('DEBUG: AssetSource 오디오 로딩 성공');
      } catch (assetError) {
        print('DEBUG: AssetSource 실패: $assetError');

        // 방법 2: 다른 경로로 시도
        try {
          print('DEBUG: 전체 경로로 AssetSource 시도');
          await _audioPlayer.setAudioSource(
            AudioSource.asset('assets/audio/summary/lecture3.mp3'),
            preload: true,
          );
          print('DEBUG: 전체 경로 AssetSource 성공');
        } catch (fullPathError) {
          print('DEBUG: 전체 경로도 실패: $fullPathError');

          // 방법 3: BytesAudioSource (마지막 수단)
          try {
            print('DEBUG: BytesAudioSource로 fallback 시도');
            final ByteData data =
                await rootBundle.load('assets/audio/summary/lecture3.mp3');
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
        await rootBundle.load('assets/audio/summary/lecture3.mp3');
    final Uint8List bytes = data.buffer.asUint8List();

    // 임시 디렉토리에 파일 저장
    final Directory tempDir = await getTemporaryDirectory();
    final File tempFile = File('${tempDir.path}/temp_lecture3.mp3');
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
