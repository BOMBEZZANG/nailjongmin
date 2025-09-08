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
  "1. 큐티클 및 손톱 관리의 기본 원칙": {
    'description':
        '''- 큐티클은 손톱을 보호하는 역할을 하며, 죽은 각질이지만 모두 제거하는 것은 바람직하지 않다. 반드시 필요한 부분만 부드럽게 정리해야 하며, 과도한 제거는 감염 및 손상 위험을 높인다.
- 큐티클 정리 시 에포니키움(살아있는 피부 조직)까지 밀거나 힘을 주는 것은 출혈 및 손상을 유발할 수 있으므로 주의해야 한다.
- 큐티클 정리를 위한 대표 도구는 니퍼이며, 큐티클을 정밀하게 잘라내는 데 사용한다. 푸셔는 45도 각도로 사용하여 손톱 표면에 손상을 주지 않도록 한다.
- 큐티클 오일은 큐티클 정리 전후에 사용하여 피부를 부드럽게 하고 보호한다.
- 손톱 모양 만들기는 매니큐어, 페디큐어 등 모든 네일 관리의 기초 단계로, 손톱의 건강과 미관을 위해 적절한 형태(예: 남성은 둥근형)를 선택한다.
- 파일링은 한 방향으로 부드럽게 진행해야 손톱 층이 벌어지는 것을 방지할 수 있다.
- 손톱 표면에 착색이 남았을 때는 네일 표백제를 사용하여 제거한다.
- 손 소독은 모든 네일 시술의 첫 단계로, 위생 관리의 기본이다.
- 큐티클 정리는 필요 이상으로 하지 않으며, 손톱과 피부의 건강을 최우선으로 고려한다.
- 큐티클 니퍼, 푸셔 등 도구는 시술 후마다 반드시 소독하여 교차 감염을 예방해야 한다.
- 습식매니큐어는 손을 물에 담가 큐티클을 부드럽게 한 후 손톱 관리, 마사지, 컬러링 등 기본적인 네일 관리 과정을 포함한다.''',
    'related_questions': [
      {'date': '2015년 10월', 'question_id': 51},
      {'date': '2015년 10월', 'question_id': 58},
      {'date': '2015년 7월', 'question_id': 57},
      {'date': '2016년 1월', 'question_id': 54},
      {'date': '2016년 1월', 'question_id': 59},
      {'date': '2016년 4월', 'question_id': 54},
      {'date': '2016년 4월', 'question_id': 59},
      {'date': '2016년 7월', 'question_id': 51},
      {'date': '2016년 7월', 'question_id': 55},
      {'date': '2016년 7월', 'question_id': 58},
      {'date': '2016년 7월', 'question_id': 59},
      {'date': '2016년 7월', 'question_id': 60},
    ],
  },
  "2. 네일 팁 및 폼의 선택과 부착 방법": {
    'description':
        '''- 네일 팁은 자연손톱과 동일하거나 약간 큰 사이즈를 선택해야 자연스럽게 밀착되고 손톱 손상을 줄일 수 있다.
- 팁은 자연 손톱의 폭과 곡선에 맞는 적절한 크기를 선택해야 하며, 너무 작은 팁은 들뜸이나 부착 불량을 유발할 수 있다.
- 자연 손톱이 크고 납작한 경우에는 평평한 형태의 팁을 사용하는 것이 적합하며, 커브가 심한 팁은 부적합하다.
- 팁 부착 시 45° 각도로 자연손톱에 밀착시켜 공기 유입을 최소화하고, 팁이 들뜨거나 떨어지는 것을 방지한다.
- 팁이 너무 작거나 큐티클에 너무 가까우면 손상 위험이 있으며, 팁이 너무 길거나 전체를 덮으면 자연손톱에 부담을 줄 수 있다.
- 팁은 손톱의 절반 이상을 덮지 않도록 부착하는 것이 원칙이다.
- 팁의 웰 부분 형태에 따라 풀 웰, 하프 웰로 구분된다.
- 팁 오버레이 시 자연손톱의 표면을 거칠게(에칭) 하여 접착력을 높이고, 프리프라이머는 자연손톱에만 도포한다.
- 네일 폼 장착 시 자연 손톱과 폼 사이가 밀착되도록 하며, 폼의 각도는 손톱 모양과 연장 방향에 따라 조절한다.
- 폼은 하이포니키움(손톱 밑 살)이 손상되지 않도록 주의하며, 비틀리지 않게 균형을 맞추는 것이 중요하다.''',
    'related_questions': [
      {'date': '2015년 10월', 'question_id': 55},
      {'date': '2015년 10월', 'question_id': 60},
      {'date': '2016년 1월', 'question_id': 57},
      {'date': '2016년 1월', 'question_id': 59},
      {'date': '2016년 4월', 'question_id': 57},
      {'date': '2016년 7월', 'question_id': 53},
    ],
  },
  "3. 인조네일(아크릴, 젤, 팁 등) 시술 및 보수의 원칙": {
    'description':
        '''- 인조네일 보수의 목적은 위생적이고 건강한 네일 상태 유지, 견고성과 미용 효과의 지속, 감염 예방 등이다.
- 보수 시 들뜬 부분은 파일로 부드럽게 갈아내고, 보수 부위에만 프라이머를 바른 후 인조 재료를 올려야 한다.
- 프라이머는 아크릴릭 네일의 접착력을 높이기 위해 소량만 얇게 1회 도포한다. 과도한 도포는 손톱과 피부에 자극을 줄 수 있다.
- 프라이머는 단백질을 화학적으로 녹여 접착을 돕고, 피부에 닿으면 화상을 입힐 수 있으므로 주의가 필요하다.
- 프라이머는 인조네일과 자연손톱의 접착력을 높여주며, 산성 성분이 포함된 경우가 많고, 피부에 닿으면 화상을 입힐 수 있다.
- 프라이머는 자연손톱을 강하게 하는 기능이 없으며, 알칼리 성분이 아니다.
- 아크릴릭 네일 보수 시 들뜬 부분에 오일을 도포하는 것은 금지되며, 오일은 큐티클 정리 후 마무리 단계에서만 사용한다.
- 보수 과정에서는 들뜬 부분 경계를 파일링하여 매끄럽게 하고, 새로 자란 자연손톱 부분에 프라이머를 바른다.
- 인조네일의 원활한 제거는 보수 목적이 아니라 제거 절차에 해당한다.
- 원톤 스컬프처 제거 시 100% 아세톤을 사용해 녹이는 것이 일반적이며, 파일링만으로 제거하면 손톱 손상이 크다.
- 인조네일 오버레이 시 실크, 아크릴, 젤 등 보강용 소재를 사용하며, 파일은 연마 도구로 사용된다.''',
    'related_questions': [
      {'date': '2015년 10월', 'question_id': 54},
      {'date': '2015년 10월', 'question_id': 56},
      {'date': '2016년 1월', 'question_id': 53},
      {'date': '2016년 1월', 'question_id': 55},
      {'date': '2016년 1월', 'question_id': 58},
      {'date': '2016년 4월', 'question_id': 51},
      {'date': '2016년 4월', 'question_id': 53},
      {'date': '2016년 7월', 'question_id': 52},
      {'date': '2016년 7월', 'question_id': 57},
    ],
  },
  "4. 네일 연장 및 오버레이 시술의 기본 원칙": {
    'description':
        '''- 네일 종이 폼은 스컬프처 네일 연장 시 사용하며, 일회용으로 위생적이다. 디자인 UV젤 팁 오버레이에는 주로 팁을 사용하고 종이 폼은 사용하지 않는다.
- 팁 위드 랩 시술에서는 실크, 파이버 등 랩 재료와 젤 글루, 글루 드라이를 사용하며, 아크릴 파우더는 사용하지 않는다.
- 아크릴릭 시술에서 핀칭(Pinching)은 손톱의 C커브를 형성하여 강도와 미적 효과를 높이기 위해 실시한다.
- 아크릴릭 네일 제거는 아세톤을 적신 솜을 네일 위에 올리고 호일로 감싸 30분 정도 불린 후 오렌지 우드스틱으로 밀어서 떼어내는 것이 가장 안전하다.''',
    'related_questions': [
      {'date': '2015년 7월', 'question_id': 51},
      {'date': '2015년 7월', 'question_id': 53},
      {'date': '2015년 7월', 'question_id': 54},
      {'date': '2015년 7월', 'question_id': 58},
    ],
  },
  "5. 젤 네일 및 UV/LED 경화 시스템": {
    'description':
        '''- UV젤은 자외선 램프(UV 램프) 조사에 의해 경화되는 네일 재료로, 젤이 자외선에 반응해 단단하게 굳는다.
- UV젤 네일은 젤 형태의 재료가 자외선(UV) 램프에 의해 경화되는 방식이다. 파우더와 혼합되어 단단해지는 것이 아니다.
- UV젤은 상온에서 경화되지 않으며, 반드시 UV램프를 이용해야 한다.
- 젤 네일은 끈적한 점성, 뛰어난 투명도와 광택, 일반 네일 리무버로는 제거되지 않는 특성을 가진다.
- 라이트 큐어드 젤은 UV 또는 LED 등 특수한 빛에 노출시켜 경화되는 젤 네일 재료로, 자연 경화가 아닌 광경화 방식이다.
- 젤 큐어링 시 히팅 현상(열감, 통증)이 발생할 수 있으며, 이는 젤을 두껍게 바르거나 손톱이 얇은 경우 쉽게 나타난다.
- 히팅 현상 발생 시 즉시 손을 램프에서 빼서 화상이나 손상 위험을 줄여야 하며, 젤을 얇게 여러 번 바르고 큐어링하는 것이 효과적이다.
- 투웨이 젤은 접착력이나 마감에 사용되며, 두께 형성에는 적합하지 않다.
- 젤 네일 보수 시에는 전용 빌더 젤이나 보수용 젤을 사용해야 한다.''',
    'related_questions': [
      {'date': '2015년 10월', 'question_id': 53},
      {'date': '2015년 7월', 'question_id': 59},
      {'date': '2016년 1월', 'question_id': 51},
      {'date': '2016년 1월', 'question_id': 56},
      {'date': '2016년 4월', 'question_id': 56},
      {'date': '2016년 7월', 'question_id': 52},
      {'date': '2016년 7월', 'question_id': 56},
    ],
  },
  "6. 프렌치 스컬프처와 스마일 라인": {
    'description':
        '''- 프렌치 스컬프처는 손톱 끝(프리에지)에 내추럴 파우더, 네일 베드에는 핑크 또는 클리어 파우더를 사용한다.
- 스마일 라인은 손톱 끝에 곡선 형태로 선명하고 좌우 대칭, 균일하게 형성되어야 하며, 일자 라인이나 비대칭은 올바르지 않다.
- 스마일 라인은 미관상 좌우 대칭의 밸런스가 매우 중요하며, 자연스러움보다 대칭성이 우선시된다.
- 인조네일의 아름다운 구조는 옆선의 자연스러운 연결, 볼록/오목의 균형, 적절한 하이포인트 위치, 적당한 길이와 비율이 중요하다.''',
    'related_questions': [
      {'date': '2016년 1월', 'question_id': 52},
      {'date': '2016년 1월', 'question_id': 58},
      {'date': '2016년 4월', 'question_id': 60},
      {'date': '2016년 7월', 'question_id': 54},
    ],
  },
  "7. 네일 폴리시 및 컬러링의 올바른 방법": {
    'description':
        '''- 네일 폴리시는 손톱 가장자리 피부에 최대한 가깝게 도포해야 완성도가 높고 미관상 깔끔하다.
- 2~3회 도포가 일반적이며, 한 번만 바르면 색상이 고르지 않을 수 있다.
- 폴리시를 흔들 때는 손바닥 사이에서 굴려 섞어야 하며, 위아래로 흔들면 기포가 생길 수 있다.
- 네일 리무버는 폴리시를 제거하는 용도이지만, 이미 남은 착색까지 완전히 제거하지는 못한다.
- 베이스코트는 착색 방지와 폴리시 부착력 강화, 탑코트는 광택 및 내구성 향상이 주된 기능이며, 손톱에 영양을 주는 기능은 없다.
- 손톱이 길고 가늘어 보이도록 연출하는 슬림 라인(slim line) 컬러링은 양쪽 사이드를 남기고 중앙에만 컬러를 칠한다.
- 프렌치 컬러링은 손톱 끝 프리에지 부분에 U자 형태로 컬러링하는 것이 표준이며, 색상은 흰색뿐만 아니라 다양한 밝은 색이 사용될 수 있다.
- 컬러링 시 폴리시 브러시의 각도는 30~45도가 적합하며, 90도는 바르기에 부적합하다.
- 베이스코트는 착색을 방지하고, 폴리시는 얇게 바르는 것이 좋으며, 탑코트는 광택과 보호 역할을 한다.''',
    'related_questions': [
      {'date': '2015년 10월', 'question_id': 52},
      {'date': '2015년 7월', 'question_id': 52},
      {'date': '2015년 7월', 'question_id': 60},
      {'date': '2016년 1월', 'question_id': 58},
      {'date': '2016년 4월', 'question_id': 58},
      {'date': '2016년 7월', 'question_id': 55},
      {'date': '2016년 7월', 'question_id': 59},
    ],
  },
  "8. 매니큐어 및 페디큐어의 작업 과정과 도구": {
    'description':
        '''- 매니큐어와 페디큐어는 손/발톱의 위생적 관리, 모양 만들기, 큐티클 정리, 마사지, 컬러링 등 일련의 절차로 구성된다.
- 습식매니큐어는 손을 물에 담가 큐티클을 부드럽게 한 후 진행한다.
- 페디큐어 작업에서 손소독 후 족욕(발 담그기)은 각질과 큐티클을 부드럽게 하여 이후 작업을 수월하게 한다.
- 페디큐어 시 발가락 사이에 토우세퍼레이터를 사용하여 컬러링 작업 공간을 확보한다.
- 페디큐어에 사용하는 도구로는 니퍼, 콘커터, 토우세퍼레이터 등이 있으며, 액티베이터는 인조네일 시술에 주로 사용된다.
- 페디큐어는 발과 발톱을 모두 관리하는 종합적인 시술이다.
- 페디큐어 시술은 위생을 위해 반드시 소독부터 시작하며, 폴리시 제거, 발톱 모양 만들기, 큐티클 오일 바르기, 큐티클 정리 순으로 진행한다.
- 굳은살(각질) 제거에는 콘커터를 사용하며, 모든 각질에 무분별하게 사용하지 않는다.
- 페디파일은 족문 방향(발바닥 피부 결 방향)으로 사용해야 피부 손상을 줄일 수 있다.
- 파고드는 발톱(내성발톱) 예방을 위해 발톱은 일자형으로 깎는다.''',
    'related_questions': [
      {'date': '2015년 10월', 'question_id': 57},
      {'date': '2015년 10월', 'question_id': 59},
      {'date': '2015년 7월', 'question_id': 55},
      {'date': '2015년 7월', 'question_id': 56},
      {'date': '2016년 1월', 'question_id': 56},
      {'date': '2016년 1월', 'question_id': 60},
      {'date': '2016년 4월', 'question_id': 52},
      {'date': '2016년 4월', 'question_id': 55},
    ],
  },
  "9. 위생 및 감염 예방 관리": {
    'description':
        '''- 네일 시술 도구(니퍼, 푸셔 등)는 고객 시술 후마다 반드시 소독해야 하며, 하루 한 번만 소독하는 것은 불충분하다.
- 손 소독은 모든 네일 시술의 첫 단계로, 감염 예방과 청결한 시술 환경 조성을 위해 필수적이다.
- 위생적 네일 관리와 도구 소독은 교차 감염 및 질병 예방의 핵심이다.''',
    'related_questions': [
      {'date': '2016년 1월', 'question_id': 54},
      {'date': '2016년 1월', 'question_id': 59},
      {'date': '2016년 4월', 'question_id': 59},
      {'date': '2016년 7월', 'question_id': 60},
    ],
  },
  "10. 네일 재료의 종류와 용도": {
    'description':
        '''- 네일 오버레이(보강)에는 실크, 아크릴, 젤 등 보강용 소재가 사용되며, 파일은 연마 도구로 사용된다.
- 네일 표백제는 손톱 착색 제거에 사용되며, 네일 화이트너는 손톱을 하얗게 보이게 하는 용도, 네일 보강제는 손톱 강화에 사용된다.
- 액티베이터는 실크 익스텐션 등 인조네일 시술에 사용되며, 페디큐어에는 필수 재료가 아니다.''',
    'related_questions': [
      {'date': '2016년 1월', 'question_id': 56},
      {'date': '2016년 4월', 'question_id': 53},
      {'date': '2016년 7월', 'question_id': 55},
    ],
  },
  "11. 네일 디자인 및 형태 선택": {
    'description':
        '''- 남성 매니큐어에 가장 적합한 손톱 모양은 둥근형으로, 자연스럽고 깔끔한 인상을 준다.
- 오발형, 아몬드형은 여성적이고 길게 보이는 효과가 있으며, 사각형은 손끝이 넓어 보일 수 있다.
- 인조네일의 길이는 적절해야 하며, 길다고 해서 반드시 아름다운 것은 아니다.
- 네일 디자인의 완성도는 손톱의 형태, 길이, 구조적 균형에 의해 결정된다.''',
    'related_questions': [
      {'date': '2016년 1월', 'question_id': 58},
      {'date': '2016년 4월', 'question_id': 54},
    ],
  },
};

