 Implementation of House Ads Tracking System# Development Request: Implementation of House Ads Tracking System

## Project Context
We are implementing a house ads campaign strategy through AdMob to improve our app's fill rate. House ads are self-promotional advertisements that appear when no paying ads are available, allowing us to utilize empty ad slots for promoting our own services (newsletter subscriptions, premium features, etc.).

The house ads campaigns will be configured in AdMob Console with minimum eCPM (₩2) to ensure they only appear when no regular ads are available. This waterfall approach maintains revenue optimization while maximizing ad slot utilization.

## Development Scope
Add tracking and analytics capabilities to our existing ad implementation to monitor house ads performance without modifying the core ad serving logic.

## Required Implementation

### 1. Create House Ads Analytics Class
**New File:** `lib/house_ad_analytics.dart`

```dart
// house_ad_analytics.dart
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HouseAdAnalytics {
  static const String _keyHouseAdImpressions = 'house_ad_impressions';
  static const String _keyHouseAdClicks = 'house_ad_clicks';
  static const String _keyTotalAdRequests = 'total_ad_requests';
  static const String _keyFilledAds = 'filled_ads';
  
  // Check if the ad is a house ad
  static bool isHouseAd(Ad ad) {
    final responseInfo = ad.responseInfo;
    // House ads have no mediation adapter or use GADMAdapterGoogleAdMobAds
    return responseInfo?.mediationAdapterClassName == null ||
           responseInfo?.mediationAdapterClassName == 'GADMAdapterGoogleAdMobAds';
  }
  
  // Track ad impression
  static Future<void> trackImpression(String adType, Ad ad) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Increment total ad requests
    int totalRequests = prefs.getInt(_keyTotalAdRequests) ?? 0;
    await prefs.setInt(_keyTotalAdRequests, totalRequests + 1);
    
    // Increment filled ads count
    int filledAds = prefs.getInt(_keyFilledAds) ?? 0;
    await prefs.setInt(_keyFilledAds, filledAds + 1);
    
    if (isHouseAd(ad)) {
      // Increment house ad impressions
      int houseImpressions = prefs.getInt(_keyHouseAdImpressions) ?? 0;
      await prefs.setInt(_keyHouseAdImpressions, houseImpressions + 1);
      
      print('House ad impression: $adType, Total: ${houseImpressions + 1}');
    }
  }
  
  // Track house ad clicks
  static Future<void> trackClick() async {
    final prefs = await SharedPreferences.getInstance();
    int clicks = prefs.getInt(_keyHouseAdClicks) ?? 0;
    await prefs.setInt(_keyHouseAdClicks, clicks + 1);
  }
  
  // Calculate fill rate (including house ads)
  static Future<double> getFillRate() async {
    final prefs = await SharedPreferences.getInstance();
    int totalRequests = prefs.getInt(_keyTotalAdRequests) ?? 0;
    int filledAds = prefs.getInt(_keyFilledAds) ?? 0;
    
    if (totalRequests == 0) return 0.0;
    return (filledAds / totalRequests) * 100;
  }
  
  // Get house ad statistics
  static Future<Map<String, dynamic>> getStats() async {
    final prefs = await SharedPreferences.getInstance();
    
    return {
      'fillRate': await getFillRate(),
      'houseAdImpressions': prefs.getInt(_keyHouseAdImpressions) ?? 0,
      'houseAdClicks': prefs.getInt(_keyHouseAdClicks) ?? 0,
      'totalAdRequests': prefs.getInt(_keyTotalAdRequests) ?? 0,
      'filledAds': prefs.getInt(_keyFilledAds) ?? 0,
    };
  }
}
```

### 2. Update App Open Ad Tracking
**File to Modify:** `lib/splash_screen.dart`

Add import at the top:
```dart
import 'house_ad_analytics.dart';
```

Modify the `_showAppOpenAd()` method to include tracking:
```dart
void _showAppOpenAd() {
  if (_isShowingAd) {
    print("SplashScreen: Already showing ad.");
    return;
  }

  if (_appOpenAd == null) {
    print("SplashScreen: No ad to show. Going to home.");
    _goToHome();
    return;
  }
  
  print("SplashScreen: Attempting to show app open ad");
  _isShowingAd = true;

  _appOpenAd!.fullScreenContentCallback = FullScreenContentCallback(
    onAdShowedFullScreenContent: (ad) {
      print("SplashScreen: AppOpenAd shown");
      // ADD: Track house ad impression
      HouseAdAnalytics.trackImpression('app_open', ad);
    },
    onAdClicked: (ad) {
      // ADD: Track house ad click if applicable
      if (HouseAdAnalytics.isHouseAd(ad)) {
        HouseAdAnalytics.trackClick();
      }
    },
    onAdDismissedFullScreenContent: (ad) {
      print("SplashScreen: AppOpenAd dismissed");
      ad.dispose();
      _appOpenAd = null;
      _goToHome();
    },
    onAdFailedToShowFullScreenContent: (ad, error) {
      print("SplashScreen: AppOpenAd failed to show: $error");
      ad.dispose();
      _appOpenAd = null;
      _isShowingAd = false;
      _goToHome();
    },
  );

  _appOpenAd!.show();
}
```

### 3. Update Interstitial Ad Tracking
**Files to Modify:** 
- `lib/random_bookmark.dart`
- `lib/ox_bookmark.dart`
- `lib/ox_wronganswer.dart`
- `lib/random_wronganswer.dart`
- `lib/home.dart`
- `lib/question_list_page.dart`
- `lib/audio_listen.dart`

Add import at the top of each file:
```dart
import 'house_ad_analytics.dart';
```

