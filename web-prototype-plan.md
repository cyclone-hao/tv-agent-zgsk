# 电视智能体 Web 原型 - 实现方案

**目标**：在浏览器中快速模拟电视智能体的完整交互流程
**时间**：1-2 天可完成 MVP
**技术栈**：React + Vite + Web Speech API + Kimi API

---

## 一、项目结构

```
tv-agent-web/
├── src/
│   ├── components/
│   │   ├── Home.tsx           # 首页（6 入口导航）
│   │   ├── NavigationBar.tsx  # 底部导航栏
│   │   ├── ContentCards.tsx   # 右侧内容卡片区
│   │   ├── VoiceOverlay.tsx   # 语音输入弹窗
│   │   └── SubPages/          # 各功能子页面
│   │       ├── XiaoGuang.tsx  # 小广智能体
│   │       ├── TVLive.tsx     # 看电视
│   │       ├── FAST.tsx       # FAST 频道
│   │       ├── Album.tsx      # 相册
│   │       ├── HomeMonitor.tsx # 看家
│   │       └── Entertainment.tsx # 娱乐
│   ├── services/
│   │   ├── speechService.ts   # 语音识别服务
│   │   ├── aiService.ts       # 大模型 API 服务
│   │   └── navigationService.ts # 导航模拟服务
│   ├── store/
│   │   └── useStore.ts        # Zustand 状态管理
│   ├── hooks/
│   │   ├── useKeyboard.ts     # 键盘导航 Hook
│   │   └── useVoice.ts        # 语音交互 Hook
│   ├── App.tsx
│   └── main.tsx
├── package.json
└── vite.config.ts
```

---

## 二、核心组件实现

### 2.1 首页布局 (Home.tsx)

```tsx
import { useState, useEffect } from 'react'
import NavigationBar from './NavigationBar'
import ContentCards from './ContentCards'
import VoiceOverlay from './VoiceOverlay'
import { useStore } from '../store/useStore'
import { useKeyboard } from '../hooks/useKeyboard'
import { useVoice } from '../hooks/useVoice'

const ENTRANCES = [
  { id: 'xiaoguang', name: '小广智能体', icon: '🤖' },
  { id: 'tv', name: '看电视', icon: '📺' },
  { id: 'fast', name: 'FAST 频道', icon: '📡' },
  { id: 'album', name: '相册', icon: '📷' },
  { id: 'home', name: '看家', icon: '🏠' },
  { id: 'entertainment', name: '娱乐', icon: '🎮' },
]

export default function Home() {
  const { 
    focusedIndex, 
    setFocusedIndex, 
    currentPage,
    setCurrentPage 
  } = useStore()

  const { isListening, startListening, voiceResult } = useVoice()
  const [displayVoiceText, setDisplayVoiceText] = useState('')

  // 键盘导航
  useKeyboard({
    onLeft: () => setFocusedIndex(Math.max(0, focusedIndex - 1)),
    onRight: () => setFocusedIndex(Math.min(5, focusedIndex + 1)),
    onEnter: () => handleEnter(),
    onVoice: () => startListening(),
  })

  // 语音输入后处理
  useEffect(() => {
    if (voiceResult) {
      handleVoiceCommand(voiceResult)
    }
  }, [voiceResult])

  const handleEnter = () => {
    const selected = ENTRANCES[focusedIndex]
    setCurrentPage(selected.id)
  }

  const handleVoiceCommand = async (text: string) => {
    // 调用大模型解析意图
    const intent = await aiService.parseIntent(text)
    executeIntent(intent)
  }

  const executeIntent = (intent: Intent) => {
    switch (intent.action) {
      case 'navigate':
        setCurrentPage(intent.target)
        break
      case 'search':
        // 搜索影片
        break
      case 'play':
        // 播放内容
        break
    }
  }

  return (
    <div 
      className="home-container"
      style={{
        width: '1920px',
        height: '1080px',
        backgroundColor: '#0D1117',
        backgroundImage: 'linear-gradient(180deg, #1A237E 0%, #0D1117 100%)',
      }}
    >
      {/* 顶部状态栏 */}
      <div className="top-bar">
        <div className="logo">[Logo] 你的品牌</div>
        <div className="status">
          🔔 📶 🔋 {new Date().toLocaleTimeString('zh-CN', {hour: '2-digit', minute:'2-digit'})}
        </div>
      </div>

      {/* 主内容区 */}
      <div className="main-content">
        {/* 左侧标题 */}
        <div className="left-section">
          <h1 className="main-title">看电视</h1>
          <p className="subtitle">家庭视听新享受</p>
        </div>

        {/* 右侧内容卡片 */}
        <ContentCards focusedEntrance={ENTRANCES[focusedIndex]} />
      </div>

      {/* 底部导航栏 */}
      <NavigationBar 
        entrances={ENTRANCES}
        focusedIndex={focusedIndex}
        onFocusChange={setFocusedIndex}
        onEnter={handleEnter}
      />

      {/* 语音输入弹窗 */}
      {isListening && (
        <VoiceOverlay 
          text={displayVoiceText}
          isListening={isListening}
        />
      )}
    </div>
  )
}
```

