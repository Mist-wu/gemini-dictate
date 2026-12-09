<div align="center">

# gemini-dictate

**按一下说话，再按一下结束。**

macOS 上的语音输入小工具：边说边把文字打到光标处，说完自动去掉“嗯”“然后”这类口癖、修正口误。

[![macOS](https://img.shields.io/badge/macOS-only-000000?logo=apple&logoColor=white)](https://www.apple.com/macos/)
[![Python](https://img.shields.io/badge/Python-3.12-3776AB?logo=python&logoColor=white)](https://www.python.org/)
[![Gemini](https://img.shields.io/badge/Gemini-3.5%20Transcribe%20Live-4285F4?logo=googlegemini&logoColor=white)](https://ai.google.dev/gemini-api/docs/live-api/live-transcribe)
[![License](https://img.shields.io/badge/license-MIT-22c55e)](LICENSE)

</div>

---

## 亮点

- 边说边出字：用 Gemini 实时转录，说话时文字就出现在光标处；结束后约 0.5 秒换成整理好的版本。
- 自动整理：去掉语气词，“三点，不对，四点”只留“四点”，加好标点。
- 词库：专有名词写进 `vocab.txt`，发音相近时按词库写法输出。
- 哪里都能用：任何能打字的地方都行，中文输入法开着也不影响。
- 开机自启：装好后在后台常驻，没有 Dock 图标。

## 快速开始

### 准备

- macOS、[uv](https://docs.astral.sh/uv/)、Xcode 命令行工具（`xcode-select --install`）
- [Gemini API key](https://aistudio.google.com/apikey)，写进 `~/.zshenv`：

```bash
echo 'export GEMINI_API_KEY=你的key' >> ~/.zshenv
```

### 1. 安装

```bash
git clone https://github.com/Mist-wu/gemini-dictate.git && cd gemini-dictate
./install.sh
```

脚本会装好依赖、生成 `GeminiDictate.app`，并注册为开机自启。

### 2. 授权

打开「系统设置 → 隐私与安全性」，在 **辅助功能** 和 **输入监控** 里加入仓库目录下的 `GeminiDictate.app` 并打开，然后重启服务：

```bash
launchctl kickstart -k gui/$(id -u)/com.wu.gemini-dictate
```

第一次录音时会弹出麦克风授权，点「允许」。

### 3. 使用

| 操作 | 效果 |
| --- | --- |
| 按一下 `Option+Shift` | 开始录音，屏幕底部显示「🔴 正在录音」 |
| 再按一下 `Option+Shift` | 结束，约 0.5 秒后换成整理好的文字 |
| 录音中按 `Esc` | 取消，擦掉已出现的文字 |

录音中自己打了字，就不再改屏幕上的字，整理好的结果放进剪贴板。

## 配置

环境变量写在 `~/.zshenv`，改完重启服务：

| 变量 | 默认 | 说明 |
| --- | --- | --- |
| `GEMINI_API_KEY` | | 必填 |
| `DICTATE_HOTKEY` | `alt+shift` | 快捷键，可用 `alt` `shift` `ctrl` `cmd`，用 `+` 连接 |
| `DICTATE_LANGS` | `zh-CN` | 识别语言，逗号分隔 |
| `DICTATE_LIVE_TYPING` | `1` | `0` 表示说话时不上屏，只输出最终结果 |

词库 `vocab.txt` 一行一个词，或写成 `听错的写法 -> 正确写法`，改完立即生效。它在第一次安装时从 `vocab.example.txt` 复制出来，只留在本地，不会被提交。

## 常用命令

```bash
launchctl kickstart -k gui/$(id -u)/com.wu.gemini-dictate   # 重启
tail -f ~/Library/Logs/gemini-dictate.log                    # 看日志
.venv/bin/python dictate.py --file a.wav                     # 用 16kHz 单声道 WAV 测试转录
```

卸载：

```bash
launchctl bootout gui/$(id -u)/com.wu.gemini-dictate && rm ~/Library/LaunchAgents/com.wu.gemini-dictate.plist
```

## 注意

- 录音会发给 Google 转写；国内需要 VPN 能连上 Google。
- 文字靠剪贴板粘贴上屏，结束后恢复原剪贴板（只恢复文字）。
- 单次录音最长 9.5 分钟。
- `history.jsonl` 存着你说过的话，只在本地，已被 `.gitignore` 排除。
- 重新运行 `install.sh` 会重新编译 App，可能需要重新授权。

## License

[MIT](LICENSE)
