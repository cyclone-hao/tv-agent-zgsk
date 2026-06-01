# Android TV 应用开发指南

**适用场景**：电视大屏智能体平台 - 语音找影片 + 家庭服务
**技术选型**：Jetpack Compose for TV (2026 年官方推荐)
**目标设备**：Android TV 系统 / Google TV / 电视盒子

---

## 一、环境搭建

### 1.1 系统要求

| 组件 | 要求 |
|------|------|
| Android Studio | Ladybug (2024.2.1) 或更新 |
| JDK | 17 或更高 |
| 最低 SDK | API 21 (Android 5.0) |
| 目标 SDK | API 34 (Android 14) |

### 1.2 创建 TV 项目

1. **Android Studio → New Project → TV Activity**

2. **选择模板**：
   - Leanback Launcher (传统)
   - Compose for TV (推荐)

3. **配置项目**：
```kotlin
// build.gradle.kts (Module)
plugins {
    alias(libs.plugins.android.application)
    alias(libs.plugins.kotlin.android)
    alias(libs.plugins.kotlin.compose)
}

android {
    namespace = "com.yourapp.tv"
    compileSdk = 34

    defaultConfig {
        applicationId = "com.yourapp.tv"
        minSdk = 24  // TV 建议最低 24
        targetSdk = 34
        versionCode = 1
        versionName = "1.0"
    }

    buildTypes {
        release {
            isMinifyEnabled = false
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }
}

dependencies {
    // Jetpack Compose for TV
    implementation(platform(libs.androidx.compose.platform.bom))
    implementation(libs.androidx.compose.foundation.foundation)
    implementation(libs.androidx.compose.ui.ui)
    implementation(libs.androidx.compose.ui.ui_graphics)
    implementation(libs.androidx.compose.ui.ui_tooling)
    implementation(libs.androidx.compose.material3.material3)
    implementation(libs.androidx.compose.material3.material3.tv)
    
    // TV 专用库
    implementation(libs.androidx.tv.foundation)
    implementation(libs.androidx.tv.material)
    
    // 语音交互
    implementation(libs.androidx.core.ktx)
    
    // 网络请求
    implementation(libs.retrofit)
    implementation(libs.converter.gson)
    
    // 图片加载
    implementation(libs.coil.compose)
    implementation(libs.coil.network.okhttp)
    
    // 视频播放
    implementation(libs.androidx.media3.exoplayer)
    implementation(libs.androidx.media3.ui)
}
```

### 1.3 模拟器配置

```xml
<!-- AndroidManifest.xml -->
<manifest>
    <!-- 声明 TV 应用 -->
    <uses-feature
        android:name="android.software.leanback"
        android:required="true" />
    
    <!-- 不需要触摸屏 -->
    <uses-feature
        android:name="android.hardware.touchscreen"
        android:required="false" />
    
    <!-- 麦克风权限 (语音) -->
    <uses-permission android:name="android.permission.RECORD_AUDIO" />
    
    <!-- 网络权限 -->
    <uses-permission android:name="android.permission.INTERNET" />
    
    <!-- 摄像头权限 (视频通话) -->
    <uses-permission android:name="android.permission.CAMERA" />
    
    <application
        android:banner="@drawable/tv_banner"
        android:icon="@drawable/tv_icon"
        android:label="@string/app_name"
        android:theme="@style/Theme.YourApp">
        
        <!-- 主 Activity -->
        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:screenOrientation="landscape">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LEANBACK_LAUNCHER" />
            </intent-filter>
        </activity>
    </application>
</manifest>
```

---

## 二、遥控器交互设计

### 2.1 遥控器按键映射

```
┌─────────────────────────────────────────┐
│           遥控器按键布局                 │
├─────────────────────────────────────────┤
│         [电源] [设置] [麦克风]           │
│                                         │
│              [▲] (上)                   │
│    [◀] (左) [●] (确认) [▶] (右)          │
│              [▼] (下)                   │
│                                         │
│    [返回] [主页] [菜单] [播放/暂停]       │
└─────────────────────────────────────────┘
```

### 2.2 焦点管理（核心）