Modify the interstitial ad loading methods. Example for `random_bookmark.dart`:
```dart
void _loadInterstitialAd() {
  InterstitialAd.load(
    adUnitId: AdHelper.interstitialAdUnitId,
    request: const AdRequest(),
    adLoadCallback: InterstitialAdLoadCallback(
      onAdLoaded: (InterstitialAd ad) {
        _interstitialAd = ad;
        _isAdLoaded = true;
        
        // ADD: Set up fullscreen content callback with tracking
        _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
          onAdShowedFullScreenContent: (ad) {
            // Track house ad impression
            HouseAdAnalytics.trackImpression('interstitial', ad);
          },
          onAdClicked: (ad) {
            // Track house ad click if applicable
            if (HouseAdAnalytics.isHouseAd(ad)) {
              HouseAdAnalytics.trackClick();
            }
          },
          onAdDismissedFullScreenContent: (ad) {
            ad.dispose();
            setState(() => _isAdLoaded = false);
            final adState = Provider.of<AdState>(context, listen: false);
            if (!adState.adsRemoved) {
              _loadInterstitialAd();
            }
          },
          onAdFailedToShowFullScreenContent: (ad, error) {
            ad.dispose();
            setState(() => _isAdLoaded = false);
            final adState = Provider.of<AdState>(context, listen: false);
            if (!adState.adsRemoved) {
              _loadInterstitialAd();
            }
          },
        );
      },
      onAdFailedToLoad: (LoadAdError error) {
        print('InterstitialAd failed to load: $error');
        _interstitialAd = null;
        _isAdLoaded = false;
      },
    ),
  );
}
```

### 4. Update Rewarded Ad Tracking
**Files to Modify:**
- `lib/audio_select.dart`
- `lib/summary_select.dart`
- `lib/random_select.dart`
- `lib/home.dart`
- `lib/question_select.dart`




Add import at the top of each file:
```dart
import 'house_ad_analytics.dart';
```

Modify the rewarded ad loading methods. Example for `audio_select.dart`:
```dart
void _loadRewardedAd() {
  print('Attempting to load RewardedAd...');
  RewardedAd.load(
    adUnitId: AdHelper.rewardedAdUnitId,
    request: const AdRequest(),
    rewardedAdLoadCallback: RewardedAdLoadCallback(
      onAdLoaded: (ad) {
        print('RewardedAd loaded successfully');
        setState(() {
          _rewardedAd = ad;
          _isAdLoaded = true;
        });
        
        _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
          onAdShowedFullScreenContent: (ad) {
            // ADD: Track house ad impression
            HouseAdAnalytics.trackImpression('rewarded', ad);
          },
          onAdClicked: (ad) {
            // ADD: Track house ad click if applicable
            if (HouseAdAnalytics.isHouseAd(ad)) {
              HouseAdAnalytics.trackClick();
            }
          },
          onAdDismissedFullScreenContent: (ad) {
            print('Ad dismissed');
            ad.dispose();
            setState(() {
              _isAdLoaded = false;
            });
            final adState = Provider.of<AdState>(context, listen: false);
            if (!adState.adsRemoved) {
              _loadRewardedAd();
            }
          },
          onAdFailedToShowFullScreenContent: (ad, error) {
            print('Ad failed to show: $error');
            ad.dispose();
            setState(() {
              _isAdLoaded = false;
            });
            final adState = Provider.of<AdState>(context, listen: false);
            if (!adState.adsRemoved) {
              _loadRewardedAd();
            }
          },
        );
      },
      onAdFailedToLoad: (error) {
        print('RewardedAd failed to load: $error');
        setState(() {
          _isAdLoaded = false;
          _rewardedAd = null;
        });
      },
    ),
  );
}
```


## House Ad Statistics
Firebase Analytics 
Firebase Console → Analytics → Events


// house_ad_analytics.dart 수정
import 'package:firebase_analytics/firebase_analytics.dart';

class HouseAdAnalytics {
  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  
  // 하우스 광고 노출 추적
  static Future<void> trackImpression(String adType, Ad ad) async {
    if (isHouseAd(ad)) {
      // Firebase Analytics로 이벤트 전송
      await _analytics.logEvent(
        name: 'house_ad_impression',
        parameters: {
          'ad_type': adType,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
    }
  }
  
  // 하우스 광고 클릭 추적
  static Future<void> trackClick(String adType) async {
    await _analytics.logEvent(
      name: 'house_ad_click',
      parameters: {
        'ad_type': adType,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
    );
  }
}

## Implementation Notes

1. **No Core Logic Changes**: The existing ad serving logic remains unchanged. We're only adding tracking capabilities on top of the current implementation.

2. **Backward Compatible**: All tracking is additive and won't affect existing functionality if house ads aren't configured in AdMob.

3. **Performance Impact**: Minimal - only adds lightweight SharedPreferences operations during ad events.

4. **Testing Recommendations**:
   - Test with both test ads and production ads
   - Verify tracking data is correctly stored in SharedPreferences
   - Confirm no crashes occur when responseInfo is null

5. **AdMob Console Configuration** (Separate from code changes):
   - Set up house ad campaigns with ₩2 eCPM
   - Create creatives for newsletter signup, premium features, etc.
   - Target specific ad units (interstitial, rewarded, app open)

## Expected Outcomes

After implementation:
- **Improved Fill Rate**: Empty ad slots will show house ads instead of remaining blank
- **Analytics Visibility**: Track house ad performance (impressions, clicks, CTR)
- **Revenue Optimization**: Regular ads still prioritized due to waterfall structure
- **Marketing Opportunities**: Promote internal services when no paying ads available


Please proceed with the implementation and let me know if you need any clarification or encounter any issues during development.