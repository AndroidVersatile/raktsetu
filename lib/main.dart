import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_sharing_intent/model/sharing_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:open_file/open_file.dart';
import 'package:http/http.dart' as http;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Permission.camera.request();
  await Permission.microphone.request();
  await Permission.storage.request();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

// class _SplashScreenState extends State<SplashScreen> {
//   late VideoPlayerController _controller;
//
//   @override
//   void initState() {
//     super.initState();
//     _controller = VideoPlayerController.asset('assets/talent.mp4')
//       ..initialize().then((_) {
//         setState(() {});
//         _controller.play();
//       });
//
//     // Simulate loading for 1 second and navigate to the next screen
//     Future.delayed(const Duration(seconds: 5), () {
//       Navigator.of(context).pushReplacement(
//         MaterialPageRoute(builder: (context) => const WebviewDownloadTest()),
//       );
//     });
//
//     _controller.addListener(() {
//       if (_controller.value.position == _controller.value.duration) {
//         Navigator.of(context).pushReplacement(
//           MaterialPageRoute(builder: (context) => const WebviewDownloadTest()),
//         );
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Center(
//         child:
//         SizedBox.expand(
//           child: FittedBox(
//             fit: BoxFit.cover,
//             child: SizedBox(
//               width: _controller.value.size.width,
//               height: _controller.value.size.height,
//               child: VideoPlayer(_controller),
//             ),
//           ),
//         )
//
//       ),
//     );
//   }
// }
class _SplashScreenState extends State<SplashScreen> {
  InAppWebViewController? webViewController;
  final String initialUrl = 'http://raktsetu.versatileitsolution.com/';

  @override
  void initState() {
    super.initState();
    _preloadWebView();
    _navigateToNextScreen();
  }

  Future<void> _preloadWebView() async {
    webViewController = await _createWebViewController(initialUrl);
  }

  Future<InAppWebViewController?> _createWebViewController(String url) async {
    Completer<InAppWebViewController> completer =
        Completer<InAppWebViewController>();
    InAppWebView(
      initialUrlRequest: URLRequest(url: WebUri(url)),
      onWebViewCreated: (InAppWebViewController controller) {
        completer.complete(controller);
      },
    );
    return completer.future;
  }

  void _navigateToNextScreen() {
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => WebviewDownloadTest(
            preloadedController: webViewController,
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Image.asset(
            'assets/SPLASH.jpg',
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
        ),
      ),
    );
  }
}

class WebviewDownloadTest extends StatefulWidget {
  final InAppWebViewController? preloadedController;
  final SharedFile? sharedFile;

  const WebviewDownloadTest(
      {Key? key, this.preloadedController, this.sharedFile})
      : super(key: key);

  @override
  State<WebviewDownloadTest> createState() => _WebviewDownloadTestState();
}

class _WebviewDownloadTestState extends State<WebviewDownloadTest> {
  InAppWebViewController? webViewController;
  bool isLoading = true;