```kotlin
// 方向键导航的核心：Focusable + focusIndicator
@Composable
fun RemoteNavigableGrid() {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .focusable()  // 根容器可聚焦
    ) {
        // 横向排列的卡片
        Row {
            repeat(5) { index ->
                FocusableCard(
                    onFocus = {
                        // 聚焦时的回调
                        println("Card $index focused")
                    }
                ) {
                    // 点击时的回调
                    println("Card $index clicked")
                }
            }
        }
    }
}

@Composable
fun FocusableCard(
    onFocus: () -> Unit,
    onClick: () -> Unit,
    content: @Composable () -> Unit
) {
    var isFocused by remember { mutableStateOf(false) }
    
    Box(
        modifier = Modifier
            .size(200.dp, 120.dp)
            .focusable()  // 可聚焦
            .onFocusChanged { focusState ->
                isFocused = focusState.isFocused
                if (isFocused) onFocus()
            }
            .onKeyEvent { keyEvent ->
                // 处理按键事件
                if (keyEvent.key == Key.DirectionCenter) {
                    onClick()
                    true
                } else {
                    false
                }
            }
            .border(
                width = if (isFocused) 4.dp else 1.dp,
                color = if (isFocused) Color.Blue else Color.Gray,
                shape = RoundedCornerShape(8.dp)
            )
            .background(
                color = if (isFocused) Color.LightGray else Color.White
            ),
        contentAlignment = Alignment.Center
    ) {
        content()
    }
}
```

### 2.3 使用 TvMaterial3 组件

```kotlin
@Composable
fun TvAppScreen() {
    TvScaffold {
        Column {
            // 语音搜索按钮
            TvButton(
                onClick = { startVoiceSearch() },
                colors = TvButtonDefaults.colors()
            ) {
                Icon(
                    imageVector = Icons.Default.Mic,
                    contentDescription = "语音搜索"
                )
                Text("按遥控器麦克风键说话")
            }
            
            // 影片网格
            LazyVerticalGrid(
                columns = GridCells.Fixed(4),
                contentPadding = PaddingValues(16.dp),
                horizontalArrangement = Arrangement.spacedBy(16.dp),
                verticalArrangement = Arrangement.spacedBy(16.dp)
            ) {
                items(movies) { movie ->
                    MovieCard(movie = movie)
                }
            }
        }
    }
}

@Composable
fun MovieCard(movie: Movie) {
    var isFocused by remember { mutableStateOf(false) }
    
    Card(
        modifier = Modifier
            .width(200.dp)
            .height(300.dp)
            .focusable()
            .onFocusChanged { isFocused = it.isFocused }
            .onKeyEvent { keyEvent ->
                if (keyEvent.key == Key.DirectionCenter && isFocused) {
                    playMovie(movie)
                    true
                } else {
                    false
                }
            },
        colors = CardDefaults.cardColors(
            containerColor = if (isFocused) 
                MaterialTheme.colorScheme.primaryContainer 
            else 
                MaterialTheme.colorScheme.surface
        )
    ) {
        Column {
            // 影片封面
            AsyncImage(
                model = movie.posterUrl,
                contentDescription = movie.title,
                modifier = Modifier.fillMaxWidth()
            )
            
            // 影片信息
            Text(
                text = movie.title,
                style = MaterialTheme.typography.bodyLarge,
                modifier = Modifier.padding(8.dp)
            )
        }
    }
}
```

---

## 三、语音功能集成

### 3.1 方案对比

| 方案 | 优点 | 缺点 | 成本 |
|------|------|------|------|
| **系统 SpeechRecognizer** | 免费、离线可用 | 准确率一般 | 免费 |
| **讯飞 API** | 中文识别率高 | 需联网 | ¥0.005/次 |
| **百度语音 API** | 支持方言 | 需联网 | ¥0.004/次 |
| **Google Speech-to-Text** | 多语言支持好 | 需 Google 服务 | $0.006/分钟 |

### 3.2 讯飞 ASR 集成

```kotlin
// build.gradle.kts
dependencies {
    implementation("com.iflytek.cloud:msc:1.0.0")  // 讯飞 MSC
}

// MainActivity.kt
class MainActivity : ComponentActivity() {
    
    private lateinit var speechRecognizer: SpeechRecognizer
    
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        
        // 初始化讯飞
        SpeechUtility.createUtility(this, "appid=YOUR_APP_ID")
        
        speechRecognizer = SpeechRecognizer.create(this)
        
        // 设置参数
        val params = Bundle()
        params.setString(SpeechConstant.ENGINE_TYPE, SpeechConstant.TYPE_CLOUD)
        params.setString(SpeechConstant.LANGUAGE, "zh_cn")
        params.setBoolean(SpeechConstant.ASR_PTT, true)  // 一键识别
        
        speechRecognizer.setParameter(params)
        
        // 设置监听器
        speechRecognizer.setListener(object : SpeechListener() {
            override fun onBeginOfSpeech() {
                // 开始录音
                runOnUiThread { showListeningUI() }
            }
            
            override fun onResult(results: RecognizerResult) {
                // 识别结果
                val text = JsonParser.parseIatResult(results.resultString)
                runOnUiThread { handleVoiceCommand(text) }
            }
            
            override fun onError(error: SpeechError) {
                // 错误处理
                runOnUiThread { showError(error.description) }
            }
        })
    }
    
    // 开始语音识别
    private fun startVoiceSearch() {
        speechRecognizer.startListening(null)
    }
    
    // 处理语音指令
    private fun handleVoiceCommand(command: String) {
        // 发送到你的后端 LLM 进行意图理解
        viewModel.sendVoiceCommand(command)
    }
}
```

