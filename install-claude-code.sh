#!/bin/bash
# ============================================
# Claude Code 一鍵安裝腳本 for Android Termux
# 使用方式：bash install-claude-code.sh
# ============================================

set -e

echo ""
echo "╔══════════════════════════════════════╗"
echo "║   Claude Code 安裝腳本 for Android   ║"
echo "╚══════════════════════════════════════╝"
echo ""

# ── 第一步：更新 Termux 套件 ──────────────────
echo "📦 [1/5] 更新 Termux 套件..."
pkg update -y && pkg upgrade -y

# ── 第二步：安裝必要工具 ──────────────────────
echo ""
echo "🔧 [2/5] 安裝 proot-distro、nodejs-lts、git..."
pkg install -y proot-distro nodejs-lts git

# ── 第三步：安裝 Alpine Linux ─────────────────
echo ""
echo "🐧 [3/5] 安裝 Alpine Linux 環境（約 4MB）..."
if proot-distro list | grep -q "alpine.*installed"; then
    echo "   Alpine 已安裝，跳過。"
else
    proot-distro install alpine
fi

# ── 第四步：在 Alpine 內安裝 Claude Code ──────
echo ""
echo "🤖 [4/5] 在 Alpine 內安裝 Claude Code..."
proot-distro login alpine -- sh -c "
    apk add --no-cache nodejs npm git &&
    npm install -g @anthropic-ai/claude-code
"

# ── 第五步：建立 claude 啟動捷徑 ──────────────
echo ""
echo "⚡ [5/5] 建立 claude 啟動捷徑..."

cat > "$PREFIX/bin/claude" << 'EOF'
#!/bin/bash
# 修復 Alpine 內的 DNS
proot-distro login alpine -- sh -c "
    echo 'nameserver 8.8.8.8' > /etc/resolv.conf 2>/dev/null || true
    claude \"\$@\"
"
EOF

chmod +x "$PREFIX/bin/claude"

# ── 完成 ──────────────────────────────────────
echo ""
echo "╔══════════════════════════════════════╗"
echo "║         ✅ 安裝完成！                ║"
echo "║                                      ║"
echo "║  直接輸入以下指令啟動 Claude Code：  ║"
echo "║                                      ║"
echo "║              claude                  ║"
echo "║                                      ║"
echo "╚══════════════════════════════════════╝"
echo ""
