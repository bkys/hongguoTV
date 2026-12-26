# tsukiyo-zero 上游播放源监控

- 检查时间：2026-12-26 03:23 UTC
- 上游：`tsukiyo-zero/hongguoTV`
- 上游版本：`0.1.47`
- 上游提交：`eba86740452c40894e0aa9e5424935bf10dc8534`
- 上次记录：`095efea532d9bcb62146865338bdd9c8068af806`

本仓库与该上游没有共同 git 历史，本 PR 只做播放源分析和移植清单，不自动合并代码。

## 播放源相关提交

| 提交 | 时间 | 说明 |
| --- | --- | --- |
| `45d024f` | 2026-12-26 07:15:07 +0800 | fix: 补全伴机试播数据源的 Media3 opt-in 标注 |
| `cc92585` | 2026-12-26 06:40:49 +0800 | feat: 首页推荐试播接入伴机兜底 |
| `2939785` | 2026-12-24 21:57:00 +0800 | fix: 对齐 7.4.7.32 的 V5 签名信封与单集播放请求，修复空响应 |
| `bb7de36` | 2026-12-22 23:05:20 +0800 | perf: 切集复用预取轨道并限制预取列表读取量 |
| `dc0b55f` | 2026-12-22 23:04:43 +0800 | perf: 将开播时的后续剧集读取限制为两项 |
| `e2d6d28` | 2026-12-22 21:13:26 +0800 | perf: 减少首页启动等待、切栏加载和试播资源占用 |
| `dd767fb` | 2026-12-16 21:58:20 +0800 | fix: 优先读取分集目录，避免网页详情异常阻塞播放 |
| `d9518da` | 2026-12-13 22:27:14 +0800 | fix: 搜到联想剧集时直接展示结果 |
| `be9370e` | 2026-12-13 22:24:12 +0800 | fix: 联想搜索优先展示完整匹配的剧名 |
| `f8e0f6b` | 2026-12-13 22:01:18 +0800 | fix: 完整搜索不可用时展示可打开的联想剧集 |
| `6087a10` | 2026-12-13 21:21:50 +0800 | Merge pull request #144 from sundoya/fix-goke-hevc-capabilities |
| `528f4d0` | 2026-11-28 10:23:41 +0800 | feat: TV 端伴机兜底接入两级选档与 caps 版本判定并同步文档 |
| `f969e75` | 2026-11-28 09:58:22 +0800 | feat: 探针支持搜索ID定位与兼容参数对照，记录单档1080P竖屏bytevc1调查结论 |
| `83d6359` | 2026-11-27 11:57:29 +0800 | fix: 详情改用 App 目录接口，恢复完整分集与播放 |
| `77c66d3` | 2026-11-25 20:15:00 +0800 | fix: 修复 Android 9 国科 HEVC 硬解上限误报 |

## 变更文件

- `M	kotlin-tv/app/src/main/kotlin/com/hongguotv/nativeapp/FeedPlayback.kt`
- `M	kotlin-tv/app/src/main/kotlin/com/hongguotv/nativeapp/PlaybackSources.kt`
- `M	kotlin-tv/core/src/main/kotlin/com/hongguotv/core/ContentRepository.kt`
- `M	kotlin-tv/core/src/main/kotlin/com/hongguotv/core/MobilePlayback.kt`
- `M	kotlin-tv/core/src/main/kotlin/com/hongguotv/core/RemoteVideo.kt`
- `M	kotlin-tv/core/src/main/kotlin/com/hongguotv/core/Signer.kt`
- `M	kotlin-tv/core/src/main/kotlin/com/hongguotv/core/V5Constants.kt`

## 播放地址/参数差异

| 项目 | 上游新增 | 本地新增 |
| --- | --- | --- |
| 播放/模型地址 | `https://api5-normal-sinfonlineb.fqnovel.com/reading/bookapi/video_tab/multi_video_model/v1`、`https://reading.snssdk.com`、`https://reading.snssdk.com/novel/player/multi_video_model/preload/v1` | `https://api5-normal-sinfonlineb.fqnovel.com/reading/bookapi/video_tab/multi_video_model/v1/` |
| 模型路径 | `novel/player/multi_video_model/preload/v1`、`novel/player/multi_video_model/v1` | — |
| version_code | `74532` | `73532`、`74332` |
| version_name | `7.4.5.32` | `7.4.3.32` |
| device_level | `4` | — |
| dr_scene | `preload` | `player` |

## 移植清单

- [ ] 对比上游新增/调整的播放地址、版本参数与签名常量
- [ ] 在本仓库对应取源链路实现，并保留旧地址作为回退
- [ ] 更新 `源地址说明.MD`
- [ ] 补充 `MobilePlaybackTest` / `ContentRepository*Test`
- [ ] 运行 `:core:test` 与 `:app:testDebugUnitTest`
- [ ] 递增 `versionName` / `versionCode`，合并后由发布工作流构建

## 上游播放源 diff

<details><summary>展开 diff</summary>