### 3.3 使用系统语音助手（更简单）

```kotlin
// 使用 Android 系统自带的语音识别
private fun startSystemVoiceSearch() {
    val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
        putExtra(
            RecognizerIntent.EXTRA_LANGUAGE_MODEL,
            RecognizerIntent.LANGUAGE_MODEL_FREE_FORM
        )
        putExtra(RecognizerIntent.EXTRA_LANGUAGE, Locale.CHINA)
        putExtra(RecognizerIntent.EXTRA_PROMPT, "请说出想看的影片")
        putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 1)
    }
    
    try {
        startActivityForResult(intent, REQUEST_VOICE_SEARCH)
    } catch (e: ActivityNotFoundException) {
        // 设备不支持，降级到文字输入
        showKeyboardInput()
    }
}

override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
    super.onActivityResult(requestCode, resultCode, data)
    
    if (requestCode == REQUEST_VOICE_SEARCH && resultCode == RESULT_OK) {
        val results = data?.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS)
        val command = results?.firstOrNull()
        if (command != null) {
            handleVoiceCommand(command)
        }
    }
}
```

### 3.4 TTS 语音合成

```kotlin
// 使用系统 TTS
class TextToSpeechManager(context: Context) : TextToSpeech.OnInitListener {
    
    private var tts: TextToSpeech? = null
    
    override fun onInit(status: Int) {
        if (status == TextToSpeech.SUCCESS) {
            tts?.language = Locale.CHINA
            tts?.setOnUtteranceProgressListener(object : UtteranceProgressListener() {
                override fun onStart(utteranceId: String?) {}
                override fun onDone(utteranceId: String?) {}
                override fun onError(utteranceId: String?) {}
            })
        }
    }
    
    fun speak(text: String) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
            tts?.speak(text, TextToSpeech.QUEUE_FLUSH, null, null)
        }
    }
    
    fun release() {
        tts?.stop()
        tts?.shutdown()
    }
}

// 使用示例
@Composable
fun VoiceFeedback(message: String) {
    val ttsManager = remember { TextToSpeechManager(LocalContext.current) }
    
    LaunchedEffect(message) {
        ttsManager.speak(message)
    }
    
    Text(text = message)
}
```

---

## 四、核心功能实现

### 4.1 影片搜索界面

```kotlin
@Composable
fun MovieSearchScreen(
    viewModel: MovieViewModel = hiltViewModel()
) {
    val uiState by viewModel.uiState.collectAsState()
    var searchQuery by remember { mutableStateOf("") }
    var isSearching by remember { mutableStateOf(false) }
    
    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.background)
            .padding(24.dp)
    ) {
        // 搜索栏
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(
                text = "想看什么？",
                style = MaterialTheme.typography.headlineLarge,
                color = MaterialTheme.colorScheme.onBackground
            )
            
            // 语音搜索按钮
            TvButton(
                onClick = { 
                    isSearching = true
                    // 触发语音识别
                },
                enabled = !isSearching
            ) {
                Icon(
                    imageVector = Icons.Default.Mic,
                    contentDescription = "语音搜索"
                )
            }
        }
        
        Spacer(modifier = Modifier.height(24.dp))
        
        // 影片网格
        when (uiState) {
            is UiState.Loading -> {
                CircularProgressIndicator()
            }
            is UiState.Success -> {
                val movies = (uiState as UiState.Success).movies
                LazyVerticalGrid(
                    columns = GridCells.Fixed(5),
                    horizontalArrangement = Arrangement.spacedBy(16.dp),
                    verticalArrangement = Arrangement.spacedBy(16.dp)
                ) {
                    items(movies) { movie ->
                        MovieCard(
                            movie = movie,
                            onPlay = { viewModel.playMovie(movie) }
                        )
                    }
                }
            }
            is UiState.Error -> {
                Text(text = (uiState as UiState.Error).message)
            }
        }
    }
}
```