class SummaryLecture4Page extends StatefulWidget {
  final String dbPath;

  SummaryLecture4Page({required this.dbPath});

  @override
  _SummaryLecture4PageState createState() => _SummaryLecture4PageState();
}

class _SummaryLecture4PageState extends State<SummaryLecture4Page>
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
    print('SummaryLecture4Page: Test mode enabled: $_isTestMode');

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
        'SummaryLecture4Page: Starting test mode timer: ${_testModeDuration.inSeconds} seconds');
    _testModeTimer = Timer(_testModeDuration, () {
      print('SummaryLecture4Page: Test mode timer expired - stopping audio');
      if (mounted && _isPlaying) {
        _audioPlayer.pause();
      }
    });
  }

  // 테스트 모드 타이머 취소
  void _cancelTestModeTimer() {
    if (_testModeTimer != null) {
      print('SummaryLecture4Page: Cancelling test mode timer');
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
          AudioSource.asset('audio/summary/lecture4.mp3'),
          preload: true,
        );
        print('DEBUG: AssetSource 오디오 로딩 성공');
      } catch (assetError) {
        print('DEBUG: AssetSource 실패: $assetError');

        // 방법 2: 다른 경로로 시도
        try {
          print('DEBUG: 전체 경로로 AssetSource 시도');
          await _audioPlayer.setAudioSource(
            AudioSource.asset('assets/audio/summary/lecture4.mp3'),
            preload: true,
          );
          print('DEBUG: 전체 경로 AssetSource 성공');
        } catch (fullPathError) {
          print('DEBUG: 전체 경로도 실패: $fullPathError');

          // 방법 3: BytesAudioSource (마지막 수단)
          try {
            print('DEBUG: BytesAudioSource로 fallback 시도');
            final ByteData data =
                await rootBundle.load('assets/audio/summary/lecture4.mp3');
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
        await rootBundle.load('assets/audio/summary/lecture4.mp3');
    final Uint8List bytes = data.buffer.asUint8List();

    // 임시 디렉토리에 파일 저장
    final Directory tempDir = await getTemporaryDirectory();
    final File tempFile = File('${tempDir.path}/temp_lecture4.mp3');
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