---

### 2.2 底部导航栏 (NavigationBar.tsx)

```tsx
interface NavigationBarProps {
  entrances: Array<{ id: string; name: string; icon: string }>
  focusedIndex: number
  onFocusChange: (index: number) => void
  onEnter: () => void
}

export default function NavigationBar({
  entrances,
  focusedIndex,
  onFocusChange,
  onEnter,
}: NavigationBarProps) {
  return (
    <div className="navigation-bar">
      {entrances.map((entrance, index) => (
        <div
          key={entrance.id}
          className={`nav-item ${index === focusedIndex ? 'focused' : ''}`}
          onClick={() => onFocusChange(index)}
          onDoubleClick={onEnter}
          style={{
            width: '144px',
            height: '108px',
            margin: '0 12px',
            border: index === focusedIndex 
              ? '4px solid #1E88E5' 
              : '2px solid #424242',
            borderRadius: '16px',
            backgroundColor: index === focusedIndex
              ? 'linear-gradient(135deg, #1565C0 0%, #1E88E5 100%)'
              : 'rgba(255, 255, 255, 0.1)',
            transform: index === focusedIndex ? 'scale(1.1)' : 'scale(1)',
            transition: 'all 0.2s ease-out',
            display: 'flex',
            flexDirection: 'column',
            alignItems: 'center',
            justifyContent: 'center',
            cursor: 'pointer',
          }}
        >
          <span style={{ fontSize: '48px', marginBottom: '8px' }}>
            {entrance.icon}
          </span>
          <span 
            style={{ 
              fontSize: '18px', 
              color: index === focusedIndex ? '#FFFFFF' : '#B0B0B0',
              fontWeight: index === focusedIndex ? 'bold' : 'normal',
            }}
          >
            {entrance.name}
          </span>
        </div>
      ))}
    </div>
  )
}
```

---

### 2.3 语音服务 (speechService.ts)