```diff
diff --git a/kotlin-tv/app/src/main/kotlin/com/hongguotv/nativeapp/FeedPlayback.kt b/kotlin-tv/app/src/main/kotlin/com/hongguotv/nativeapp/FeedPlayback.kt
index 3b7c24e..a380c29 100644
--- a/kotlin-tv/app/src/main/kotlin/com/hongguotv/nativeapp/FeedPlayback.kt
+++ b/kotlin-tv/app/src/main/kotlin/com/hongguotv/nativeapp/FeedPlayback.kt
@@ -6,7 +6,10 @@ package com.hongguotv.nativeapp
 import android.content.Context
 import android.view.View
 import androidx.media3.common.*
+import androidx.media3.datasource.DefaultHttpDataSource
 import androidx.media3.exoplayer.*
+import androidx.media3.exoplayer.hls.HlsMediaSource
+import androidx.media3.exoplayer.source.MediaSource
 import androidx.media3.exoplayer.source.ProgressiveMediaSource
 import androidx.media3.exoplayer.source.preload.DefaultPreloadManager
 import androidx.media3.exoplayer.source.preload.TargetPreloadStatusControl
@@ -17,18 +20,37 @@ import java.io.Closeable
 import java.util.concurrent.TimeUnit
 import okhttp3.OkHttpClient
 
+/** 伴机试播源：HLS 地址、令牌与关闭时停止会话的入口。 */
+internal data class RelayTrialSource(
+    val hlsUrl: String,
+    val sessionId: String,
+    val host: String,
+    val token: String,
+    val qualityLabel: String,
+    val stop: (String, String) -> Unit,
+)
+
 internal data class TrialClip(
     val detail: Detail,
-    val video: RemoteVideo,
+    // 直连源与伴机源二选一：伴机片段没有直连 RemoteVideo。
+    val video: RemoteVideo?,
     val episodeCount: Int = detail.episodes.size,
     val track: VideoTracks.Track? = null,
     // 实际试播集的集内序号（1 起）：bytevc2 锁定集后移换集后 >1，界面据此改文案。
     val trialEpisodeIndex: Int = 1,
+    val relay: RelayTrialSource? = null,
 ) : Closeable {
+    private val shutdown = java.util.concurrent.atomic.AtomicBoolean(false)
+
     val episodeId
         get() = detail.episodes.first()
 
-    override fun close() = video.close()
+    override fun close() {
+        // 片段可能被界面与缓存路径重复关闭，保证直连释放与伴机 DELETE 只触发一次。
+        if (!shutdown.compareAndSet(false, true)) return
+        video?.close()
+        relay?.let { it.stop(it.host, it.sessionId) }
+    }
 }
 
 internal interface FeedBackend : Closeable {
@@ -46,6 +68,8 @@ internal interface FeedBackend : Closeable {
     /** 仅供无新推荐后的主动恢复；category=null 表示推荐来源。 */
     fun resetRecommendations(category: DramaCategory? = null) = Unit
 
+    fun flushDisplayed() = Unit
+
     fun detail(series: Series): Detail
 
     fun prepare(detail: Detail): TrialClip
@@ -54,6 +78,9 @@ internal interface FeedBackend : Closeable {
 
     fun trial(series: Series): TrialClip = prepare(detail(series))
 
+    /** 带准备阶段提示的试播入口；默认忽略提示，兼容既有测试后端实现。 */
+    fun trial(series: Series, onStatus: (String) -> Unit): TrialClip = trial(series)
+
     fun preload(series: Series): TrialClip = prefetch(detail(series))
 
     /** 首页展示过一部作品时通知后端，供下次冷启动跳过重复内容。 */
@@ -76,6 +103,8 @@ internal class PublicFeedBackend(
     account: AccountCredentials? = null,
     private val startupCache: FeedStartupCache? = null,
     private val playbackSession: PlaybackDeviceSession = PlaybackDeviceSession.shared,
+    // 首页试播伴机兜底网关；为空或未启用时保持直连失败行为，不影响作品列表。
+    private val relay: TrialRelayGateway? = null,
 ) : FeedBackend {
     companion object {
         // Reuse idle public TLS connections across homepage visits. Dispatchers remain per backend,
@@ -147,10 +176,13 @@ internal class PublicFeedBackend(
             startupCache?.save(cacheIdentity, source, result)
         }
         startupCache?.saveCursor(cacheIdentity, source, cursor.snapshot())
-        android.util.Log.i("HongguoTV", "Home cursor-save bytes=${cursor.snapshot().length}")
         return result
     }
 
+    override fun flushDisplayed() {
+        startupCache?.flushDisplayed()
+    }
+
     override fun resetRecommendations(category: DramaCategory?) {
         if (closed.get()) return
         val source = category?.route ?: "recommend"
@@ -186,12 +218,11 @@ internal class PublicFeedBackend(
     ) {
         if (closed.get()) return
         cursor.markSeen(series.id)
-        // 同步落盘：这一条是「下次进来别再看到它」的唯一依据，异步写会和退出时的 close()
-        // 抢跑，导致快照丢失。快照受 64 KiB 与最近 540 条去重记录限制。
-        startupCache?.saveCursor(cacheIdentity, category?.route ?: "recommend", cursor.snapshot())
+        // 浏览记录立即更新内存，磁盘写入由进程级缓存处理，不随页面关闭取消。
+        startupCache?.stageDisplayed(cacheIdentity, category?.route ?: "recommend", cursor.snapshot())
     }
 
-    override fun detail(series: Series) = timed("detail") { repository.detail(series.id) }
+    override fun detail(series: Series) = timed("detail") { repository.detail(series) }
 
     private fun open(id: String, speculative: Boolean = false): OpenedStream =
         openStream(
@@ -214,16 +245,14 @@ internal class PublicFeedBackend(
     )
 
     // 第一集优先；bytevc2 锁定集（该集无电视可解码档）后移，最多探到第三集并回报实际序号。
-    // 全部不可解时给确定性文案，不再报「暂时没有可试播的剧集」。
-    private fun openTrialEpisode(series: Series, hint: TrialHint, speculative: Boolean): OpenedTrial {
+    // 前三集全部确定性不可播时返回 null，由调用方决定是否走伴机兜底；网络类异常原样上抛。
+    private fun openTrialEpisode(series: Series, hint: TrialHint, speculative: Boolean): OpenedTrial? {
         try {
             return OpenedTrial(timed("play-address") { open(hint.episodeId, speculative) }, hint.episodeId, 1)
         } catch (problem: NoPlayableQualityException) {
             val full = detail(series)
-            val found =
-                firstPlayableEpisode(full.episodes, 1) { open(it, speculative) }
-                    ?: throw java.io.IOException("该剧暂无电视可解码的清晰度")
-            return OpenedTrial(found.first, full.episodes[found.second], found.second + 1)
+            val found = firstPlayableEpisode(full.episodes, 1) { open(it, speculative) }
+            return found?.let { OpenedTrial(it.first, full.episodes[it.second], it.second + 1) }
         }
     }
 
@@ -240,9 +269,16 @@ internal class PublicFeedBackend(
         )
     }
 
-    override fun trial(series: Series): TrialClip = trial(series, speculative = false)
+    override fun trial(series: Series): TrialClip = trial(series, speculative = false) {}
+
+    override fun trial(series: Series, onStatus: (String) -> Unit): TrialClip =
+        trial(series, speculative = false, onStatus = onStatus)
 
-    private fun trial(series: Series, speculative: Boolean): TrialClip {
+    private fun trial(
+        series: Series,
+        speculative: Boolean,
+        onStatus: (String) -> Unit = {},
+    ): TrialClip {
         val hint =
             synchronized(trialHints) { trialHints[series.id] }
                 ?: run {
@@ -270,20 +306,50 @@ internal class PublicFeedBackend(
                     verified
                 }
         val openedTrial = openTrialEpisode(series, hint, speculative)
-        return TrialClip(
-            Detail(series, listOf(openedTrial.episodeId)),
-            openedTrial.opened.video,
-            hint.episodeCount,
-            openedTrial.opened.track,
-            openedTrial.displayIndex,
-        )
+        if (openedTrial != null) {
+            return TrialClip(
+                Detail(series, listOf(openedTrial.episodeId)),
+                openedTrial.opened.video,
+                hint.episodeCount,
+                openedTrial.opened.track,
+                openedTrial.displayIndex,
+            )
+        }
+        val gateway = relay
+        // 只有前台当前停留作品允许创建伴机会话；后台预加载/推测试播绝不占用伴机。
+        if (!speculative && gateway != null && gateway.enabled()) {
+            val playback =
+                timed("trial-relay") {
+                    gateway.open(repository, hint.episodeId) { waiting -> onStatus(waiting) }
+                }
+            return TrialClip(
+                Detail(series, listOf(hint.episodeId)),
+                video = null,
+                episodeCount = hint.episodeCount,
+                track = null,
+                trialEpisodeIndex = 1,
+                relay =
+                    RelayTrialSource(
+                        hlsUrl = playback.hlsUrl,
+                        sessionId = playback.sessionId,
+                        host = playback.host,
+                        token = playback.token,
+                        qualityLabel = playback.qualityLabel,
+                        stop = gateway::stop,
+                    ),
+            )
+        }
+        throw java.io.IOException("该剧暂无电视可解码的清晰度")
     }
 
-    // 后台只轻量准备一次，不消耗前台恢复额度；成功后立即交付视频索引。
+    // 后台只轻量准备一次，不消耗前台恢复额度；成功后立即交付视频索引；推测预加载不走伴机。
     override fun preload(series: Series): TrialClip = trial(series, speculative = true)
 
     override fun close() {
         if (!closed.compareAndSet(false, true)) return
+        flushDisplayed()
+        // 页面关闭时释放伴机试播网关的本地线程；已登记的停止任务继续执行。
+        relay?.close()
         // Idle TLS socket closure may write close_notify. Never do it on Android's UI thread.
         Thread(
                 {
@@ -380,11 +446,7 @@ internal class Media3TrialPlayback(context: Context) : TrialPlayback {
                         }
                 },
             )
-            .setRenderersFactory(
-                DefaultRenderersFactory(context)
-                    .setEnableDecoderFallback(true)
-                    .setMediaCodecSelector(DecoderMode.selector(decoderMode))
-            )
+            .setRenderersFactory(playbackRenderersFactory(context, decoderMode))
             .setLoadControl(
                 DefaultLoadControl.Builder()
                     .setBufferDurationsMs(2500, 10000, 500, 1000)
@@ -396,6 +458,8 @@ internal class Media3TrialPlayback(context: Context) : TrialPlayback {
     private val preloadManager = preloadBuilder.build()
     private val player = preloadBuilder.buildExoPlayer()
     private val items = linkedMapOf<String, MediaItem>()
+    // 伴机片段不进入预加载管理器，按需持有 HLS 媒体源并在清理时同步释放。
+    private val relaySources = linkedMapOf<String, MediaSource>()
     private val surface =
         PlayerView(context).apply {
             useController = false
@@ -481,8 +545,20 @@ internal class Media3TrialPlayback(context: Context) : TrialPlayback {
 
     private fun key(clip: TrialClip) = clip.detail.series.id + ":" + clip.episodeId
 
-    private fun source(clip: TrialClip) =
-        ProgressiveMediaSource.Factory { VideoDataSource(clip.video) }
+    private fun source(clip: TrialClip): MediaSource {
+        val relay = clip.relay
+        if (relay != null) {
+            // 伴机 HLS 源：令牌通过默认请求头附带，播放器预加载管理器不接管该源。
+            return HlsMediaSource.Factory(relayTrialDataSourceFactory(relay.token))
+                .createMediaSource(
+                    MediaItem.Builder()
+                        .setMediaId(key(clip))
+                        .setUri(relay.hlsUrl)
+                        .setMimeType(MimeTypes.APPLICATION_M3U8)
+                        .build()
+                )
+        }
+        return ProgressiveMediaSource.Factory { VideoDataSource(checkNotNull(clip.video)) }
             .createMediaSource(
                 MediaItem.Builder()
                     .setMediaId(key(clip))
@@ -490,6 +566,7 @@ internal class Media3TrialPlayback(context: Context) : TrialPlayback {
                     .setMimeType(MimeTypes.VIDEO_MP4)
                     .build()
             )
+    }
 
     override fun setCurrentIndex(index: Int) {
         currentIndex = index
@@ -501,18 +578,23 @@ internal class Media3TrialPlayback(context: Context) : TrialPlayback {
     private fun register(clip: TrialClip, index: Int): MediaItem =
         items.getOrPut(key(clip)) {
             val source = source(clip)
-            preloadManager.add(source, index)
+            if (clip.relay == null) {
+                preloadManager.add(source, index)
+            } else {
+                relaySources[key(clip)] = source
+            }
             source.mediaItem
         }
 
     private fun play(clip: TrialClip, position: Long, autoplay: Boolean) {
+        val id = key(clip)
         val item = register(clip, currentIndex)
-        activeId = key(clip)
+        activeId = id
         startedAt = android.os.SystemClock.elapsedRealtime()
-        player.setMediaSource(
-            checkNotNull(preloadManager.getMediaSource(item)),
-            position.coerceAtLeast(0),
-        )
+        val mediaSource =
+            if (clip.relay != null) checkNotNull(relaySources[id])
+            else checkNotNull(preloadManager.getMediaSource(item))
+        player.setMediaSource(mediaSource, position.coerceAtLeast(0))
         player.prepare()
         player.playWhenReady = autoplay
     }
@@ -522,12 +604,16 @@ internal class Media3TrialPlayback(context: Context) : TrialPlayback {
 
     override fun queue(clip: TrialClip, index: Int) {
         register(clip, index)
-        preloadManager.invalidate()
+        // 预加载管理器只服务直连片段；伴机片段仅登记媒体项供后续选择。
+        if (clip.relay == null) preloadManager.invalidate()
     }
 
     override fun remove(seriesId: String) {
         val id = items.keys.firstOrNull { it.startsWith("$seriesId:") } ?: return
-        if (id != activeId) items.remove(id)?.let { preloadManager.remove(it) }
+        if (id == activeId) return
+        val relaySource = relaySources.remove(id)
+        val item = items.remove(id) ?: return
+        if (relaySource == null) preloadManager.remove(item)
     }
 
     override fun select(clip: TrialClip, position: Long, autoplay: Boolean): Boolean {
@@ -558,6 +644,7 @@ internal class Media3TrialPlayback(context: Context) : TrialPlayback {
         player.clearMediaItems()
         preloadManager.reset()
         items.clear()
+        relaySources.clear()
     }
 
     override fun release() {
@@ -566,5 +653,15 @@ internal class Media3TrialPlayback(context: Context) : TrialPlayback {
         player.release()
         preloadManager.release()
         items.clear()
+        relaySources.clear()
     }
 }
+
+/** 伴机试播 HLS 数据源：配置令牌后所有播放列表与分段请求都携带 X-Relay-Token。 */
+@androidx.annotation.OptIn(androidx.media3.common.util.UnstableApi::class)
+internal fun relayTrialDataSourceFactory(
+    token: String,
+): androidx.media3.datasource.HttpDataSource.Factory =
+    DefaultHttpDataSource.Factory().apply {
+        if (token.isNotBlank()) setDefaultRequestProperties(mapOf("X-Relay-Token" to token))
+    }
diff --git a/kotlin-tv/app/src/main/kotlin/com/hongguotv/nativeapp/PlaybackSources.kt b/kotlin-tv/app/src/main/kotlin/com/hongguotv/nativeapp/PlaybackSources.kt
index 5a23b36..af9933f 100644
--- a/kotlin-tv/app/src/main/kotlin/com/hongguotv/nativeapp/PlaybackSources.kt
+++ b/kotlin-tv/app/src/main/kotlin/com/hongguotv/nativeapp/PlaybackSources.kt
@@ -10,6 +10,21 @@ import com.hongguotv.core.Rendition
 import com.hongguotv.core.VideoTracks
 import okhttp3.OkHttpClient
 
+// 优先识别包装异常内的网络原因，避免把底层地址直接显示在电视上。
+internal fun networkErrorText(error: Throwable): String? {
+    for (cause in generateSequence(error) { it.cause }.take(8)) {
+        when (cause) {
+            is java.net.UnknownHostException -> return "无法解析服务地址，请检查网络（NET-01）"
+            is java.net.NoRouteToHostException -> return "网络不可达，请检查连接（NET-02）"
+            is java.net.ConnectException -> return "无法连接服务，请稍后重试（NET-03）"
+            is java.net.SocketTimeoutException -> return "网络请求超时，请重试（NET-04）"
+            is java.io.InterruptedIOException ->
+                if (cause.message in setOf("timeout", "deadline reached")) return "网络请求超时，请重试（NET-04）"
+        }
+    }
+    return null
+}
+
 /** 只展示已知错误类别，不把响应正文、媒体地址或查询凭据带到界面和日志。 */
 internal fun playbackFailureSummary(problem: Throwable, decoderMode: DecoderMode = DecoderMode.AUTO): String {
     val causes = generateSequence(problem) { it.cause }.take(8).toList()
@@ -48,7 +63,6 @@ internal fun playbackFailureSummary(problem: Throwable, decoderMode: DecoderMode
             "视频服务器不支持分段读取",
             // 伴机交互文案原样透出（RelayException 的全部消息以「伴机」开头）。
             "伴机",
-            "本集没有 bytevc2 档位",
         )
     causes
         .mapNotNull { it.message }
@@ -91,11 +105,10 @@ internal class OpenedStream(
 }
 
 /**
- * 阶梯非空但没有任何一档能被本机解码（bytevc2 锁定集的确定性结果）：重试只会得到同一结果，
- * 上层不应再进入自动恢复预算；手动重试保留（服务端转码推进后该集供给可能翻转为 bytevc1）。
+ * 阶梯非空但没有任何一档能被本机解码（bytevc2 锁定集或无可用档位的确定性结果）：
+ * 异常定义在 core 供内容解析与播放层共用，这里以别名兼容 app 内既有引用。
  */
-internal class NoPlayableQualityException :
-    java.io.IOException("本集没有本机可解码的清晰度")
+internal typealias NoPlayableQualityException = com.hongguotv.core.NoPlayableQualityException
 
 /**
  * 试播后移换集：候选集固定为前三集（绝对上限，试播兜底不无限后移），从 start 集起依次尝试，
@@ -183,3 +196,7 @@ internal fun shouldAutoDowngrade(
     attempts < maxAttempts &&
         currentQuality > 0 &&
         tiers.any { it.quality in 1 until currentQuality }
+
+/** 仅读取接下来的两个标识，避免长剧开播时复制整个剩余列表。 */
+internal fun episodeLookahead(episodes: List<String>, start: Int): List<String> =
+    List((episodes.size - start).coerceIn(0, 2)) { episodes[start + it] }
diff --git a/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/ContentRepository.kt b/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/ContentRepository.kt
index 456f1a4..7859af5 100644
--- a/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/ContentRepository.kt
+++ b/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/ContentRepository.kt
@@ -11,6 +11,7 @@ import okhttp3.Cookie
 import okhttp3.CookieJar
 import okhttp3.ConnectionPool
 import okhttp3.HttpUrl
+import okhttp3.HttpUrl.Companion.toHttpUrl
 import okhttp3.HttpUrl.Companion.toHttpUrlOrNull
 import okhttp3.MediaType.Companion.toMediaType
 import okhttp3.OkHttpClient
@@ -202,6 +203,7 @@ constructor(
     }
     private val site = "https://hongguoduanju.com"
     private val suggestionWebId = UUID.randomUUID().toString()
+    private val searchTitleSeparators = Regex("[\\p{P}\\s\\p{Z}]+")
 
     private data class SearchCursor(
         val searchId: String,
@@ -436,7 +438,7 @@ constructor(
 
     private fun valid(rows: List<Series>) =
         rows
-            .filter { it.id.matches(Regex("[0-9]{1,30}")) && it.title.isNotBlank() }
+            .filter { it.id.matches(VidFormat.PATTERN) && it.title.isNotBlank() }
             .distinctBy { it.id }
 
     fun comicRanking(page: Int = 1): CatalogPage {
@@ -548,13 +550,7 @@ constructor(
         val clean = keyword.trim()
         if (clean.isEmpty()) return emptyList()
         require(clean.length <= 80)
-        val raw =
-            text(
-                "$site/incent_resource/suggestion?app_id=8662&web_id=$suggestionWebId&query=${Signer.encode(clean)}&count=8"
-            )
-        val rows = JSONObject(raw).optJSONArray("suggest_list") ?: throw IOException("搜索联想暂不可用")
-        return rows
-            .objects()
+        return searchSuggestionRows(clean)
             .map {
                 it.str("name").ifBlank {
                     it.optJSONArray("display_words")?.optString(0).orEmpty().trim()
@@ -565,6 +561,40 @@ constructor(
             .take(8)
     }
 
+    private fun searchSuggestionRows(keyword: String): List<JSONObject> {
+        val raw = text(
+            "$site/incent_resource/suggestion?app_id=8662&web_id=$suggestionWebId&query=${Signer.encode(keyword)}&count=8"
+        )
+        return JSONObject(raw).optJSONArray("suggest_list")?.objects()
+            ?: throw IOException("搜索联想暂不可用")
+    }
+
+    // 官网完整搜索不可用时，首屏只展示联想接口提供的真实剧集。
+    fun searchCatalog(keyword: String, page: Int = 1): CatalogPage {
+        try {
+            return searchAll(keyword, page)
+        } catch (problem: ContentHttpException) {
+            if (page != 1 || problem.statusCode !in setOf(403, 444)) throw problem
+
+            val items = try {
+                valid(searchSuggestionRows(keyword.trim()).mapNotNull { it.optJSONObject("video_data") }.map(::card))
+            } catch (failure: Exception) {
+                RequestScope.ensureActive()
+                if (failure !is IOException && failure !is org.json.JSONException) throw failure
+                problem.addSuppressed(failure)
+                throw problem
+            }
+            RequestScope.ensureActive()
+            if (items.isEmpty()) throw problem
+            // 完整剧名优先，忽略标点和空格差异，其余结果保持服务端顺序。
+            val title = keyword.replace(searchTitleSeparators, "")
+            val (exact, related) = items.partition {
+                title.isNotEmpty() && it.title.replace(searchTitleSeparators, "").equals(title, ignoreCase = true)
+            }
+            return CatalogPage((exact + related).take(8), false)
+        }
+    }
+
     /** The public website now loads cross-category results through its JSON endpoint. */
     fun searchAll(keyword: String, page: Int = 1): CatalogPage {
         require(keyword.isNotBlank() && keyword.length <= 80 && page in 1..100)
@@ -691,7 +721,7 @@ constructor(
     private val relatedCache = linkedMapOf<String, List<RelatedWork>>()
 
     fun related(id: String, force: Boolean = false): List<RelatedWork> {
-        require(id.matches(Regex("[0-9]{1,30}")))
+        require(id.matches(VidFormat.PATTERN))
         if (!force)
             synchronized(relatedCache) {
                 relatedCache[id]?.let {
@@ -757,23 +787,96 @@ constructor(
         throw IOException("相关作品暂时无法加载，请重试", failure)
     }
 
-    fun detail(id: String): Detail {
-        require(id.matches(Regex("[0-9]{1,30}")))
-        val o =
+    fun detail(id: String): Detail = detail(Series(id, ""))
+
+    fun detail(series: Series): Detail {
+        val id = series.id
+        require(VidFormat.isValid(id))
+        val directory = appDirectoryEpisodes(id)
+        return resolveDetail(series, directory) {
             router("$site/detail?series_id=$id")
                 .optJSONObject("detail_page")
                 ?.optJSONObject("seriesDetail") ?: throw IOException("剧集详情暂不可用")
-        val raw = o.optJSONArray("vid_list") ?: throw IOException("分集暂不可用")
+        }
+    }
+
+    internal fun resolveDetail(series: Series, directory: List<String>, web: () -> JSONObject): Detail {
+        // 电视入口已有剧集卡片，目录有效时不依赖网页，避免验证码页阻塞播放。
+        val valid = directory.isNotEmpty() && directory.all(VidFormat::isValid) &&
+            directory.distinct().size == directory.size
+        if (valid && series.title.isNotBlank()) return Detail(series, directory)
+        val page = try {
+            web()
+        } catch (error: Exception) {
+            if (!valid || Thread.currentThread().isInterrupted) throw error
+            return Detail(series, directory)
+        }
+        val metadata = card(page).copy(id = series.id)
+        if (valid) return Detail(metadata, directory)
+        val raw = page.optJSONArray("vid_list") ?: throw IOException("分集暂不可用")
         val episodes = (0 until raw.length()).map { raw.getString(it) }
-        if (
-            episodes.isEmpty() ||
-                episodes.any { !it.matches(Regex("[0-9]{1,30}")) } ||
-                episodes.distinct().size != episodes.size
-        )
-            throw IOException("分集数据异常")
-        return Detail(card(o).copy(id = id), episodes)
+        if (episodes.isEmpty() || episodes.any { !VidFormat.isValid(it) || it.startsWith("v1_") } ||
+            episodes.distinct().size != episodes.size
+        ) throw IOException("分集数据异常")
+        return Detail(metadata, episodes)
     }
 
+    /**
+     * App 目录接口：`GET /reading/bookapi/directory/all_items/v/?book_id=…`
+     * 返回 `data.item_data_list[].item_id`（数字分集 id），是当前唯一完整且可播放的分集来源。
+     * 失败时返回空列表，由调用方回退到网页详情。
+     */
+    private fun appDirectoryEpisodes(seriesId: String): List<String> =
+        try {
+            val profile = playbackSession.profile(http)
+            val ticket = System.currentTimeMillis()
+            val url =
+                "https://${PlayRetryPlan.hosts.first()}/reading/bookapi/directory/all_items/v/"
+                    .toHttpUrl()
+                    .newBuilder()
+                    .apply {
+                        linkedMapOf(
+                            "aid" to "8662",
+                            "app_name" to "novelread",
+                            "version_code" to "74532",
+                            "version_name" to "7.4.5.32",
+                            "channel" to "update_64",
+                            "device_platform" to "android",
+                            "device_type" to "25053RT47C",
+                            "device_brand" to "Redmi",
+                            "os_version" to "16",
+                            "os_api" to "36",
+                            "iid" to profile.values.getValue("iid"),
+                            "cdid" to profile.values.getValue("cdid"),
+                            "device_id" to profile.values.getValue("device_id"),
+                            "_rticket" to ticket.toString(),
+                            "book_id" to seriesId,
+                        ).forEach { (k, v) -> addQueryParameter(k, v) }
+                    }
+                    .build()
+            val signed = MobilePlayback.signer.sign(url.toString(), ByteArray(0), profile.values)
+            val request =
+                Request.Builder()
+                    .url(signed.url)
+                    .header("Accept", "application/json")
+                    .apply { signed.headers.forEach { (k, v) -> header(k, v) } }
+                    .get()
+                    .build()
+            http.newCall(request).execute().use { response ->
+                if (!response.isSuccessful) return emptyList()
+                val text = response.body?.string().orEmpty()
+                if (text.isBlank()) return emptyList()
+                val root = runCatching { JSONObject(text) }.getOrNull() ?: return emptyList()
+                val list = root.optJSONObject("data")?.optJSONArray("item_data_list") ?: return emptyList()
+                (0 until list.length())
+                    // 任一集缺失都不能跳过，否则后续集号和续播位置会错位。
+                    .map { list.optJSONObject(it)?.optString("item_id", "") ?: return emptyList() }
+            }
+        } catch (problem: Exception) {
+            if (Thread.currentThread().isInterrupted) throw problem
+            emptyList()
+        }
+
     /**
      * 官方 App 现行的播放模型接口：`GET /reading/bookapi/video_tab/multi_video_model/v1/`。
      *
@@ -797,13 +900,17 @@ constructor(
         trace: PlaybackRequestTrace = PlaybackRequestTrace(),
         transport: OkHttpClient = http,
         strict: Boolean = false,
+        compat: Boolean = false,
     ): JSONObject? {
         val extra = mapOf(
             "video_id" to id, "video_id_type" to "0", "device_level" to "1",
             "need_all_video_definition" to "1", "need_mp4_align" to "0",
             "use_os_player" to "0", "video_platform" to "1024", "source" to "0",
             "from_video_id" to "",
-        )
+        ) +
+            // 官方播放器的兼容路径参数（issue #56 实测形态）。仅诊断旁路按需携带，
+            // 正式取源路径保持默认关闭。
+            if (compat) mapOf("codec_type" to "0", "force_codec" to "h264") else emptyMap()
         // One preferred request; the legacy path retains the bounded cross-host retry budget.
         for (host in listOf(PlayRetryPlan.hosts.first())) {
             val request = playbackRequest(
@@ -840,9 +947,9 @@ constructor(
     }
 
     /** 诊断旁路：返回原始 video_list 各档（含 bytevc2），不参与正式播放路径；relay 探针专用。 */
-    fun rawVideoModel(id: String): List<Rendition> {
-        require(id.matches(Regex("[0-9]{1,30}")))
-        val entry = tabVideoModel(id, playbackSession.profile(http)) ?: return emptyList()
+    fun rawVideoModel(id: String, compat: Boolean = false): List<Rendition> {
+        require(id.matches(VidFormat.PATTERN))
+        val entry = tabVideoModel(id, playbackSession.profile(http), compat = compat) ?: return emptyList()
         val model = entry.optJSONObject("video_model") ?: JSONObject(entry.str("video_model"))
         return model.optJSONArray("video_list")?.objects().orEmpty().mapNotNull { row ->
             runCatching {
@@ -890,8 +997,8 @@ constructor(
     /** 使用已实测的新签名协议；前台八秒、后台两秒，后台不得触发设备注册。 */
     @JvmOverloads
     fun streamLadder(id: String, metadataAhead: List<String> = emptyList(), speculative: Boolean = false): StreamLadder {
-        require(id.matches(Regex("[0-9]{1,30}")))
-        require(metadataAhead.size <= 2 && metadataAhead.all { it.matches(Regex("[0-9]{1,30}")) })
+        require(id.matches(VidFormat.PATTERN))
+        require(metadataAhead.size <= 2 && metadataAhead.all { it.matches(VidFormat.PATTERN) })
         RequestScope.ensureActive()
         val firstRead = synchronized(requestedPlaybackModels) { requestedPlaybackModels.add(id).also {
             while (requestedPlaybackModels.size > 64) requestedPlaybackModels.remove(requestedPlaybackModels.first())
@@ -1048,8 +1155,8 @@ constructor(
     /** 保留旧传输供离线协议回归使用；正式播放只走上面的 v5 入口。 */
     @JvmOverloads
     internal fun legacyStreamLadder(id: String, metadataAhead: List<String> = emptyList(), speculative: Boolean = false): StreamLadder {
-        require(id.matches(Regex("[0-9]{1,30}")))
-        require(metadataAhead.size <= 2 && metadataAhead.all { it.matches(Regex("[0-9]{1,30}")) })
+        require(id.matches(VidFormat.PATTERN))
+        require(metadataAhead.size <= 2 && metadataAhead.all { it.matches(VidFormat.PATTERN) })
         val firstRead = synchronized(requestedPlaybackModels) {
             val first = requestedPlaybackModels.add(id)
             while (requestedPlaybackModels.size > 64) requestedPlaybackModels.remove(requestedPlaybackModels.first())
@@ -1246,8 +1353,9 @@ constructor(
             ?: throw IOException("播放信息格式异常")
         // The current model already carries plain media URLs, dimensions and CENC keys.
         // Only use the legacy fallback endpoint when this shape has no usable rendition.
+        val inlineRows = model.optJSONArray("video_list")?.objects().orEmpty()
         val inline =
-            model.optJSONArray("video_list")?.objects().orEmpty().mapNotNull { row ->
+            inlineRows.mapNotNull { row ->
                 runCatching {
                         val meta = row.optJSONObject("video_meta") ?: return@runCatching null
                         val encryption =
@@ -1284,7 +1392,11 @@ constructor(
                     .getOrNull()
             }
         if (inline.isNotEmpty()) return StreamLadder(inline)
-        val raw = model.opt("fallback_api") ?: throw IOException("没有电视可播放的清晰度，请稍后再试或选择其他剧集")
+        val raw = model.opt("fallback_api") ?: run {
+            // 非空 video_list 解析后没有任何可用档位（典型为全档 bytevc2）：属于确定性不可播。
+            if (inlineRows.isNotEmpty()) throw NoPlayableQualityException()
+            throw IOException("没有电视可播放的清晰度，请稍后再试或选择其他剧集")
+        }
         val fallback =
             when (raw) {
                 is JSONObject -> raw.str("fallback_api")
@@ -1361,7 +1473,11 @@ constructor(
                     }
                     .getOrNull()
             }
-        if (renditions.isEmpty()) throw IOException("没有电视可播放的清晰度，请稍后再试或选择其他剧集")
+        if (renditions.isEmpty()) {
+            // 供给返回了档位但解析后没有可用档位（全档 bytevc2 等）：按确定性不可播向上传递。
+            if (videoList.length() > 0) throw NoPlayableQualityException()
+            throw IOException("没有电视可播放的清晰度，请稍后再试或选择其他剧集")
+        }
         return StreamLadder(renditions)
     }
 
diff --git a/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/MobilePlayback.kt b/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/MobilePlayback.kt
index 034b655..f96759d 100644
--- a/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/MobilePlayback.kt
+++ b/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/MobilePlayback.kt
@@ -51,7 +51,7 @@ internal object MobilePlayback {
             now = now,
             path = "/novel/player/video_model/v1/",
             payload =
-                """{"video_id":"$id","biz_param":{"detail_page_version":0,"device_level":2,"disable_digg_stat":false,"disable_video_relate_book":false,"need_all_video_definition":true,"need_mp4_align":false,"use_os_player":false,"use_server_dns":false,"video_platform":1024}}""",
+                """{"video_id":"$id","video_id_type":0,"device_level":4,"need_all_video_definition":true,"need_mp4_align":false,"use_os_player":false,"video_platform":1024,"source":4,"from_video_id":""}""",
             shapeLabel = "video-model-current",
         )
 
@@ -59,8 +59,8 @@ internal object MobilePlayback {
     private fun currentAppQuery(device: Map<String, String>, now: Long): Map<String, String> =
         linkedMapOf(
             "aid" to "8662", "app_name" to "novelread",
-            "version_code" to "74532", "version_name" to "7.4.5.32",
-            "update_version_code" to "74532", "manifest_version_code" to "74532",
+            "version_code" to "74732", "version_name" to "7.4.7.32",
+            "update_version_code" to "74732", "manifest_version_code" to "74732",
             "os" to "android", "ssmix" to "a", "channel" to "update_64",
             "device_platform" to "android", "device_type" to "25053RT47C",
             "device_brand" to "Redmi", "os_version" to "16", "os_api" to "36",
@@ -79,7 +79,7 @@ internal object MobilePlayback {
         payload: String,
         shapeLabel: String,
     ): JSONObject {
-        require(id.matches(Regex("[0-9]{1,30}")))
+        require(id.matches(VidFormat.PATTERN))
         RequestScope.ensureActive()
         val url =
             ("https://reading.snssdk.com" + path)
@@ -145,7 +145,7 @@ internal object MobilePlayback {
         signer: MobilePlaybackSigner,
         now: Long,
     ): JSONObject {
-        require(id.matches(Regex("[0-9]{1,30}")))
+        require(id.matches(VidFormat.PATTERN))
         RequestScope.ensureActive()
         val query =
             linkedMapOf(
@@ -223,7 +223,7 @@ internal object MobilePlayback {
         signer: MobilePlaybackSigner,
         now: Long,
     ): JSONObject {
-        require(id.matches(Regex("[0-9]{1,30}")))
+        require(id.matches(VidFormat.PATTERN))
         RequestScope.ensureActive()
         val query =
             linkedMapOf(
@@ -284,7 +284,7 @@ internal object MobilePlayback {
     fun model(id: String, device: Map<String, String>, http: OkHttpClient,
                signer: MobilePlaybackSigner, now: Long,
                segment: String = "novel/player/multi_video_model/player/v1"): JSONObject {
-        require(id.matches(Regex("[0-9]{1,30}")))
+        require(id.matches(VidFormat.PATTERN))
         RequestScope.ensureActive()
         val query = linkedMapOf("aid" to "8662", "app_name" to "novelread",
             "version_code" to "74532", "version_name" to "7.4.5.32",
diff --git a/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/RemoteVideo.kt b/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/RemoteVideo.kt
index a6af95c..09be701 100644
--- a/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/RemoteVideo.kt
+++ b/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/RemoteVideo.kt
@@ -206,9 +206,12 @@ class RemoteVideo(private val http: OkHttpClient, val info: StreamInfo) : Closea
      */
     fun trackInfo(): VideoTracks.Track? {
         if (!::prepared.isInitialized) return null
-        return VideoTracks.videoTrack(prepared.header)
+        return parsedTrack
     }
 
+    // 预取时已校验过的轨道随视频移交，切集时无需在主线程重新解析。
+    private val parsedTrack by lazy { VideoTracks.videoTrack(prepared.header) }
+
     override fun close() {
         synchronized(calls) {
             closed = true
diff --git a/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/Signer.kt b/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/Signer.kt
index 2658f25..d660e16 100644
--- a/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/Signer.kt
+++ b/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/Signer.kt
@@ -20,6 +20,10 @@ internal class Signer(
     private val mobileV5: Boolean = false,
 ) {
     private val processStarted: Long = clock()
+    // medusa 明文里的 f5/f16 设备令牌：24 字符 base64url nonce 前置 'A' 补足 25 位。
+    private val deviceToken: String =
+        processNonce.takeIf { it.length == 25 && it.startsWith("A") }
+            ?: ("A" + (processNonce + "AAAAAAAAAAAAAAAAAAAAAAAA").take(24))
     data class Request(val url: String, val headers: Map<String, String>, val body: ByteArray?)
 
     private fun rand() = (random() * 4294967296.0).toLong().toInt()
@@ -374,23 +378,44 @@ internal class Signer(
     private fun medusaV5(url: String, body: ByteArray?, ts: Int, who: Map<String, String>): String {
         val query = sm3(url.substringAfter('?').toByteArray(Charsets.UTF_8))
         val f13 = hashF13(query, body?.let { digest("MD5", it) } ?: ByteArray(16), ts)
+        // 当前 App 请求在 protobuf 与外层负载中都使用全零的 envelope flag；
+        // 旧 flags 对新注册匿名设备可能返回 HTTP 200/0B。
         val flags = ByteArray(8)
         val version = who.getValue("version_name")
+        // 补齐设备信封中截至字段 38 的 36 个已观测字段。
+        // 这组字段在实测中恢复了空响应；尚未逐项证明每个字段都必需。
+        val brand = who["device_brand"]?.takeIf { it.isNotEmpty() } ?: "HONOR"
+        val type = who.getValue("device_type")
+        val envLaunch = (random() * 21).toInt() + 100
+        val envPid = (random() * 2000).toInt() + 10001
         val deviceInfo = proto(
             f(1, 1, "sint"), f(2, 2, "sint"), f(3, "8662"), f(4, who.getValue("device_id")),
-            f(5, processNonce), f(6, "!noperm!"), f(12, "Asia/Shanghai,8"), f(13, "zh_CN"),
-            f(22, who.getValue("os_version")), f(25, processStarted, "sint"),
-            f(30, who.getValue("device_type")), f(31, "HONOR"),
-            f(32, who.getValue("device_type")), f(34, "HONOR"),
+            f(5, deviceToken), f(6, "!noperm!"),
+            f(7, -888888, "sint"), f(8, -888888, "sint"), f(9, 3, "sint"), f(10, -888888, "sint"),
+            f(11, "!notset!"), f(12, "Asia/Shanghai,8"), f(13, "zh_CN"), f(14, 4, "sint"),
+            f(16, 0f, "float"), f(17, 0f, "float"), f(18, 0f, "float"),
+            f(19, 0f, "float"), f(20, 0f, "float"), f(21, 0f, "float"),
+            f(22, who.getValue("os_version")), f(23, 41, "sint"), f(24, 36, "sint"),
+            f(25, processStarted, "sint"), f(26, processStarted, "sint"),
+            f(27, processStarted, "sint"), f(28, clock(), "sint"),
+            f(29, -1, "sint"), f(30, type), f(31, brand), f(32, type), f(33, type),
+            f(34, brand), f(35, brand), f(36, brand), f(38, 31, "sint"),
+        )
+        val env = proto(
+            f(1, envLaunch, "sint"), f(2, 247235599, "sint"), f(3, 247235596, "sint"),
+            f(5, 7, "sint"), f(6, "v04.10.03.04-bugfix"), f(7, envPid, "sint"),
+            f(8, who.getValue("channel")), f(12, deviceInfo),
+            f(13, proto(f(1, ts, "sint"), f(2, -2, "sint"), f(4, 200, "sint"))),
+            f(14, version),
         )
-        val env = proto(f(6, "v04.10.03.04-bugfix"), f(8, who.getValue("channel")),
-            f(12, deviceInfo), f(14, version))
         val message = proto(
             f(1, V5Constants.magic), f(2, 5, "sint"), f(3, unsigned(rand()), "sint"),
             f(4, "8662"), f(5, who.getValue("device_id")), f(6, V5Constants.license),
             f(7, version), f(8, "v04.10.03-ml-android"), f(9, 0x040a0300, "sint"),
             f(10, flags), f(12, ts, "sint"), f(13, f13), f(14, query.copyOf(6)),
-            f(15, proto(f(1, 1, "sint"), f(2, 1, "sint"), f(3, 1, "sint"), f(5, 1, "sint"))),
+            f(15, proto(f(1, 305, "sint"), f(2, 4, "sint"), f(3, 694367, "sint"),
+                f(5, 1621072674, "sint"))),
+            f(16, deviceToken),
             f(17, ts, "sint"), f(20, "none"), f(21, V5Constants.field21, "sint"), f(23, env),
             f(24, """{"cmr":16777216,"cmr2":16777216,"un_h":11,"vpn":0,"kd":0,"dyn":"","do":1,"tk":true}"""),
         )
diff --git a/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/V5Constants.kt b/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/V5Constants.kt
index 90c59c3..f853c4e 100644
--- a/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/V5Constants.kt
+++ b/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/V5Constants.kt
@@ -8,11 +8,11 @@ internal object V5Constants {
     const val license = "646637794"
 
     /**
-     * 签名 wire field 21。官方 7.4.5.32 客户端与 SDK 的实测值为 312；
-     * 沿用旧的 377 会被服务端判为无效签名并返回 200/0B（2026-11-23 故障根因）。
-     * 该字段的具体语义未知，也不是设备或会话相关的值。
+     * 签名 wire field 21。7.4.7.32 客户端的实际网络请求使用 369（zigzag 738）；
+     * 调用 SDK 仍会得到 312，但该请求会被服务端以 200/0B 拒绝。
+     * 该字段的内部含义未知，也不是设备或会话相关的值。
      */
-    const val field21 = 312
+    const val field21 = 369
     val signKey = hex("b23c2a470a20d105dc3f8c4438f8272ed46d6c89ffdcdedd5108698d26e9489d")
     val sbox = hex(
         "53290fe9e51f316f90f74a7e034d367784ab49237cd0135cdc632c322fd3be0e2624a417ecd9151a7ff64f60730a87f9445ec6ada2f865d22b696c4188f24c0d" +
```

</details>
