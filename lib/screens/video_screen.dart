import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../theme/app_theme.dart';

/// 유튜브 영상 주소면 영상 id, 아니면 null
String? youtubeId(Uri uri) {
  if (!uri.isScheme('https')) return null;
  final id = switch (uri.host) {
    'youtu.be' => uri.pathSegments.firstOrNull,
    'www.youtube.com' ||
    'youtube.com' ||
    'm.youtube.com' when uri.path == '/watch' => uri.queryParameters['v'],
    _ => null,
  };
  return id != null && RegExp(r'^[\w-]{11}$').hasMatch(id) ? id : null;
}

/// 유튜브가 퍼가기를 허락할 때 확인하는 우리 앱 주소
const videoOrigin = 'https://com.moneycraft.app';

/// 영상 하나만 나오는 화면. 끝나면 추천 영상 대신 '다시 보기'를 보여 주고,
/// 다른 영상으로 넘어가면 원래 영상으로 돌아온다.
String videoHtml(String id) =>
    '''
<!doctype html><html lang="ko"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="referrer" content="strict-origin-when-cross-origin">
<style>html,body{margin:0;height:100%;background:#000;color:#fff;font:17px sans-serif}
#box,#box iframe{position:absolute;inset:0;width:100%;height:100%;border:0}
#end{position:absolute;inset:0;display:flex;flex-direction:column;gap:14px;align-items:center;justify-content:center;background:#141b32;text-align:center}
#end[hidden]{display:none}button{font:inherit;font-weight:bold;padding:12px 24px;border:0;border-radius:16px;background:#ffd66c}</style></head>
<body><div id="box"><div id="player"></div></div>
<div id="end" hidden><div id="say"></div><button onclick="again()">다시 보기</button></div>
<script>
let p;const id='$id',end=document.getElementById('end');
function show(t){document.getElementById('say').textContent=t;end.hidden=false}
function again(){end.hidden=true;if(p&&p.seekTo){p.seekTo(0);p.playVideo()}else location.reload()}
function onYouTubeIframeAPIReady(){p=new YT.Player('player',{host:'https://www.youtube-nocookie.com',videoId:id,
 playerVars:{rel:0,playsinline:1,fs:0,iv_load_policy:3,hl:'ko',cc_lang_pref:'ko',origin:'$videoOrigin'},
 events:{onStateChange:e=>{const now=p.getVideoData&&p.getVideoData().video_id;
  if(now&&now!==id){p.loadVideoById(id);return}
  if(e.data===0)show('영상을 다 봤어!')},
 onError:()=>show('이 영상은 지금 여기서 볼 수 없어.')}})}
</script>
<script src="https://www.youtube.com/iframe_api" onerror="show('인터넷에 이어지지 않았어.')"></script>
</body></html>''';

/// 지도에 있는 영상을 앱 안에서 본다. 유튜브 앱이나 브라우저로 나가지 않는다.
class VideoPage extends StatefulWidget {
  const VideoPage({super.key, required this.id});
  final String id;

  @override
  State<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage> {
  final _web = WebViewController();
  bool _wide = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    await _web.setJavaScriptMode(JavaScriptMode.unrestricted);
    await _web.setBackgroundColor(Colors.black);
    await _web.setNavigationDelegate(
      NavigationDelegate(
        onNavigationRequest: (r) {
          final uri = Uri.tryParse(r.url);
          // 영상 창(iframe) 안에서만 움직인다. 화면 전체가 다른 곳으로 가는 것은 막는다.
          final ok = r.isMainFrame
              ? uri?.scheme == 'about' || uri?.scheme == 'data' || uri?.origin == videoOrigin
              : true;
          return ok ? NavigationDecision.navigate : NavigationDecision.prevent;
        },
      ),
    );
    await _web.loadHtmlString(videoHtml(widget.id), baseUrl: '$videoOrigin/');
  }

  void _turn(bool wide) {
    setState(() => _wide = wide);
    SystemChrome.setPreferredOrientations(
      wide ? [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight] : const [],
    );
    SystemChrome.setEnabledSystemUIMode(
      wide ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
    );
  }

  @override
  void dispose() {
    if (_wide) {
      SystemChrome.setPreferredOrientations(const []);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    // 화면을 닫은 뒤에도 소리가 이어지지 않게
    unawaited(_web.loadHtmlString('<body></body>'));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_wide,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _turn(false);
    },
    child: Scaffold(
      backgroundColor: Colors.black,
      appBar: _wide
          ? null
          : AppBar(
              title: const Text('영상 보기'),
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              systemOverlayStyle: SystemUiOverlayStyle.light,
            ),
      body: SafeArea(
        child: _wide
            ? WebViewWidget(controller: _web)
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: WebViewWidget(controller: _web),
                    ),
                  ),
                  const SizedBox(height: AppGap.lg),
                  FilledButton.icon(
                    onPressed: () => _turn(true),
                    icon: const Icon(Icons.fullscreen),
                    label: const Text('크게 보기'),
                  ),
                ],
              ),
      ),
    ),
  );
}
