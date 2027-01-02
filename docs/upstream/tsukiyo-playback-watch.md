# tsukiyo-zero 上游播放源监控

- 检查时间：2027-01-02 21:10 UTC
- 上游：`tsukiyo-zero/hongguoTV`
- 上游版本：`0.2.1`
- 上游提交：`4a26f8b0d9c21862f367f12bc6da0e651e965d0c`
- 上次记录：`095efea532d9bcb62146865338bdd9c8068af806`

本仓库与该上游没有共同 git 历史，本 PR 只做播放源分析和移植清单，不自动合并代码。

## 播放源相关提交

| 提交 | 时间 | 说明 |
| --- | --- | --- |
| `21b4b22` | 2026-12-30 00:03:18 +0800 | fix: 避免正片大分段因总时限中断并让自动取图避开下一集预加载 |
| `2a1df99` | 2026-12-29 23:18:12 +0800 | perf: 正片按剩余数据量连续读取并在大分段中断后续读 |
| `a64c28c` | 2026-12-28 16:08:40 +0800 | fix: 合入主分支并解决末集面板与剧情预览的定位冲突 |
| `9068bd4` | 2026-12-28 08:09:18 +0800 | feat: 末集播完后提供下一季详情、预约和可选推荐 |
| `57bc58f` | 2026-12-28 01:32:51 +0800 | feat: 正片长按方向键预览剧情画面，松开后定位 |
| `6ea9ff3` | 2026-12-27 20:27:46 +0800 | fix: 恢复演员与角色页焦点并缓存主创资料 |
| `fa26f0f` | 2026-12-27 16:19:22 +0800 | feat: 在剧集详情增加演员阵容、参演作品与防剧透角色图鉴 |
| `adc3d63` | 2026-12-26 16:23:59 +0800 | fix: 限制历史播放偏好优先级并在高清线路连续失败后短暂复用备用线路 |
| `3eac458` | 2026-12-26 16:20:42 +0800 | feat: 在正式包保留播放画质诊断与候选档位信息 |
| `468ba94` | 2026-12-26 16:01:09 +0800 | fix: 优先完整清晰度阶梯，避免单集形态只返回 720P |
| `c17dc1a` | 2026-12-26 15:53:22 +0800 | feat: 调试包增加画质诊断，展示实际视频轨道与候选档位 |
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
- `M	kotlin-tv/core/src/main/kotlin/com/hongguotv/core/PlaybackShapes.kt`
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
index 5a23b36..1767e7d 100644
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
@@ -134,15 +147,17 @@ internal fun openStream(
     speculative: Boolean = false,
     supportsTrack: (VideoTracks.Track?) -> Boolean,
 ): OpenedStream? {
-    val ladder = repository.streamLadder(id, metadataAhead, speculative)
+    val ladder = repository.streamLadder(id, metadataAhead, speculative, collectQuality = true)
     fun tryOrder(order: List<Rendition>, trackCheck: (VideoTracks.Track?) -> Boolean): OpenedStream? {
         for (rendition in order) {
-            val video = RemoteVideo(http, rendition.toStreamInfo())
+            val video = RemoteVideo(http, rendition.toStreamInfo(), ladder.storyboard)
             try {
                 video.prepare(initialBytes)
                 val track = video.trackInfo()
-                if (trackCheck(track))
+                if (trackCheck(track)) {
+                    QualityDiagnostics.remember(video, ladder, rendition)
                     return OpenedStream(video, rendition, ladder.renditions, track)
+                }
                 Log.i(
                     "HongguoTV",
                     "Skipped ${rendition.quality}P ${rendition.codec}: coded ${track?.width}x${track?.height} beyond decoder capability",
@@ -183,3 +198,7 @@ internal fun shouldAutoDowngrade(
     attempts < maxAttempts &&
         currentQuality > 0 &&
         tiers.any { it.quality in 1 until currentQuality }
+
+/** 仅读取接下来的两个标识，避免长剧开播时复制整个剩余列表。 */
+internal fun episodeLookahead(episodes: List<String>, start: Int): List<String> =
+    List((episodes.size - start).coerceIn(0, 2)) { episodes[start + it] }
diff --git a/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/ContentRepository.kt b/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/ContentRepository.kt
index 456f1a4..1d3af02 100644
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
@@ -84,7 +85,7 @@ data class Series(
     }
 }
 
-data class Detail(val series: Series, val episodes: List<String>)
+data class Detail(val series: Series, val episodes: List<String>, val castRecord: String = "")
 
 data class RankPosition(val rank: Int?, val heat: String, val metrics: String = "")
 
@@ -123,6 +124,13 @@ data class Rendition(
  * decoders at 1920x1088 with width/height checked independently, rejecting portrait sizes.
  */
 class StreamLadder(val renditions: List<Rendition>) {
+    var storyboard: SeekStoryboard? = null
+        internal set
+
+    // 采集画质诊断时填充已过滤的档位数字，不持有原始响应，也不参与选流。
+    var excludedBytevc2: List<Int> = emptyList()
+        internal set
+
     // Ascending order: a greater element is the better tier (higher quality, h264 over others).
     // maxWithOrNull picks the best tier; minWithOrNull yields the closest-below fallback.
     private val better =
@@ -202,6 +210,7 @@ constructor(
     }
     private val site = "https://hongguoduanju.com"
     private val suggestionWebId = UUID.randomUUID().toString()
+    private val searchTitleSeparators = Regex("[\\p{P}\\s\\p{Z}]+")
 
     private data class SearchCursor(
         val searchId: String,
@@ -436,7 +445,7 @@ constructor(
 
     private fun valid(rows: List<Series>) =
         rows
-            .filter { it.id.matches(Regex("[0-9]{1,30}")) && it.title.isNotBlank() }
+            .filter { it.id.matches(VidFormat.PATTERN) && it.title.isNotBlank() }
             .distinctBy { it.id }
 
     fun comicRanking(page: Int = 1): CatalogPage {
@@ -548,13 +557,7 @@ constructor(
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
@@ -565,6 +568,40 @@ constructor(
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
@@ -688,10 +725,19 @@ constructor(
         return CatalogPage(valid(list), tab.optBoolean("has_more", false) && page < 100)
     }
 
-    private val relatedCache = linkedMapOf<String, List<RelatedWork>>()
+    private val relatedCache = linkedMapOf<String, RelatedPlan>()
+
+    fun related(id: String, force: Boolean = false): List<RelatedWork> = relatedPlan(id, force).works
 
-    fun related(id: String, force: Boolean = false): List<RelatedWork> {
-        require(id.matches(Regex("[0-9]{1,30}")))
+    /** 剧终优先复用详情或跨季查询，跨季刚失败时不再重复请求。 */
+    fun finale(current: Series, cacheOnly: Boolean = false): SeriesFinale {
+        val plan = if (cacheOnly) synchronized(relatedCache) { relatedCache[current.id] }
+            else relatedPlan(current.id, false)
+        return if (plan == null) SeriesFinale() else RelatedWorks.finale(current, plan)
+    }
+
+    private fun relatedPlan(id: String, force: Boolean): RelatedPlan {
+        require(id.matches(VidFormat.PATTERN))
         if (!force)
             synchronized(relatedCache) {
                 relatedCache[id]?.let {
@@ -743,8 +789,9 @@ constructor(
                     failure = IOException("相关作品接口暂无响应")
                     continue
                 }
-                val rows = RelatedWorks.parse(raw, id)
+                val rows = RelatedWorks.parsePlan(raw, id)
                 synchronized(relatedCache) {
+                    relatedCache.remove(id)
                     if (relatedCache.size >= 8) relatedCache.remove(relatedCache.keys.first())
                     relatedCache[id] = rows
                 }
@@ -757,23 +804,120 @@ constructor(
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
+        var record = ""
+        val directory = appDirectoryEpisodes(id) { record = it }
+        return resolveDetail(series, directory) {
             router("$site/detail?series_id=$id")
                 .optJSONObject("detail_page")
                 ?.optJSONObject("seriesDetail") ?: throw IOException("剧集详情暂不可用")
-        val raw = o.optJSONArray("vid_list") ?: throw IOException("分集暂不可用")
+        }.copy(castRecord = record)
+    }
+
+    private val castCache = CastCache<List<CastMember>>(20, clock)
+    private val profileCache = CastCache<ActorProfile>(5, clock)
+
+    fun cast(detail: Detail): List<CastMember> {
+        val roles = CastParser.roles(detail.castRecord)
+        if (roles.isNotEmpty()) return roles
+        val id = detail.series.id
+        require(VidFormat.isValid(id))
+        castCache.get(id)?.let { return it }
+        val page = router("$site/detail?series_id=$id").getJSONObject("detail_page").getJSONObject("seriesDetail")
+        return CastParser.actors(page).also { if (it.isNotEmpty()) castCache.put(id, it) }
+    }
+
+    fun cachedActorProfile(id: String) = profileCache.get(id)
+
+    fun actorProfile(id: String): ActorProfile {
+        require(CastParser.actorId.matches(id))
+        profileCache.get(id)?.let { return it }
+        val page = router("$site/character/$id").getJSONObject("character_(id)/page")
+        return CastParser.profile(page, id, ::card).also { if (it.works.isNotEmpty()) profileCache.put(id, it) }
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
+    private fun appDirectoryEpisodes(seriesId: String, record: (String) -> Unit): List<String> =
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
+                record(root.optJSONObject("data")?.optJSONObject("book_info")?.str("record_info").orEmpty())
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
@@ -797,13 +941,17 @@ constructor(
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
@@ -840,9 +988,9 @@ constructor(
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
@@ -889,9 +1037,12 @@ constructor(
 
     /** 使用已实测的新签名协议；前台八秒、后台两秒，后台不得触发设备注册。 */
     @JvmOverloads
-    fun streamLadder(id: String, metadataAhead: List<String> = emptyList(), speculative: Boolean = false): StreamLadder {
-        require(id.matches(Regex("[0-9]{1,30}")))
-        require(metadataAhead.size <= 2 && metadataAhead.all { it.matches(Regex("[0-9]{1,30}")) })
+    fun streamLadder(
+        id: String, metadataAhead: List<String> = emptyList(), speculative: Boolean = false,
+        collectQuality: Boolean = false,
+    ): StreamLadder {
+        require(id.matches(VidFormat.PATTERN))
+        require(metadataAhead.size <= 2 && metadataAhead.all { it.matches(VidFormat.PATTERN) })
         RequestScope.ensureActive()
         val firstRead = synchronized(requestedPlaybackModels) { requestedPlaybackModels.add(id).also {
             while (requestedPlaybackModels.size > 64) requestedPlaybackModels.remove(requestedPlaybackModels.first())
@@ -901,7 +1052,7 @@ constructor(
         return RequestScope.withDeadline(deadline) {
             if (handoff != null) {
                 try {
-                    return@withDeadline parsePlaybackEntry(handoff)
+                    return@withDeadline parsePlaybackEntry(handoff, collectQuality = collectQuality)
                 } catch (_: IOException) {
                     RequestScope.ensureActive()
                 }
@@ -1008,9 +1159,13 @@ constructor(
                                                 segment = shape.path.segment,
                                             )
                                 }
-                            val ladder = parsePlaybackEntry(model, client)
+                            val ladder = parsePlaybackEntry(model, client, collectQuality)
                             RequestScope.ensureActive()
-                            PlaybackShapeMemory.success(shape)
+                            PlaybackShapeMemory.success(
+                                shape,
+                                missedBoth = !speculative && index >= PlaybackShape.fullLadder.size &&
+                                    shapes.take(index).containsAll(PlaybackShape.fullLadder),
+                            )
                             return model to ladder
                         } catch (error: IOException) {
                             RequestScope.ensureActive()
@@ -1048,8 +1203,8 @@ constructor(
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
@@ -1240,14 +1395,17 @@ constructor(
     }
 
     /** 新旧传输共用解析和解密，避免更换接口时放宽电视编码及内容密钥校验。 */
-    private fun parsePlaybackEntry(entry: JSONObject, client: OkHttpClient = http): StreamLadder {
+    private fun parsePlaybackEntry(
+        entry: JSONObject, client: OkHttpClient = http, collectQuality: Boolean = false,
+    ): StreamLadder {
         val model = entry.optJSONObject("video_model")
             ?: runCatching { JSONObject(entry.str("video_model")) }.getOrNull()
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
@@ -1283,8 +1441,32 @@ constructor(
                     }
                     .getOrNull()
             }
-        if (inline.isNotEmpty()) return StreamLadder(inline)
-        val raw = model.opt("fallback_api") ?: throw IOException("没有电视可播放的清晰度，请稍后再试或选择其他剧集")
+        // 只看本次响应里的元数据，不额外查询片源。
+        val excluded = if (collectQuality) mutableListOf<Int>() else null
+        fun recordExcluded(meta: JSONObject, field: String) {
+            if (meta.str("codec_type").lowercase() in setOf("bytevc2", "bvc2")) {
+                val value = meta.str(field).ifBlank {
+                    val w = dimension(meta, "vwidth", "width") ?: Int.MAX_VALUE
+                    val h = dimension(meta, "vheight", "height") ?: Int.MAX_VALUE
+                    minOf(w, h).takeIf { it != Int.MAX_VALUE }?.toString().orEmpty()
+                }
+                excluded?.add(qualityNumber(value))
+            }
+        }
+        if (excluded != null) inlineRows.forEach { row ->
+            row.optJSONObject("video_meta")?.let { recordExcluded(it, "definition") }
+        }
+        fun ladder(rows: List<Rendition>) = StreamLadder(rows).apply {
+            excludedBytevc2 = excluded.orEmpty()
+            // 缩略图元数据异常不能影响播放或触发额外的片源重试。
+            storyboard = runCatching { SeekStoryboard.parse(model) }.getOrNull()
+        }
+        if (inline.isNotEmpty()) return ladder(inline)
+        val raw = model.opt("fallback_api") ?: run {
+            // 非空 video_list 解析后没有任何可用档位（典型为全档 bytevc2）：属于确定性不可播。
+            if (inlineRows.isNotEmpty()) throw NoPlayableQualityException()
+            throw IOException("没有电视可播放的清晰度，请稍后再试或选择其他剧集")
+        }
         val fallback =
             when (raw) {
                 is JSONObject -> raw.str("fallback_api")
@@ -1300,6 +1482,7 @@ constructor(
                 ?: throw IOException("没有播放资源")
         var videoList = info.optJSONObject("video_list") ?: throw IOException("没有可用清晰度")
         val offered = videoList.keys().asSequence().mapNotNull(videoList::optJSONObject).toList()
+        if (excluded != null) offered.forEach { recordExcluded(it, "quality_desc") }
         if (offered.isNotEmpty() && offered.all {
                 it.str("main_url").isNotBlank() &&
                     it.str("codec_type").lowercase() in setOf("bytevc2", "bvc2")
@@ -1361,8 +1544,12 @@ constructor(
                     }
                     .getOrNull()
             }
-        if (renditions.isEmpty()) throw IOException("没有电视可播放的清晰度，请稍后再试或选择其他剧集")
-        return StreamLadder(renditions)
+        if (renditions.isEmpty()) {
+            // 供给返回了档位但解析后没有可用档位（全档 bytevc2 等）：按确定性不可播向上传递。
+            if (videoList.length() > 0) throw NoPlayableQualityException()
+            throw IOException("没有电视可播放的清晰度，请稍后再试或选择其他剧集")
+        }
+        return ladder(renditions)
     }
 
     private fun readPlaybackFallback(url: String, client: OkHttpClient): JSONObject? {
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
diff --git a/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/PlaybackShapes.kt b/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/PlaybackShapes.kt
index 19cc714..75dff14 100644
--- a/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/PlaybackShapes.kt
+++ b/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/PlaybackShapes.kt
@@ -56,6 +56,16 @@ data class PlaybackShape(val path: PlaybackPath, val signer: PlaybackSigner) {
                 PlaybackShape(PlaybackPath.POST_PLAYER, PlaybackSigner.ARGUS),
             )
 
+        /**
+         * 能返回完整清晰度阶梯的形态：preload 与 video_tab 返回 360P–1080P 多档；
+         * 单集 `video_model/v1` 当前只返回一档 720P（约 364 kbps），仅作为兜底。
+         */
+        val fullLadder: List<PlaybackShape> =
+            listOf(
+                PlaybackShape(PlaybackPath.POST_PRELOAD, PlaybackSigner.V5),
+                PlaybackShape(PlaybackPath.GET_VIDEO_TAB, PlaybackSigner.V5),
+            )
+
         fun parse(value: String?): PlaybackShape? = all.firstOrNull { it.label == value }
     }
 }
@@ -63,7 +73,7 @@ data class PlaybackShape(val path: PlaybackPath, val signer: PlaybackSigner) {
 /**
  * 记住最近一次成功的形态：进程内生效，[onChange] 由 app 层接到偏好存储上。
  *
- * 顺序规则：优先上次成功的形态，其余按 [PlaybackShape.all] 兜底；
+ * 顺序规则：完整档位优先，历史偏好仅在同组内优先，短期冷却除外；
  * 首选形态连续失败两次即清空，避免平台长期关掉某条组合时每次都白试。
  */
 object PlaybackShapeMemory {
@@ -75,24 +85,52 @@ object PlaybackShapeMemory {
 
     fun current(): PlaybackShape? = preferred
 
+    @Synchronized
     fun restore(shape: PlaybackShape?) {
         preferred = shape
         failures.clear()
+        lastMiss = null
+        coolingSince = null
     }
 
-    fun order(): List<PlaybackShape> =
-        buildList {
-            preferred?.let { add(it) }
-            PlaybackShape.all.filterTo(this) { it != preferred }
+    private const val WINDOW_NS = 30_000_000_000L
+    private var lastMiss: Long? = null
+    private var coolingSince: Long? = null
+
+    @Synchronized
+    fun order(now: Long = System.nanoTime()): List<PlaybackShape> {
+        val first = preferred
+        val cooling = coolingSince?.let { now - it < WINDOW_NS } == true
+        return buildList {
+            // 冷却只提前一条已验证的兜底；它失效时立即尝试完整档位。
+            if (first != null && (first in PlaybackShape.fullLadder || cooling)) add(f

...（diff 过长，已截断）

```

</details>
