#!/usr/bin/env bash

# Exit immediately if any command fails
set -e

echo "=================================================="
echo "    🐭 MouseOS Advanced Environment Deployer 🐭   "
echo "      Target: w3356jchooks-cloud/mouseos-assets   "
echo "=================================================="
echo ""

# Define paths
WORKSPACE="$HOME/MouseOS_Workspace"
TARGET_DIR="$HOME/tur/tur/mouseos"
SHORTCUT_DIR="$HOME/.termux/shortcuts"

# 1. Ensure system dependencies and Termux permissions are set
echo "[*] Phase 1: Provisioning system packages & storage access..."

# Request Android storage permissions if not already granted
if [ ! -d "$HOME/storage" ]; then
    echo "[*] Setting up Termux storage link..."
    termux-setup-storage
fi

# Update Termux package records cleanly
pkg update -y

# Core Dependencies Array
dependencies=(python nodejs git curl wget)
for pkg in "${dependencies[@]}"; do
    if ! command -v "$pkg" &> /dev/null; then
        echo "[*] Installing missing core dependency: $pkg..."
        pkg install "$pkg" -y
    else
        echo "✅ $pkg is ready."
    fi
done

# Create core system directory paths
mkdir -p "$TARGET_DIR"

# 2. Download latest production bundle from GitHub
echo ""
echo "[*] Phase 2: Fetching production release bundle..."
rm -rf "$WORKSPACE"
git clone --depth 1 https://github.com/w3356jchooks-cloud/mouseos-assets.git "$WORKSPACE"

# 3. Component Extraction and Target Filtering
echo ""
echo "[*] Phase 3: Extracting deployment components..."

if [ ! -f "$WORKSPACE/main.py" ]; then
    echo "❌ ERROR: System payload validation failed (missing main.py)."
    exit 1
fi

# Securely copy core execution files
cp "$WORKSPACE/main.py" "$TARGET_DIR"/
cp "$WORKSPACE/app.py" "$TARGET_DIR"/
cp "$WORKSPACE/installed_apps.json" "$TARGET_DIR"/

# Securely copy asset modules (like openclaw)
if [ -d "$WORKSPACE/openclaw" ]; then
    echo "[*] Extracting openclaw asset sub-module..."
    rm -rf "$TARGET_DIR/openclaw"
    cp -r "$WORKSPACE/openclaw" "$TARGET_DIR"/
fi

# 4. Workspace Automation (Bash Shortcuts & Startup Rules)
echo ""
echo "[*] Phase 4: Injecting workspace environment shortcuts..."

# Create a permanent alias shortcut so typing 'mouseos' anywhere boots the app
BASHRC="$HOME/.bashrc"
touch "$BASHRC"
if ! grep -q "alias mouseos=" "$BASHRC"; then
    echo "alias mouseos='python $TARGET_DIR/main.py'" >> "$BASHRC"
    echo "[*] Global 'mouseos' command shortcut added to profile."
fi

# Create a quick execution launcher script inside the main folder
cat << 'EOF' > "$TARGET_DIR/start.sh"
#!/usr/bin/env bash
cd "$(dirname "$0")"
python main.py
EOF
chmod +x "$TARGET_DIR/start.sh"

# 5. Final Workspace Cleanup
echo ""
echo "[*] Phase 5: Purging temporary build cache..."
rm -rf "$WORKSPACE"

echo ""
echo "=================================================="
echo " 🎉 MouseOS Environment Engine Deployment Complete! "
echo "     Type 'source ~/.bashrc' or restart Termux.   "
echo "     Run the app immediately by typing: mouseos  "
echo "=================================================="
echo ""