### 4.2 设备控制（红外/CEC）

```kotlin
// 通过后端控制红外发射器
class DeviceControlManager @Inject constructor(
    private val apiService: ApiService
) {
    
    // 换台
    suspend fun changeChannel(channelName: String): Result<Unit> {
        return apiService.sendIRCommand(
            IRIssue(
                deviceId = "living_room_tv",
                command = "channel_" + channelName
            )
        )
    }
    
    // 音量控制
    suspend fun setVolume(level: Int): Result<Unit> {
        return apiService.sendIRCommand(
            IRIssue(
                deviceId = "living_room_tv",
                command = "volume_" + level
            )
        )
    }
    
    // 播放控制
    suspend fun controlPlayback(action: PlaybackAction): Result<Unit> {
        return apiService.sendCECCommand(
            CECCommand(
                action = action.name
            )
        )
    }
}

// API 服务
interface ApiService {
    @POST("device/ir")
    suspend fun sendIRCommand(@Body command: IRIssue): Response<Unit>
    
    @POST("device/cec")
    suspend fun sendCECCommand(@Body command: CECCommand): Response<Unit>
}
```

### 4.3 摄像头监控

```kotlin
@Composable
fun CameraMonitorScreen(
    cameras: List<Camera> = viewModel.cameras
) {
    LazyVerticalGrid(
        columns = GridCells.Adaptive(minSize = 320.dp)
    ) {
        items(cameras) { camera ->
            CameraFeed(
                camera = camera,
                modifier = Modifier.aspectRatio(16f / 9f)
            )
        }
    }
}

@Composable
fun CameraFeed(
    camera: Camera,
    modifier: Modifier = Modifier
) {
    var isPlaying by remember { mutableStateOf(false) }
    
    ExoPlayer(LocalContext.current).apply {
        setMediaItem(
            MediaItem.fromUri(camera.rtspUrl)
        )
        prepare()
        playWhenReady = true
    }
    
    PlayerView(
        player = player,
        modifier = modifier,
        useController = false  // TV 端不显示控制条
    )
}
```

### 4.4 视频通话

```kotlin
@Composable
fun VideoCallScreen(
    callId: String,
    viewModel: VideoCallViewModel = hiltViewModel()
) {
    val localVideo by viewModel.localVideo.collectAsState()
    val remoteVideo by viewModel.remoteVideo.collectAsState()
    
    Box(modifier = Modifier.fillMaxSize()) {
        // 远端视频（全屏）
        AsyncImage(
            model = remoteVideo,
            contentDescription = "远端视频",
            modifier = Modifier.fillMaxSize()
        )
        
        // 本地视频（画中画）
        AsyncImage(
            model = localVideo,
            contentDescription = "本地视频",
            modifier = Modifier
                .size(160.dp, 120.dp)
                .align(Alignment.TopEnd)
                .padding(16.dp)
        )
        
        // 控制按钮
        Row(
            modifier = Modifier
                .align(Alignment.BottomCenter)
                .padding(32.dp),
            horizontalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            TvButton(onClick = { viewModel.toggleMute() }) {
                Icon(
                    imageVector = if (viewModel.isMuted) Icons.Default.MicOff else Icons.Default.Mic,
                    contentDescription = "静音"
                )
            }
            
            TvButton(onClick = { viewModel.endCall() }) {
                Icon(
                    imageVector = Icons.Default.CallEnd,
                    contentDescription = "挂断",
                    tint = Color.Red
                )
            }
        }
    }
}
```

---

## 五、与后端对接

### 5.1 后端 API 设计

```typescript
// 你的后端 API (FastAPI)

# 语音指令处理
POST /api/voice/command
{
    "audio_base64": "...",  // 可选，直接传音频
    "text": "我想看周星驰的电影",  // 或者传识别后的文字
    "device_id": "living_room_tv"
}

Response:
{
    "intent": "search_movie",
    "entities": {
        "actor": "周星驰",
        "type": "电影"
    },
    "action": "show_results",
    "data": {
        "movies": [...]
    },
    "tts_response": "找到以下周星驰的电影..."
}

# 换台
POST /api/device/channel
{
    "channel_name": "CCTV5",
    "device_id": "living_room_tv"
}

# 家庭相册
GET /api/album/photos
POST /api/album/upload
POST /api/album/restore  # AI 修复

# 摄像头
GET /api/cameras
GET /api/cameras/{id}/stream  # 返回 RTSP URL

# 视频通话（WebRTC 信令）
POST /api/call/start
POST /api/call/offer
POST /api/call/answer
POST /api/call/ice-candidate
```