  // 🔔 Local notifications plugin
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();
    webViewController = widget.preloadedController;
    _initLocalNotifications();
    _requestNotificationPermission();
  }

  // 🔔 Init notifications
  Future<void> _initLocalNotifications() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    final settings = InitializationSettings(android: androidSettings);
    await flutterLocalNotificationsPlugin.initialize(settings);
  }

  // 🔔 Request notification permission (Android 13+)
  Future<void> _requestNotificationPermission() async {
    if (!await Permission.notification.isGranted) {
      await Permission.notification.request();
    }
  }

  Future<void> _showNotification(String title, String body) async {
    const androidDetails = AndroidNotificationDetails(
      'webview_channel',
      'WebView Notifications',
      channelDescription: 'Channel for WebView JS notifications',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
    );

    const platformDetails = NotificationDetails(android: androidDetails);

    await flutterLocalNotificationsPlugin.show(0, title, body, platformDetails);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.only(top: 30),
          child: Stack(
            children: [
              Column(
                children: [
                  Expanded(
                    child: Stack(
                      children: [
                        InAppWebView(
                          initialUrlRequest: URLRequest(
                            url: WebUri(
                                'http://raktsetu.versatileitsolution.com/index.php?device=mob'),
                          ),
                          initialSettings: InAppWebViewSettings(
                            supportZoom: false,
                            builtInZoomControls: false,
                            displayZoomControls: false,
                            useWideViewPort: true,
                            loadWithOverviewMode: true,
                            javaScriptEnabled: true,
                            javaScriptCanOpenWindowsAutomatically: true,
                            domStorageEnabled: true,
                            allowFileAccessFromFileURLs: true,
                            allowUniversalAccessFromFileURLs: true,
                            mediaPlaybackRequiresUserGesture: false,
                            mixedContentMode:
                                MixedContentMode.MIXED_CONTENT_ALWAYS_ALLOW,
                            userAgent:
                                "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (HTML, like Gecko) Chrome/117.0.0.0 Safari/537.36",
                          ),

                          // 🔥 URL interception
                          shouldOverrideUrlLoading: _handleUrlLoading,

                          onWebViewCreated: (controller) {
                            webViewController ??= controller;
                            _setupJavaScriptHandlers(controller, context);
                          },

                          onLoadStart: (controller, url) {
                            setState(() => isLoading = true);
                          },

                          onLoadStop: (controller, url) async {
                            setState(() => isLoading = false);

                            // Inject viewport meta
                            await controller.evaluateJavascript(source: """
                              var existing = document.querySelector('meta[name=viewport]');
                              if (!existing) {
                                var meta = document.createElement('meta');
                                meta.name = 'viewport';
                                meta.content = 'width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no';
                                document.getElementsByTagName('head')[0].appendChild(meta);
                              } else {
                                existing.content = 'width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no';
                              }
                            """);
                          },

                          onDownloadStartRequest: (controller, request) async {
                            if (request.url != null) {
                              await controller.evaluateJavascript(
                                source: blobToBinaryJsCode.replaceAll(
                                  "blobUrlPlaceholder",
                                  request.url.toString(),
                                ),
                              );
                            }
                          },
                        ),
                        if (isLoading)
                          Center(
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 8,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  CircularProgressIndicator(
                                    color: Colors.red,
                                  ),
                                  SizedBox(width: 16),
                                  Text(
                                    "Please wait...",
                                    style: TextStyle(
                                      color: Colors.black87,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🔹 Handle logout & external URLs
  Future<NavigationActionPolicy> _handleUrlLoading(
      InAppWebViewController controller,
      NavigationAction navigationAction) async {
    final url = navigationAction.request.url.toString();

    // 🔥 Logout detection
    if (url.contains("Logout") ||
        url.contains("logout") ||
        url.contains("Login.aspx") ||
        url.contains("MemberLogin.aspx")) {
      final cookieManager = CookieManager.instance();
      await cookieManager.deleteAllCookies();
      await webViewController?.clearCache();
      await webViewController?.clearHistory();
      await webViewController?.evaluateJavascript(source: """
        localStorage.clear();
        sessionStorage.clear();
      """);

      // 🔥 Reload fresh login page
      await webViewController?.loadUrl(
        urlRequest: URLRequest(
          url: WebUri(
              'http://raktsetu.versatileitsolution.com/index.php?device=mob'),
        ),
      );

      return NavigationActionPolicy.CANCEL;
    }

    // 🔹 External app handlers
    if (url.startsWith("mailto:") ||
        url.startsWith("tel:") ||
        url.startsWith("sms:") ||
        url.startsWith("whatsapp:") ||
        url.startsWith("whatsapp://") ||
        url.startsWith("intent:") ||
        url.startsWith("geo:") ||
        url.startsWith("market:") ||
        url.startsWith("upi:")) {
      try {
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      } catch (_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Required app not installed")),
        );
      }
      return NavigationActionPolicy.CANCEL;
    }

    return NavigationActionPolicy.ALLOW;
  }

  // 🔔 JS Handlers
  void _setupJavaScriptHandlers(
      InAppWebViewController controller, BuildContext context) {
    // Download handler
    controller.addJavaScriptHandler(
      handlerName: 'blobToBinaryHandler',
      callback: (data) async {
        if (data.isNotEmpty) {
          final String byteString = data[0];
          final String receivedMimeType = data[1];
          final String yourExtension =
              _mapMimeTypeToYourExtension(receivedMimeType);

          if (byteString.isNotEmpty && yourExtension.isNotEmpty) {
            await _createFileFromBytes(
              byteString,
              'downloaded_file_${DateTime.now().microsecondsSinceEpoch}.$yourExtension',
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('Invalid binary data or MIME type.')),
            );
          }
        }
      },
    );

    // 🔔 Notification handler from JS
    controller.addJavaScriptHandler(
      handlerName: 'notifyFlutter',
      callback: (args) async {
        if (args.isNotEmpty) {
          String title = args[0];
          String body = args[1];
          await _showNotification(title, body);
        }
      },
    );
  }

  Future<bool> _onWillPop() async {
    if (await webViewController?.canGoBack() ?? false) {
      webViewController?.goBack();
      return false;
    }
    return true;
  }

  final String blobToBinaryJsCode = r"""
    var xhr = new XMLHttpRequest();
    var blobUrl = "blobUrlPlaceholder";
    xhr.open('GET', blobUrl, true);
    xhr.responseType = 'blob';
    xhr.onload = function(e) {
        if (this.status == 200) {
            var blob = this.response;
            var reader = new FileReader();
            reader.readAsDataURL(blob);
            reader.onloadend = function() {
                var base64data = reader.result.split(',')[1];
                var mimeType = blob.type;
                window.flutter_inappwebview.callHandler('blobToBinaryHandler', base64data, mimeType);
            };
        }
    };
    xhr.send();
  """;

  String _mapMimeTypeToYourExtension(String mimeType) {
    if (mimeType.startsWith('image/')) return mimeType.split('/').last;
    if (mimeType == 'application/pdf') return 'pdf';
    if (mimeType == 'text/plain') return 'txt';
    return 'bin';
  }

  Future<void> _createFileFromBytes(String byteString, String fileName) async {
    try {
      await _requestPermissions();
      Directory? directory = Directory('/storage/emulated/0/Download');
      if (!await directory.exists()) {
        directory = await getExternalStorageDirectory();
      }
      if (directory != null) {
        final path = '${directory.path}/$fileName';
        final file = File(path);
        final bytes = base64Decode(byteString);
        await file.writeAsBytes(bytes);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('File downloaded successfully.'),
            duration: const Duration(seconds: 3),
            action: SnackBarAction(
              label: 'Open',
              onPressed: () async {
                final result = await OpenFile.open(file.path);
                if (result.type != ResultType.done) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Error opening file.')),
                  );
                }
              },
            ),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving file: $e')),
      );
    }
  }

  Future<void> _requestPermissions() async {
    if (!await Permission.storage.isGranted) await Permission.storage.request();
    if (Platform.isAndroid && await Permission.manageExternalStorage.isDenied) {
      await Permission.manageExternalStorage.request();
    }
  }
}
