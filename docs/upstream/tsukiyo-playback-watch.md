# tsukiyo-zero 上游播放源监控

- 检查时间：2026-12-13 06:38 UTC
- 上游：`tsukiyo-zero/hongguoTV`
- 上游版本：`0.1.41`
- 上游提交：`e51038899efb559a8911f4ca7354a7b8767ecdf1`
- 上次记录：`095efea532d9bcb62146865338bdd9c8068af806`

本仓库与该上游没有共同 git 历史，本 PR 只做播放源分析和移植清单，不自动合并代码。

## 播放源相关提交

| 提交 | 时间 | 说明 |
| --- | --- | --- |
| `83d6359` | 2026-11-27 11:57:29 +0800 | fix: 详情改用 App 目录接口，恢复完整分集与播放 |

## 变更文件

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
diff --git a/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/ContentRepository.kt b/kotlin-tv/core/src/main/kotlin/com/hongguotv/core/ContentRepository.kt
index 456f1a4..e8cc2d7 100644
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
@@ -436,7 +437,7 @@ constructor(
 
     private fun valid(rows: List<Series>) =
         rows
-            .filter { it.id.matches(Regex("[0-9]{1,30}")) && it.title.isNotBlank() }
+            .filter { it.id.matches(VidFormat.PATTERN) && it.title.isNotBlank() }
             .distinctBy { it.id }
 
     fun comicRanking(page: Int = 1): CatalogPage {
@@ -691,7 +692,7 @@ constructor(
     private val relatedCache = linkedMapOf<String, List<RelatedWork>>()
 
     fun related(id: String, force: Boolean = false): List<RelatedWork> {
-        require(id.matches(Regex("[0-9]{1,30}")))
+        require(id.matches(VidFormat.PATTERN))
         if (!force)
             synchronized(relatedCache) {
                 relatedCache[id]?.let {
@@ -758,22 +759,82 @@ constructor(
     }
 
     fun detail(id: String): Detail {
-        require(id.matches(Regex("[0-9]{1,30}")))
+        require(id.matches(VidFormat.PATTERN))
         val o =
             router("$site/detail?series_id=$id")
                 .optJSONObject("detail_page")
                 ?.optJSONObject("seriesDetail") ?: throw IOException("剧集详情暂不可用")
-        val raw = o.optJSONArray("vid_list") ?: throw IOException("分集暂不可用")
-        val episodes = (0 until raw.length()).map { raw.getString(it) }
+        // 2026-11-27 起网页详情只给前 3 集且 vid 变成 `v1_` 前缀（播放接口不认），
+        // 完整分集改由 App 目录接口提供（数字 item_id）；网页结果作为兜底。
+        val episodes =
+            appDirectoryEpisodes(id).ifEmpty {
+                val raw = o.optJSONArray("vid_list") ?: throw IOException("分集暂不可用")
+                (0 until raw.length()).map { raw.getString(it) }
+            }
         if (
             episodes.isEmpty() ||
-                episodes.any { !it.matches(Regex("[0-9]{1,30}")) } ||
+                episodes.any { !it.matches(VidFormat.PATTERN) } ||
                 episodes.distinct().size != episodes.size
         )
             throw IOException("分集数据异常")
         return Detail(card(o).copy(id = id), episodes)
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
+                    .mapNotNull { list.optJSONObject(it)?.optString("item_id")?.takeIf(VidFormat::isValid) }
+            }
+        } catch (problem: Exception) {
+            if (Thread.currentThread().isInterrupted) throw problem
+            emptyList()
+        }
+
     /**
      * 官方 App 现行的播放模型接口：`GET /reading/bookapi/video_tab/multi_video_model/v1/`。
      *
@@ -841,7 +902,7 @@ constructor(
 
     /** 诊断旁路：返回原始 video_list 各档（含 bytevc2），不参与正式播放路径；relay 探针专用。 */
     fun rawVideoModel(id: String): List<Rendition> {
-        require(id.matches(Regex("[0-9]{1,30}")))
+        require(id.matches(VidFormat.PATTERN))
         val entry = tabVideoModel(id, playbackSession.profile(http)) ?: return emptyList()
         val model = entry.optJSONObject("video_model") ?: JSONObject(entry.str("video_model"))
         return model.optJSONArray("video_list")?.objects().orEmpty().mapNotNull { row ->
@@ -890,8 +951,8 @@ constructor(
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
@@ -1048,8 +1109,8 @@ constructor(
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
