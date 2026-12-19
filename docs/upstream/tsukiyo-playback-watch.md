# tsukiyo-zero 上游播放源监控

- 检查时间：2026-12-19 08:37 UTC
- 上游：`tsukiyo-zero/hongguoTV`
- 上游版本：`0.1.44`
- 上游提交：`bbab0aa14b3f34eef53a4a3dbcafcb06da409b61`
- 上次记录：`095efea532d9bcb62146865338bdd9c8068af806`

本仓库与该上游没有共同 git 历史，本 PR 只做播放源分析和移植清单，不自动合并代码。

## 播放源相关提交

| 提交 | 时间 | 说明 |
| --- | --- | --- |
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

## 播放地址/参数差异

| 项目 | 上游新增 | 本地新增 |
| --- | --- | --- |
| 播放/模型地址 | `https://api5-normal-sinfonlineb.fqnovel.com/reading/bookapi/video_tab/multi_video_model/v1`、`https://reading.snssdk.com`、`https://reading.snssdk.com/novel/player/multi_video_model/preload/v1` | `https://api5-normal-sinfonlineb.fqnovel.com/reading/bookapi/video_tab/multi_video_model/v1/` |
| 模型路径 | `novel/player/multi_video_model/preload/v1`、`novel/player/multi_video_model/v1` | — |
| 签名 field21 | `312` | `369` |
| version_code | `74532` | `73532`、`74332`、`74732` |
| version_name | `7.4.5.32` | `7.4.3.32`、`7.4.7.32` |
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
index 3b7c24e..612d153 100644
--- a/kotlin-tv/app/src/main/kotlin/com/hongguotv/nativeapp/FeedPlayback.kt
+++ b/kotlin-tv/app/src/main/kotlin/com/hongguotv/nativeapp/FeedPlayback.kt
@@ -191,7 +191,7 @@ internal class PublicFeedBackend(
         startupCache?.saveCursor(cacheIdentity, category?.route ?: "recommend", cursor.snapshot())
     }
 
-    override fun detail(series: Series) = timed("detail") { repository.detail(series.id) }
+    override fun detail(series: Series) = timed("detail") { repository.detail(series) }
 
     private fun open(id: String, speculative: Boolean = false): OpenedStream =
         openStream(
@@ -380,11 +380,7 @@ internal class Media3TrialPlayback(context: Context) : TrialPlayback {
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
diff --git a/kotlin-tv/app/src/main/kotlin/com/hongguotv/nativeapp/PlaybackSources.kt b/kotlin-tv/app/src/main/kotlin/com/hongguotv/nativeapp/PlaybackSources.kt
index 5a23b36..377afe3 100644
--- a/kotlin-tv/app/src/main/kotlin/com/hongguotv/nativeapp/PlaybackSources.kt
+++ b/kotlin-tv/app/src/main/kotlin/com/hongguotv/nativeapp/PlaybackSources.kt
@@ -48,7 +48,6 @@ internal fun playbackFailureSummary(problem: Throwable, decoderMode: DecoderMode
             "视频服务器不支持分段读取",
             // 伴机交互文案原样透出（RelayException 的全部消息以「伴机」开头）。
             "伴机",
-            "本集没有 bytevc2 档位",
         )
     causes
         .mapNotNull { it.message }
diff --git a/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/ContentRepository.kt b/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/ContentRepository.kt
index 456f1a4..23812c9 100644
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
diff --git a/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/MobilePlayback.kt b/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/MobilePlayback.kt
index 034b655..1a8b2ae 100644
--- a/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/MobilePlayback.kt
+++ b/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/MobilePlayback.kt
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
```

</details>
