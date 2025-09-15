import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class MediationTestPage extends StatefulWidget {
  @override
  _MediationTestPageState createState() => _MediationTestPageState();
}

class _MediationTestPageState extends State<MediationTestPage> {
  String _status = "대기 중...";
  RewardedAd? _testAd;

  @override
  void initState() {
    super.initState();
    _testMediationSetup();
  }

  void _testMediationSetup() async {
    setState(() {
      _status = "미디에이션 테스트 시작...";
    });

    _loadTestAd();
  }

  void _loadTestAd() {
    setState(() {
      _status += "\n\n📱 테스트 광고 로드 중...";
    });

    RewardedAd.load(
      adUnitId: 'ca-app-pub-3940256099942544/5224354917', // Google 테스트 ID
      request: AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (RewardedAd ad) {
          _testAd = ad;

          // ResponseInfo에서 미디에이션 정보 확인
          final responseInfo = ad.responseInfo;

          setState(() {
            _status += "\n\n✅ 광고 로드 성공!";
            _status += "\n\n📊 응답 정보:";
            _status += "\n• Response ID: ${responseInfo?.responseId ?? 'N/A'}";
            _status +=
                "\n• Mediation Adapter: ${responseInfo?.mediationAdapterClassName ?? 'N/A'}";

            // 로드된 광고 네트워크 정보
            if (responseInfo?.loadedAdapterResponseInfo != null) {
              final adapterInfo = responseInfo!.loadedAdapterResponseInfo!;
              _status += "\n\n🎯 로드된 광고 네트워크:";
              _status += "\n• Ad Source: ${adapterInfo.adSourceName}";
              _status += "\n• Ad Source ID: ${adapterInfo.adSourceId}";
              _status +=
                  "\n• Ad Source Instance: ${adapterInfo.adSourceInstanceName ?? 'N/A'}";
              _status += "\n• Latency: ${adapterInfo.latencyMillis}ms";

              // 에러 정보가 있으면 표시 (adError 사용)
              if (adapterInfo.adError != null) {
                _status += "\n• Error: ${adapterInfo.adError!.message}";
              }
            }

            // Unity Ads 확인
            if (responseInfo?.mediationAdapterClassName?.toLowerCase().contains(
                  'unity',
                ) ??
                false) {
              _status += "\n\n✅ Unity Ads 어댑터 감지됨!";
            } else if (responseInfo?.mediationAdapterClassName
                    ?.toLowerCase()
                    .contains('admob') ??
                false) {
              _status += "\n\n⚠️ AdMob 직접 광고가 로드됨 (Unity Ads 미작동)";
            } else {
              _status +=
                  "\n\n📌 어댑터: ${responseInfo?.mediationAdapterClassName ?? 'Unknown'}";
            }

            // 광고 네트워크 응답 정보들
            if (responseInfo?.adapterResponses != null &&
                responseInfo!.adapterResponses!.isNotEmpty) {
              _status += "\n\n📋 모든 어댑터 응답:";
              for (var adapter in responseInfo.adapterResponses!) {
                _status += "\n• ${adapter.adapterClassName}:";
                _status += "\n  - Latency: ${adapter.latencyMillis}ms";
                _status += "\n  - Ad Source: ${adapter.adSourceName}";

                // adError 속성 사용
                if (adapter.adError != null) {
                  _status += "\n  - Error Code: ${adapter.adError!.code}";
                  _status += "\n  - Error Message: ${adapter.adError!.message}";
                }
              }
            }
          });

          // 광고 해제
          ad.dispose();
        },
        onAdFailedToLoad: (LoadAdError error) {
          setState(() {
            _status += "\n\n❌ 광고 로드 실패:";
            _status += "\n• 에러 코드: ${error.code}";
            _status += "\n• 메시지: ${error.message}";
            _status += "\n• 도메인: ${error.domain}";

            // Response Info가 있으면 표시
            if (error.responseInfo != null) {
              _status += "\n\n📊 응답 정보:";
              _status +=
                  "\n• Response ID: ${error.responseInfo?.responseId ?? 'N/A'}";
              _status +=
                  "\n• Mediation Adapter: ${error.responseInfo?.mediationAdapterClassName ?? 'N/A'}";

              // 실패한 어댑터들 정보
              if (error.responseInfo?.adapterResponses != null) {
                _status += "\n\n📋 어댑터 응답들:";
                for (var adapter in error.responseInfo!.adapterResponses!) {
                  _status += "\n• ${adapter.adapterClassName}";
                  if (adapter.adError != null) {
                    _status += " - ${adapter.adError!.message}";
                  }
                }
              }
            }
          });
        },
      ),
    );
  }

  @override
  void dispose() {
    _testAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Unity Ads 미디에이션 테스트"),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "테스트 정보",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text("• Google 테스트 광고 ID 사용"),
                    Text("• Unity Ads 어댑터 확인"),
                    Text("• 미디에이션 체인 확인"),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: SelectableText(
                    _status,
                    style: TextStyle(fontFamily: 'monospace', fontSize: 12),
                  ),
                ),
              ),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _status = "재테스트 중...";
                });
                _loadTestAd();
              },
              child: Text("다시 테스트"),
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 48),
                backgroundColor: Colors.blue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
