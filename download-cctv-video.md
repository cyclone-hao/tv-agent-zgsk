# CCTV 视频下载方法

## 方法一：使用 yt-dlp（推荐）

### 1. 安装 yt-dlp

**使用 winget（Windows 10/11）：**
```powershell
winget install yt-dlp.yt-dlp
```

**使用 scoop：**
```powershell
scoop install yt-dlp
```

**手动下载：**
1. 访问 https://github.com/yt-dlp/yt-dlp/releases/latest
2. 下载 `yt-dlp.exe`
3. 将其放在 `C:\Windows` 或添加到 PATH

### 2. 下载视频

打开命令行，运行：

```bash
# 下载最高画质版本
yt-dlp -f "best" "https://tv.cctv.com/2026/04/19/VIDEGvedud7V8qMLWbX1DQi6260419.shtml?srcfrom=baidualading&event2=bdtg_pc_hkafjzpq"

# 指定下载目录
yt-dlp -f "best" -o "CCTV-Video-%(title)s.%(ext)s" "https://tv.cctv.com/2026/04/19/VIDEGvedud7V8qMLWbX1DQi6260419.shtml?srcfrom=baidualading&event2=bdtg_pc_hkafjzpq"

# 下载并合并字幕（如果有）
yt-dlp -f "best" --write-sub --sub-lang zh "URL"
```

## 方法二：使用 N_m3u8DL-RE（适合下载 HLS/m3u8 流）

### 安装：
```powershell
winget install nilaoda.N_m3u8DL-RE
```

### 使用：
1. 在浏览器中打开视频页面
2. 按 F12 打开开发者工具
3. 切换到 Network 标签
4. 筛选 `.m3u8`
5. 复制 m3u8  URL
6. 运行：
```bash
N_m3u8DL-RE "m3u8_url" --save-dir downloads --save-name CCTV-Video
```

## 方法三：使用 IDM（Internet Download Manager）

1. 安装 IDM
2. 在浏览器中播放视频
3. IDM 会自动弹出下载提示
4. 选择最高画质下载

## 常用 yt-dlp 参数

| 参数 | 说明 |
|------|------|
| `-f best` | 下载最佳画质 |
| `-f best[height<=1080]` | 下载不超过 1080p 的最佳画质 |
| `-o "%(title)s.%(ext)s"` | 输出文件名格式 |
| `--write-sub` | 下载字幕 |
| `--embed-sub` | 将字幕嵌入视频 |
| `--format-sort res:1080` | 优先下载 1080p |
| `-x --audio-format mp3` | 仅提取音频 |
