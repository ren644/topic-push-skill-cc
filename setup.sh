#!/bin/bash

# 爆款选题推送系统 - 一键配置脚本
# by 金三 https://github.com/ren644

set -e

CONFIG_DIR="$HOME/.topic-push"
CONFIG_FILE="$CONFIG_DIR/config.json"
LOG_DIR="$CONFIG_DIR/logs"
RUN_FILE="$CONFIG_DIR/run.md"

echo ""
echo "🚀 爆款选题推送系统 - 配置向导"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# 创建目录
mkdir -p "$CONFIG_DIR" "$LOG_DIR"

# 1. 内容方向
echo "1. 你的内容方向是什么？"
echo "   （例如：AI工具 + ADHD + 个人成长）"
read -p "   > " CONTENT_DIRECTION
echo ""

# 2. 数据源
echo "2. 数据源选择："
echo "   A. 次幂数据（精准，需要付费账号 + Chrome 保持开启）"
echo "   B. 免费数据源（够用，零门槛）"
read -p "   请输入 A 或 B > " DATA_SOURCE_CHOICE
echo ""
if [[ "$DATA_SOURCE_CHOICE" == "A" || "$DATA_SOURCE_CHOICE" == "a" ]]; then
  DATA_SOURCE="cimidata"
  echo "   ✅ 请确认你已在 Chrome 里登录次幂数据（cimidata.com），回车继续"
  read -p "   > "
else
  DATA_SOURCE="free"
fi
echo ""

# 3. 推送渠道
echo "3. 推送渠道选择："
echo "   A. 飞书"
echo "   B. 微信（需已接入 Claude Code 的微信频道）"
read -p "   请输入 A 或 B > " CHANNEL_CHOICE
echo ""

FEISHU_APP_ID=""
FEISHU_APP_SECRET=""
FEISHU_CHAT_ID=""

if [[ "$CHANNEL_CHOICE" == "A" || "$CHANNEL_CHOICE" == "a" ]]; then
  CHANNEL="feishu"
  echo "   飞书配置："
  read -p "   AppID > " FEISHU_APP_ID
  read -p "   AppSecret > " FEISHU_APP_SECRET
  read -p "   目标群 chat_id（oc_开头）> " FEISHU_CHAT_ID
else
  CHANNEL="wechat"
fi
echo ""

# 4. 推送频率
echo "4. 推送频率（小时）？推荐 2-4 小时"
read -p "   > " INTERVAL_HOURS
echo ""

# 写入配置
cat > "$CONFIG_FILE" << EOF
{
  "content_direction": "$CONTENT_DIRECTION",
  "data_source": "$DATA_SOURCE",
  "channel": "$CHANNEL",
  "feishu_app_id": "$FEISHU_APP_ID",
  "feishu_app_secret": "$FEISHU_APP_SECRET",
  "feishu_chat_id": "$FEISHU_CHAT_ID",
  "interval_hours": $INTERVAL_HOURS
}
EOF

echo "✅ 配置已保存到 $CONFIG_FILE"
echo ""

# 生成 run.md
cat > "$RUN_FILE" << 'RUNEOF'
执行爆款选题推送任务。

读取配置文件 ~/.topic-push/config.json，按以下流程执行：

1. 获取数据
   - 如果 data_source = cimidata：
     使用 curl -s "http://localhost:3456/new?url=https://www.cimidata.com/articles/hit/1Y3Ka9jq" 打开页面，等待5秒，提取文章列表
   - 如果 data_source = free：
     搜索"近24小时 AI 领域热门公众号文章 阅读量过万 低粉账号"

2. 筛选3篇（优先：教程类、个人案例类、技巧类；与 content_direction 匹配度最高的优先）

3. 逐篇分析（为什么火3点、对用户的参考价值、1个具体选题建议）

4. 汇总3个今日选题建议

5. 推送
   - feishu：lark-cli im +messages-send --chat-id [feishu_chat_id] --text [内容] --as bot
   - wechat：通过当前微信频道回复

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

注意：如果次幂数据 Chrome 未就绪，自动切换免费数据源，不要跳过推送。
RUNEOF

echo "✅ 执行脚本已生成"
echo ""

# 写入 crontab
CLAUDE_PATH=$(which claude 2>/dev/null || echo "claude")
CRON_JOB="0 */$INTERVAL_HOURS * * * cd $HOME && $CLAUDE_PATH --print --dangerously-skip-permissions -p \"\$(cat $RUN_FILE)\" >> $LOG_DIR/push.log 2>&1"

(crontab -l 2>/dev/null | grep -v "topic-push"; echo "$CRON_JOB") | crontab -

echo "✅ 定时任务已写入 crontab，每 $INTERVAL_HOURS 小时自动运行一次"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🎉 配置完成！"
echo ""
echo "常用命令："
echo "  查看日志：tail -f $LOG_DIR/push.log"
echo "  手动触发：$CLAUDE_PATH --print --dangerously-skip-permissions -p \"\$(cat $RUN_FILE)\""
echo "  重新配置：rm $CONFIG_FILE && bash setup.sh"
echo "  查看 cron：crontab -l | grep topic-push"
echo ""