```ts
export class SpeechService {
  private recognition: SpeechRecognition | null = null
  private onResultCallback: (text: string) => void = () => {}
  private onErrorCallback: (error: string) => void = () => {}
  private onStartCallback: () => void = () => {}
  private onEndCallback: () => void = () => {}

  constructor() {
    if ('webkitSpeechRecognition' in window || 'SpeechRecognition' in window) {
      const SpeechRecognition = (window as any).SpeechRecognition || (window as any).webkitSpeechRecognition
      this.recognition = new SpeechRecognition()
      this.recognition.continuous = false
      this.recognition.interimResults = true
      this.recognition.lang = 'zh-CN'

      this.recognition.onresult = (event: SpeechRecognitionEvent) => {
        let final = ''
        for (let i = event.resultIndex; i < event.results.length; i++) {
          final += event.results[i][0].transcript
        }
        this.onResultCallback(final)
      }

      this.recognition.onerror = (event: SpeechRecognitionErrorEvent) => {
        this.onErrorCallback(event.error)
      }

      this.recognition.onstart = () => this.onStartCallback()
      this.recognition.onend = () => this.onEndCallback()
    }
  }

  start() {
    if (this.recognition) {
      this.recognition.start()
    } else {
      alert('浏览器不支持语音识别，请使用 Chrome 浏览器')
    }
  }

  stop() {
    if (this.recognition) {
      this.recognition.stop()
    }
  }

  onResult(callback: (text: string) => void) {
    this.onResultCallback = callback
  }

  onError(callback: (error: string) => void) {
    this.onErrorCallback = callback
  }

  onStart(callback: () => void) {
    this.onStartCallback = callback
  }

  onEnd(callback: () => void) {
    this.onEndCallback = callback
  }
}
```

---

### 2.4 大模型 API 服务 (aiService.ts)

