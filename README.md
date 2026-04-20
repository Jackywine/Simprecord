# Simprecord

低帧率、面向产品演示和工作记录的 macOS 屏幕录制工具。  
A low-fps macOS screen recorder for product demos and work logs.

Simprecord 的目标不是做传统 60fps 录屏，而是把产品操作、设计流程、调试过程这类内容用更轻的文件体积记录下来。  
Simprecord is built for capturing workflows, product walkthroughs, and process logs without the weight of full-motion 60fps recordings.

## 项目状态 | Status

- 平台：macOS 13+
- 技术栈：Swift 5.9, SwiftUI, ScreenCaptureKit, AVFoundation, CoreImage
- 当前版本：`0.1.0`

- Platform: macOS 13+
- Stack: Swift 5.9, SwiftUI, ScreenCaptureKit, AVFoundation, CoreImage
- Current version: `0.1.0`

## 功能 | Features

- 低帧率录制，适合 1 / 2 / 5 fps，也支持 1-30 fps 自定义
- 多显示器选择
- Retina 画质导出
- 可选系统音频录制
- 摄像头画中画悬浮窗，可设置位置、镜像、尺寸、圆角
- 导出播放速度控制
- 首秒开场静帧模式，可从首秒中选择预览帧
- 录制中的浮动控制窗，支持暂停、继续、停止
- 自定义输出目录

- Low-fps recording optimized for 1 / 2 / 5 fps, with custom 1-30 fps support
- Multi-display selection
- Retina-quality export
- Optional system audio capture
- Picture-in-picture camera overlay with position, mirroring, size, and corner-radius controls
- Adjustable export playback speed
- First-second intro hold mode with selectable preview frame
- Floating recording controls for pause, resume, and stop
- Custom output directory

## 适用场景 | Use Cases

- 产品演示
- 设计过程记录
- 编程 / Debug 工作流录制
- AI 工作流回放
- 低体积过程归档

- Product walkthroughs
- Design process capture
- Coding and debugging session logs
- AI workflow replays
- Lightweight process archives

## 权限说明 | Permissions

首次使用时，Simprecord 可能会请求以下权限：

- 屏幕录制权限：录制桌面内容必需
- 摄像头权限：仅在启用摄像头悬浮窗时需要

On first launch, Simprecord may request:

- Screen Recording permission: required for display capture
- Camera permission: only required when camera overlay is enabled

## 运行环境 | Requirements

- macOS 13 或更高版本
- Xcode Command Line Tools 或完整 Xcode
- Apple Silicon Mac 更适合当前打包脚本

- macOS 13 or later
- Xcode Command Line Tools or full Xcode
- Apple Silicon Mac is the intended environment for the current packaging scripts

## 本地开发 | Local Development

进入项目目录后执行：

```bash
cd /Users/jackywine/Documents/Simprecord
swift build
swift run
```

Build and run locally:

```bash
cd /Users/jackywine/Documents/Simprecord
swift build
swift run
```

## 打包 | Packaging

项目内置了几个本地脚本：

The repo includes a few local packaging scripts:

### 构建 `.app` | Build the `.app`

```bash
./Scripts/package-app.sh
```

输出路径：`.build/Simprecord.app`  
Output: `.build/Simprecord.app`

### 构建 `.dmg` | Build the `.dmg`

```bash
./Scripts/package-dmg.sh
```

输出路径：`.build/Simprecord.dmg`  
Output: `.build/Simprecord.dmg`

### 安装到 `/Applications` | Install to `/Applications`

```bash
./Scripts/install-app.sh
```

## 代码结构 | Project Structure

```text
Simprecord/
├── Package.swift
├── README.md
├── Scripts/
│   ├── install-app.sh
│   ├── package-app.sh
│   ├── package-dmg.sh
│   └── setup-signing.sh
└── Sources/
    └── Simprecord/
        └── main.swift
```

## 使用方式 | How to Use

1. 启动应用
2. 选择帧率、显示器和输出目录
3. 按需开启系统音频和摄像头悬浮窗
4. 点击开始录制
5. 通过浮动控制窗暂停、继续或停止
6. 录制完成后在 Finder 中查看导出文件

1. Launch the app
2. Choose frame rate, display, and output folder
3. Enable system audio and camera overlay if needed
4. Start recording
5. Use the floating controls to pause, resume, or stop
6. Open the exported file in Finder after recording finishes

## 稳定性说明 | Stability Notes

当前版本已经针对录制写帧链路做过一轮稳定性修复，包括：

- 更安全的 pixel buffer 创建与复制策略
- 写帧前更严格的 writer/input 状态检查
- 录制线程内的 `autoreleasepool` 控制
- 追加失败时的日志诊断

The current version includes a first round of stability hardening for the recording pipeline:

- safer pixel-buffer allocation and copying
- stricter writer/input readiness checks before appending
- `autoreleasepool` usage on the sample-processing path
- diagnostic logging for append failures

## 已知限制 | Known Limitations

- 当前代码主要集中在单文件 `main.swift` 中，后续适合继续模块化
- 自动化测试尚未补齐
- GitHub CLI (`gh`) 相关发布流程尚未集成到仓库脚本

- The current app logic is still concentrated in a single `main.swift` file and is a good candidate for future modularization
- Automated tests are not in place yet
- GitHub CLI (`gh`) based release flow is not integrated into repo scripts yet

## 许可证 | License

当前仓库尚未附带许可证文件。  
No license file is included yet.
