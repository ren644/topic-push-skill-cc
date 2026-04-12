# 爆款选题推送系统（Claude Code 版）

> 每隔几小时，自动帮你盯着低粉爆文榜，推送3条分析好的选题建议到飞书或微信。
>
> by [金三](https://github.com/ren644) · AI工具 + ADHD + 个人成长

---

## 一键安装

```bash
git clone https://github.com/ren644/topic-push-skill-cc
cd topic-push-skill-cc
bash setup.sh
```

运行后按提示填入配置，脚本自动写入 crontab，**5分钟配置完，之后完全自动运行**。

---

## 它能做什么

- 自动抓取 AI 领域低粉爆文数据
- 分析每篇为什么火、对你有什么参考价值
- 给出具体选题建议
- 定时推送到你的飞书群或微信

---

## 数据源

| 数据源 | 费用 | 精准度 | 要求 |
|--------|------|--------|------|
| 次幂数据 | 付费 | ⭐⭐⭐⭐⭐ | 账号 + Chrome 保持开启 |
| 免费数据源 | 免费 | ⭐⭐⭐ | 无 |

次幂数据 Chrome 未开启时自动降级为免费数据源，不会漏推。

---

## 推送渠道

| 渠道 | 要求 |
|------|------|
| 飞书 | 飞书应用 AppID + AppSecret + 目标群 chat_id |
| 微信 | 已接入 Claude Code 微信频道 |

---

## 常用命令

```bash
# 手动触发一次推送
claude --print --dangerously-skip-permissions -p "$(cat ~/.topic-push/run.md)"

# 查看推送日志
tail -f ~/.topic-push/logs/push.log

# 查看 crontab
crontab -l | grep topic-push

# 重新配置
rm ~/.topic-push/config.json && bash setup.sh
```

---

## 注意事项

- 需要已安装 Claude Code（`npm install -g @anthropic-ai/claude-code`）
- 飞书渠道需要安装 lark-cli（`npm install -g lark-cli`）
- macOS 如果 crontab 不触发，在"系统偏好设置 → 安全性 → 完全磁盘访问"里给终端授权

---

## License

MIT · 随便用，随便改，标个出处就行。