```ts
// 使用 Kimi API（月之暗面）
const KIMI_API_KEY = 'your_kimi_api_key'
const KIMI_API_URL = 'https://api.moonshot.cn/v1/chat/completions'

export interface Intent {
  action: 'navigate' | 'search' | 'play' | 'control' | 'qa'
  target?: string
  query?: string
  params?: Record<string, any>
}

export class AIService {
  async parseIntent(text: string): Promise<Intent> {
    const response = await fetch(KIMI_API_URL, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${KIMI_API_KEY}`,
      },
      body: JSON.stringify({
        model: 'moonshot-v1-8k',
        messages: [
          {
            role: 'system',
            content: `你是一个电视智能体意图识别助手。请将用户的语音指令解析为结构化意图。

支持的意图类型：
1. navigate - 导航到某个页面，target 参数：xiaoguang/tv/fast/album/home/entertainment
2. search - 搜索内容，query 参数：搜索关键词
3. play - 播放内容，query 参数：影片/频道名称
4. control - 播放控制，params 参数：{action: 'pause'/'resume'/'volume_up'/'volume_down'}
5. qa - 问答，query 参数：用户问题

示例：
用户："打开小广" → {"action": "navigate", "target": "xiaoguang"}
用户："我想看周星驰的电影" → {"action": "search", "query": "周星驰 电影"}
用户："切换到 CCTV5" → {"action": "play", "query": "CCTV5"}
用户："声音大一点" → {"action": "control", "params": {"action": "volume_up"}}
用户："今天天气怎么样" → {"action": "qa", "query": "今天天气"}

请只返回 JSON 格式的意图对象，不要有其他内容。`
          },
          {
            role: 'user',
            content: text
          }
        ],
        temperature: 0.1,
      }),
    })

    const data = await response.json()
    const intentText = data.choices[0].message.content
    
    try {
      return JSON.parse(intentText)
    } catch (e) {
      // 如果解析失败，返回默认意图
      return { action: 'qa', query: text }
    }
  }

  async chat(text: string, context?: any[]): Promise<string> {
    const response = await fetch(KIMI_API_URL, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${KIMI_API_KEY}`,
      },
      body: JSON.stringify({
        model: 'moonshot-v1-8k',
        messages: [
          {
            role: 'system',
            content: '你是小广，一个电视智能体助手。请用简洁友好的语气回复用户。'
          },
          ...context,
          { role: 'user', content: text }
        ],
        temperature: 0.7,
      }),
    })

    const data = await response.json()
    return data.choices[0].message.content
  }
}

export const aiService = new AIService()
```

---

### 2.5 键盘导航 Hook (useKeyboard.ts)

```tsx
import { useEffect } from 'react'

interface UseKeyboardProps {
  onLeft: () => void
  onRight: () => void
  onUp?: () => void
  onDown?: () => void
  onEnter: () => void
  onBack?: () => void
  onVoice: () => void
}

export function useKeyboard({
  onLeft,
  onRight,
  onUp,
  onDown,
  onEnter,
  onBack,
  onVoice,
}: UseKeyboardProps) {
  useEffect(() => {
    const handleKeyDown = (e: KeyboardEvent) => {
      switch (e.key) {
        case 'ArrowLeft':
          e.preventDefault()
          onLeft()
          break
        case 'ArrowRight':
          e.preventDefault()
          onRight()
          break
        case 'ArrowUp':
          if (onUp) {
            e.preventDefault()
            onUp()
          }
          break
        case 'ArrowDown':
          if (onDown) {
            e.preventDefault()
            onDown()
          }
          break
        case 'Enter':
        case ' ':
          e.preventDefault()
          onEnter()
          break
        case 'Escape':
        case 'Backspace':
          if (onBack) {
            e.preventDefault()
            onBack()
          }
          break
        case 'v':
        case 'V':
          // 按 V 键模拟语音输入
          if (e.ctrlKey || e.metaKey) {
            e.preventDefault()
            onVoice()
          }
          break
      }
    }

    window.addEventListener('keydown', handleKeyDown)
    return () => window.removeEventListener('keydown', handleKeyDown)
  }, [onLeft, onRight, onUp, onDown, onEnter, onBack, onVoice])
}
```

---

### 2.6 语音输入弹窗 (VoiceOverlay.tsx)

```tsx
export default function VoiceOverlay({ 
  text, 
  isListening 
}: { 
  text: string
  isListening: boolean
}) {
  return (
    <div 
      style={{
        position: 'fixed',
        top: '50%',
        left: '50%',
        transform: 'translate(-50%, -50%)',
        backgroundColor: 'rgba(0, 0, 0, 0.8)',
        borderRadius: '24px',
        padding: '48px 96px',
        zIndex: 9999,
        display: 'flex',
        flexDirection: 'column',
        alignItems: 'center',
      }}
    >
      {/* 麦克风动画 */}
      <div style={{ marginBottom: '32px' }}>
        {isListening ? (
          <div className="mic-animation">
            <div className="mic-icon">🎤</div>
            <div className="wave-animation">
              {[1, 2, 3, 4, 5].map(i => (
                <div 
                  key={i} 
                  className="wave-bar"
                  style={{
                    width: '8px',
                    height: `${20 + Math.random() * 30}px`,
                    backgroundColor: '#1E88E5',
                    margin: '0 4px',
                    borderRadius: '4px',
                    animation: `wave 0.5s ease-in-out infinite ${i * 0.1}s`,
                  }}
                />
              ))}
            </div>
          </div>
        ) : (
          <div>✅</div>
        )}
      </div>

      {/* 文字提示 */}
      <div style={{ color: '#FFFFFF', fontSize: '32px', textAlign: 'center' }}>
        {isListening ? '请说话...' : text || '识别完成'}
      </div>

      {/* 识别结果（如果有） */}
      {text && !isListening && (
        <div style={{ 
          color: '#B0B0B0', 
          fontSize: '24px', 
          marginTop: '16px',
          maxWidth: '600px',
        }}>
          "{text}"
        </div>
      )}

      <style>{`
        @keyframes wave {
          0%, 100% { transform: scaleY(0.5); }
          50% { transform: scaleY(1.5); }
        }
      `}</style>
    </div>
  )
}
```

---

## 三、状态管理 (useStore.ts)

```ts
import { create } from 'zustand'

interface AppState {
  // 导航状态
  focusedIndex: number
  currentPage: string
  pageHistory: string[]
  
  // 语音状态
  isListening: boolean
  voiceResult: string | null
  
  // 设置
  showDebugPanel: boolean

  // Actions
  setFocusedIndex: (index: number) => void
  setCurrentPage: (page: string) => void
  goBack: () => void
  setIsListening: (listening: boolean) => void
  setVoiceResult: (text: string | null) => void
  toggleDebugPanel: () => void
}

export const useStore = create<AppState>((set) => ({
  // 初始状态
  focusedIndex: 1, // 默认聚焦「看电视」
  currentPage: 'home',
  pageHistory: [],
  isListening: false,
  voiceResult: null,
  showDebugPanel: false,

  // Actions
  setFocusedIndex: (index) => set({ focusedIndex: index }),
  
  setCurrentPage: (page) => set((state) => ({
    pageHistory: [...state.pageHistory, state.currentPage],
    currentPage: page,
    focusedIndex: 0, // 进入新页面后重置焦点
  })),

  goBack: () => set((state) => {
    const newHistory = [...state.pageHistory]
    const previousPage = newHistory.pop() || 'home'
    return {
      currentPage: previousPage,
      pageHistory: newHistory,
    }
  }),

  setIsListening: (listening) => set({ isListening: listening }),
  
  setVoiceResult: (text) => set({ voiceResult: text }),

  toggleDebugPanel: () => set((state) => ({ 
    showDebugPanel: !state.showDebugPanel 
  })),
}))
```

---

## 四、快速开始

### 4.1 创建项目

```bash
# 创建 Vite + React + TypeScript 项目
npm create vite@latest tv-agent-web -- --template react-ts
cd tv-agent-web

# 安装依赖
npm install

# 安装额外依赖
npm install zustand
```

### 4.2 运行项目

```bash
# 启动开发服务器
npm run dev

# 访问 http://localhost:5173
```

### 4.3 环境变量

创建 `.env.local`：

```env
VITE_KIMI_API_KEY=your_kimi_api_key_here
```

---

## 五、键盘操作说明

| 按键 | 功能 | 模拟遥控器 |
|------|------|-----------|
| ← → | 左右导航 | 方向键 |
| ↑ ↓ | 上下导航 | 方向键 |
| Enter/Space | 确认 | OK 键 |
| Backspace/Esc | 返回 | 返回键 |
| Ctrl+V / Cmd+V | 语音输入 | 🎤 语音键 |

---

## 六、语音交互流程

```
1. 用户按 Ctrl+V
   ↓
2. 显示语音输入弹窗，开始录音
   ↓
3. Web Speech API 识别语音 → 文字
   ↓
4. 用户说完，自动停止录音
   ↓
5. 发送文字到 Kimi API 解析意图
   ↓
6. 根据意图执行操作（跳转/搜索/播放）
   ↓
7. 显示操作结果
```

---

## 七、后续扩展

### 7.1 可接入的大模型

| 模型 | API | 特点 |
|------|-----|------|
| Kimi | 月之暗面 | 中文理解好 |
| 通义千问 | 阿里云 | 多模态能力强 |
| 文心一言 | 百度 | 免费额度多 |
| DeepSeek | 深度求索 | 开源可自部署 |

### 7.2 可添加的功能

- [ ] 调试面板（显示当前状态、意图解析结果）
- [ ] 页面切换动画
- [ ] 音效反馈（聚焦/确认时播放）
- [ ] 真人大模型对话（多轮上下文）
- [ ] 影片搜索对接真实 API（豆瓣/TMDB）
- [ ] 模拟直播视频流（用 HLS.js 播放测试视频）

---

## 八、预计开发时间

| 任务 | 工时 |
|------|------|
| 项目搭建 + 基础框架 | 2 小时 |
| 首页布局（6 入口导航） | 2 小时 |
| 右侧内容卡片组件 | 2 小时 |
| 键盘导航 Hook | 1 小时 |
| 语音服务集成 | 2 小时 |
| 大模型 API 对接 | 2 小时 |
| 语音输入弹窗 | 1 小时 |
| 调试和优化 | 2 小时 |
| **合计** | **14 小时** (~2 天) |

---

**下一步**：是否需要我开始创建这个 Web 原型项目的代码？
