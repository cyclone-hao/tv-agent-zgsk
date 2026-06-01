# CCTV 视频下载脚本
# 使用方法：.\download-cctv.ps1

$guid = "b7ddd374bf724e4aab0ae7b49e10afe1"
$outputDir = "F:\1MyDify\downloads"

# 创建输出目录
if (!(Test-Path $outputDir)) {
    New-Item -ItemType Directory -Path $outputDir | Out-Null
}

Write-Host "=== CCTV 视频下载工具 ===" -ForegroundColor Cyan
Write-Host "视频 GUID: $guid" -ForegroundColor Yellow

# CCTV 视频 API 端点
$apiUrls = @(
    "https://vdn.app.cctv.com/api/getHttpVideoInfo.do?pid=$guid",
    "https://vdn.cctv.com/api/getHttpVideoInfo.do?pid=$guid",
    "https://api.cctv.com/play/video?guid=$guid",
    "http://vdn.apps.cctv.com/api/getHttpVideoInfo.do?pid=$guid"
)

# 尝试获取视频信息
$videoInfo = $null
foreach ($apiUrl in $apiUrls) {
    Write-Host "尝试 API: $apiUrl" -ForegroundColor Gray
    try {
        $response = Invoke-RestMethod -Uri $apiUrl -Method Get -TimeoutSec 30 -ErrorAction SilentlyContinue
        if ($response -and $response.video) {
            $videoInfo = $response
            Write-Host "✓ 成功获取视频信息!" -ForegroundColor Green
            break
        }
    } catch {
        Write-Host "✗ 失败: $($_.Exception.Message)" -ForegroundColor Red
    }
}

if ($videoInfo) {
    Write-Host "`n视频信息:" -ForegroundColor Cyan
    Write-Host "  标题：$($videoInfo.title)" -ForegroundColor White
    Write-Host "  时长：$($videoInfo.duration)" -ForegroundColor White

    # 获取不同清晰度的流地址
    $streams = $videoInfo.video | Select-Object chaplist, lowchap, hightchap | ConvertTo-Json -Depth 3
    Write-Host $streams

    # 下载最高画质
    $downloadUrl = $videoInfo.video.hightchap -or $videoInfo.video.chaplist[-1].url

    Write-Host "`n开始下载..." -ForegroundColor Green
    $outputFile = Join-Path $outputDir "CCTV_$($videoInfo.title -replace '[\\/:*?""<>|]', '_').mp4"

    Invoke-WebRequest -Uri $downloadUrl -OutFile $outputFile -UseBasicParsing

    Write-Host "`n✓ 下载完成！" -ForegroundColor Green
    Write-Host "保存位置：$outputFile" -ForegroundColor Yellow
} else {
    Write-Host "`n✗ 无法获取视频信息" -ForegroundColor Red
    Write-Host "`n请尝试以下方法:" -ForegroundColor Yellow
    Write-Host "1. 安装 yt-dlp: winget install yt-dlp.yt-dlp" -ForegroundColor White
    Write-Host "2. 运行：yt-dlp -f best `"$url`"" -ForegroundColor White
}

Write-Host "`n按任意键退出..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