### 5.2 TV 端网络调用

```kotlin
// Retrofit 客户端
object ApiClient {
    private const val BASE_URL = "http://your-server-api.com"
    
    val apiService: ApiService by lazy {
        Retrofit.Builder()
            .baseUrl(BASE_URL)
            .addConverterFactory(GsonConverterFactory.create())
            .build()
            .create(ApiService::class.java)
    }
}

// ViewModel
@HiltViewModel
class MovieViewModel @Inject constructor(
    private val apiService: ApiService
) : ViewModel() {
    
    private val _uiState = MutableStateFlow<UiState>(UiState.Loading)
    val uiState: StateFlow<UiState> = _uiState
    
    fun searchMovies(query: String) {
        viewModelScope.launch {
            try {
                val response = apiService.searchMovies(query)
                _uiState.value = UiState.Success(response.movies)
            } catch (e: Exception) {
                _uiState.value = UiState.Error(e.message ?: "未知错误")
            }
        }
    }
    
    fun sendVoiceCommand(audioData: ByteArray) {
        viewModelScope.launch {
            try {
                val response = apiService.sendVoiceCommand(audioData)
                // 处理返回的意图和动作
                handleIntent(response.intent, response.data)
            } catch (e: Exception) {
                // 错误处理
            }
        }
    }
    
    private fun handleIntent(intent: String, data: Any) {
        when (intent) {
            "search_movie" -> {
                // 显示搜索结果
            }
            "change_channel" -> {
                // 执行换台
            }
        }
    }
}
```

---

## 六、打包发布

### 6.1 构建配置

```kotlin
// build.gradle.kts
android {
    buildTypes {
        release {
            isMinifyEnabled = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}
```

### 6.2 生成 APK

```bash
# 调试版
./gradlew assembleDebug

# 发布版
./gradlew assembleRelease

# APK 位置
# app/build/outputs/apk/release/app-release.apk
```

### 6.3 安装到电视

```bash
# 通过 ADB 安装
adb connect YOUR_TV_IP:5555
adb install app-release.apk
```

---

## 七、开发检查清单

### 发布前必查

- [ ] 遥控器方向键导航正常
- [ ] 所有按钮可聚焦
- [ ] 焦点指示器可见
- [ ] 语音功能可用
- [ ] 长文本显示完整
- [ ] 错误状态有提示
- [ ] 加载状态有显示
- [ ] 横屏布局正确
- [ ] 内存泄漏检查
- [ ] 启动时间 < 3 秒

---

## 八、参考资源

### 官方文档
- [Android TV 开发指南](https://developer.android.com/training/tv)
- [Compose for TV](https://developer.android.com/training/tv/playback/compose)
- [TvMaterial3](https://android-docs.cn/jetpack/androidx/releases/tv)

### 开源项目
- [Android TV Sample Apps](https://github.com/androidx/androidx/tree/androidx-main/tv/sample)
- [Leanback Sample](https://github.com/googlesamples/androidtvLeanback)

### 第三方库
- [Retrofit](https://square.github.io/retrofit/) - HTTP 客户端
- [Coil](https://coil-kt.github.io/coil/) - 图片加载
- [ExoPlayer](https://exoplayer.dev/) - 视频播放

---

## 九、预计开发周期

| 功能 | 工时 | 说明 |
|------|------|------|
| 环境搭建 + 基础框架 | 2 天 | 项目配置、导航框架 |
| 影片搜索界面 | 3 天 | 网格布局、焦点管理 |
| 语音集成 | 3 天 | ASR + 后端对接 |
| 设备控制 | 3 天 | 红外/CEC 对接 |
| 摄像头监控 | 3 天 | RTSP 播放 |
| 视频通话 | 5 天 | WebRTC 集成 |
| 家庭相册 | 3 天 | 上传 + 展示 |
| 测试 + 优化 | 3 天 | 真机测试、性能优化 |
| **合计** | **25 天** | 1-2 人可并行 |

---

## 十、硬件采购建议

| 设备 | 用途 | 价格 |
|------|------|------|
| Android TV 开发板 | 开发调试 | ¥500-1000 |
| 小米盒子/当贝盒子 | 真机测试 | ¥300-500 |
| USB 摄像头 | 视频通话测试 | ¥100 |
| BroadLink RM4 Pro | 红外控制测试 | ¥200 |
| **合计** | | **¥1100-1800** |

---

这份指南涵盖了从环境搭建到核心功能实现的完整流程。你希望我接下来详细展开哪个部分？
