import '../../../core/theme/foundation/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/services/remote_config/remote_config_service.dart';
import '../../../core/ui/layouts/default_layout.dart';
import '../../../core/ui/feedback/app_loading_indicator.dart';

/// 임베디드 Street View를 표시하는 화면
class StreetViewScreen extends ConsumerStatefulWidget {
  static const String routeName = 'street_view';

  final double latitude;
  final double longitude;
  final String placeName;

  const StreetViewScreen({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.placeName,
  });

  @override
  ConsumerState<StreetViewScreen> createState() => _StreetViewScreenState();
}

class _StreetViewScreenState extends ConsumerState<StreetViewScreen> {
  InAppWebViewController? webViewController;
  bool isLoading = true;

  String get streetViewHtml {
    // Remote Config에서 Google Maps Web API 키 가져오기 (플랫폼 상관없이 동일)
    final apiKey = RemoteConfigService.instance.googleMapsWebKey;
    return '''
    <!DOCTYPE html>
    <html>
    <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Street View</title>
        <style>
            body, html {
                margin: 0;
                padding: 0;
                height: 100%;
                font-family: -apple-system, BlinkMacSystemFont, sans-serif;
            }
            #streetview {
                height: 100vh;
                width: 100%;
            }
            .loading {
                position: absolute;
                top: 50%;
                left: 50%;
                transform: translate(-50%, -50%);
                text-align: center;
                z-index: 1000;
            }
            .error-message {
                position: absolute;
                top: 50%;
                left: 50%;
                transform: translate(-50%, -50%);
                text-align: center;
                background: rgba(255, 255, 255, 0.9);
                padding: 20px;
                border-radius: 8px;
                box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            }
            .info-hint {
                position: absolute;
                top: 10px;
                left: 50%;
                transform: translateX(-50%);
                background: rgba(0, 0, 0, 0.7);
                color: white;
                padding: 8px 12px;
                border-radius: 16px;
                font-size: 12px;
                z-index: 1000;
                pointer-events: none;
                opacity: 1;
                transition: opacity 0.3s ease;
            }
            .info-hint.hidden {
                opacity: 0;
            }
        </style>
    </head>
    <body>
        <div id="streetview"></div>
        <div id="error" class="error-message" style="display: none;">
            <h3>Street View를 사용할 수 없습니다</h3>
            <p>이 위치에서는 Street View 이미지를 제공하지 않습니다.</p>
        </div>

        <script>
            let streetView;
            
            function initStreetView() {
                streetView = new google.maps.StreetViewPanorama(
                    document.getElementById("streetview"),
                    {
                        position: { lat: ${widget.latitude}, lng: ${widget.longitude} },
                        pov: { heading: 0, pitch: 0 },
                        zoom: 1,
                        addressControl: false,
                        linksControl: true,
                        panControl: true,
                        enableCloseButton: false,
                        fullscreenControl: false,
                        motionTracking: false,
                        motionTrackingControl: false,
                        showRoadLabels: true
                    }
                );

                // 위치 마커 추가
                const marker = new google.maps.Marker({
                    position: { lat: ${widget.latitude}, lng: ${widget.longitude} },
                    map: streetView.getMap(),
                    title: '${widget.placeName}',
                    icon: {
                        url: 'https://maps.google.com/mapfiles/ms/icons/red-dot.png',
                        scaledSize: new google.maps.Size(40, 40)
                    }
                });

                // Street View 상태 변경 감지
                streetView.addListener('status_changed', function() {
                    const errorEl = document.getElementById('error');
                    const hintEl = document.getElementById('info-hint');
                    
                    console.log('Street View 상태:', streetView.getStatus());
                    
                    if (streetView.getStatus() === 'OK') {
                        if (errorEl) errorEl.style.display = 'none';
                        
                        // Street View 로드 완료 후 힌트 표시
                        console.log('Street View 로드 완료, 4초 후 힌트 숨김 예정');
                        setTimeout(() => {
                            if (hintEl) {
                                console.log('힌트 숨김 실행');
                                hintEl.classList.add('hidden');
                            }
                        }, 4000); // 4초 후 힌트 숨김
                    } else {
                        console.log('Street View 로드 실패');
                        if (errorEl) errorEl.style.display = 'block';
                        if (hintEl) hintEl.style.display = 'none';
                    }
                });

                // 초기 로딩 상태 체크
                setTimeout(() => {
                    if (streetView.getStatus() !== 'OK') {
                        console.log('초기 로딩 체크: Street View 사용 불가');
                        const errorEl = document.getElementById('error');
                        if (errorEl) errorEl.style.display = 'block';
                    }
                }, 5000);
            }


            // Google Maps API 로드 실패 시 에러 처리
            function handleGoogleMapsError() {
                document.getElementById('loading').style.display = 'none';
                const errorEl = document.getElementById('error');
                errorEl.innerHTML = '<h3>지도 서비스 오류</h3><p>Google Maps를 로드할 수 없습니다.</p>';
                errorEl.style.display = 'block';
            }
        </script>
        
        <!-- Google Maps JavaScript API -->
        <script async defer 
            src="https://maps.googleapis.com/maps/api/js?key=$apiKey&callback=initStreetView&libraries=geometry"
            onerror="handleGoogleMapsError()">
        </script>
    </body>
    </html>
    ''';
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);

    return DefaultLayout(
      appBar: AppBarConfig(
        title: widget.placeName,
        canBack: true,
        centerTitle: true,
      ),
      layout: LayoutConfig(backgroundColor: theme.color.onSurface),
      child: Stack(
        children: [
          _buildWebView(),
          if (isLoading) _buildLoadingOverlay(theme),
        ],
      ),
    );
  }

  Widget _buildWebView() {
    return InAppWebView(
      initialData: InAppWebViewInitialData(
        data: streetViewHtml,
        baseUrl: WebUri('https://www.google.com'),
      ),
      initialSettings: _buildWebViewSettings(),
      onWebViewCreated: (controller) {
        webViewController = controller;
      },
      onLoadStart: (controller, url) {
        setState(() {
          isLoading = true;
        });
      },
      onLoadStop: (controller, url) {
        setState(() {
          isLoading = false;
        });
      },
      onReceivedError: (controller, request, error) {
        debugPrint('WebView error: ${error.description}');
      },
      onConsoleMessage: (controller, consoleMessage) {
        debugPrint('Console: ${consoleMessage.message}');
      },
    );
  }

  InAppWebViewSettings _buildWebViewSettings() {
    return InAppWebViewSettings(
      transparentBackground: true,
      supportZoom: true,
      useOnDownloadStart: false,
      useOnLoadResource: false,
      useShouldOverrideUrlLoading: false,
      mediaPlaybackRequiresUserGesture: false,
      allowsInlineMediaPlayback: true,
      iframeAllow: 'camera; microphone; geolocation',
      iframeAllowFullscreen: true,
      javaScriptEnabled: true,
      domStorageEnabled: true,
      databaseEnabled: true,
      clearCache: false,
      cacheEnabled: true,
    );
  }

  Widget _buildLoadingOverlay(AppTheme theme) {
    return Container(
      color: theme.color.onSurface,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const AppLoadingIndicator(
              type: AppLoadingType.circular,
            ),
            SizedBox(height: theme.spacing.medium),
            Text(
              '스트릿뷰 로딩중...',
              style: theme.typo.body1.copyWith(
                color: theme.color.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
