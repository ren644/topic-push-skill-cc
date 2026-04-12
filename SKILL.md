# 爆款选题推送系统 Skill（Claude Code 版）

> 作者：金三（@AI金三）
> 适用：Claude Code
> 触发方式：用户说「帮我配置爆款选题推送」或「开始选题推送配置」

---

## 这是什么

一个运行在 Claude Code 里的自动选题推送系统。配置一次，之后每隔几小时自动抓取低粉爆文数据、分析选题价值，推送到你的飞书或微信。

**你每天需要做的事：看推送，选一个，开始写。**

---

## 安装

```bash
git clone https://github.com/ren644/topic-push-skill-cc
cd topic-push-skill-cc
bash setup.sh
```

运行 `setup.sh` 后，脚本会引导你完成所有配置，并自动写入 crontab。

---

## Claude Code 执行流程

当用户触发本 Skill 时，按以下步骤执行：

### Step 1：首次配置检测

检查 `~/.topic-push/config.json` 是否存在：
- 存在 → 跳到 Step 4 直接执行推送
- 不存在 → 进入 Step 2 配置引导

### Step 2：交互式配置引导

依次询问用户：

```
欢迎配置爆款选题推送系统。我来帮你一步步设置好。

1. 你的内容方向是什么？（比如：AI工具 + ADHD + 个人成长）
   > 

2. 数据源选择：
   A. 次幂数据（精准，需要付费账号）
   B. 免费数据源（够用，零门槛）
   请输入 A 或 B：
   > 

3. 推送渠道选择：
   A. 飞书
   B. 微信（需已接入 Claude Code 的微信频道）
   请输入 A 或 B：
   > 

（如果选飞书）
4. 飞书 AppID：
   > 
5. 飞书 AppSecret：
   > 
6. 目标群 chat_id（oc_开头）：
   > 

（如果选次幂数据）
7. 请确认你已在 Chrome 里登录次幂数据，并保持 Chrome 开着。（回车确认）

8. 推送频率（小时）？推荐 2-4 小时：
   > 
```

### Step 3：写入配置并设置 crontab

将用户配置写入 `~/.topic-push/config.json`：

```json
{
  "content_direction": "用户填写的内容方向",
  "data_source": "cimidata | free",
  "channel": "feishu | wechat",
  "feishu_app_id": "xxx",
  "feishu_app_secret": "xxx",
  "feishu_chat_id": "xxx",
  "interval_hours": 3
}
```

然后自动写入 crontab：

```bash
# 读取用户配置的小时数
INTERVAL=$(python3 -c "import json; c=json.load(open('$HOME/.topic-push/config.json')); print(c['interval_hours'])")
CLAUDE_PATH=$(which claude)
SKILL_PATH="$HOME/.topic-push/run.md"

# 写入 crontab
(crontab -l 2>/dev/null; echo "0 */$INTERVAL * * * cd $HOME && $CLAUDE_PATH --print --dangerously-skip-permissions -p \"$(cat $SKILL_PATH)\" >> $HOME/.topic-push/logs/push.log 2>&1") | crontab -

echo "✅ 定时任务已设置，每 $INTERVAL 小时自动推送一次。"
```

同时生成 `~/.topic-push/run.md`（每次 cron 触发时执行的 prompt）：

```
执行爆款选题推送任务：

读取配置文件 ~/.topic-push/config.json，按以下流程执行：

1. 获取数据
   - 如果 data_source = cimidata：
     使用 curl -s "http://localhost:3456/new?url=https://www.cimidata.com/articles/hit/1Y3Ka9jq" 打开页面
     等待5秒，提取文章列表（标题、公众号、阅读、转发、热度）
   - 如果 data_source = free：
     搜索"近24小时 AI 领域热门公众号文章 阅读量过万 低粉账号"

2. 筛选3篇
   - 优先：教程类、个人案例类、技巧类
   - 排除：营销号、机构媒体
   - 与 content_direction 字段描述的方向匹配度最高的优先

3. 逐篇分析
   - 为什么火（3点）
   - 对用户（content_direction）的参考价值
   - 1个具体选题建议

4. 汇总3个今日选题建议

5. 推送
   - 如果 channel = feishu：
     使用 lark-cli im +messages-send --chat-id [feishu_chat_id] --text [内容] --as bot
   - 如果 channel = wechat：
     通过当前微信频道回复

6. 去重：每次推送内容尽量不与上次完全重复

推送格式：
📊 爆文选题参谋（当前日期时间）
━━━━━━━━━━━━━━━━━━
🔥 当前爆文关键词：xxx、xxx、xxx
━━━━━━━━━━━━━━━━━━
【爆文1】标题
来源：xxx | 阅读：xxx | 转发：xxx
为什么火：① xxx ② xxx ③ xxx
选题建议：xxx
━━━━━━━━━━━━━━━━━━
【爆文2】...
【爆文3】...
━━━━━━━━━━━━━━━━━━
📋 今日3个选题建议：
1. xxx
2. xxx
3. xxx
━━━━━━━━━━━━━━━━━━
数据来源：次幂数据 / 免费数据源
分析：Claude Code for [content_direction]

注意：如果次幂数据 Chrome 未就绪，自动切换到免费数据源，不要跳过推送。
```

### Step 4：执行推送

按上面 run.md 的逻辑执行一次完整推送。

---

## 目录结构

```
~/.topic-push/
├── config.json        # 用户配置
├── run.md             # cron 触发的 prompt
└── logs/
    └── push.log       # 运行日志
```

---

## 常用命令

```bash
# 查看当前配置
cat ~/.topic-push/config.json

# 查看 crontab 是否生效
crontab -l | grep topic-push

# 查看推送日志
tail -f ~/.topic-push/logs/push.log

# 手动触发一次推送
claude --print --dangerously-skip-permissions -p "$(cat ~/.topic-push/run.md)"

# 重新配置
rm ~/.topic-push/config.json && bash setup.sh
```

---

## 注意事项

- **次幂数据用户**：Chrome 必须保持开着，关闭时自动切换到免费数据源
- **飞书用户**：需要先安装 lark-cli（`npm install -g lark-cli`）
- **微信用户**：需要已在微信里接入 Claude Code 的 channel
- macOS 用户如果 crontab 不生效，检查"完全磁盘访问"权限是否已给终端

---

*by 金三 · AI工具 + ADHD + 个人成长*
*GitHub: https://github.com/ren644*
