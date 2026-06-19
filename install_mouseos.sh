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

# Subscribe to the X11 repository if not already done
if [ ! -f "$PREFIX/etc/apt/sources.list.d/x11.list" ]; then
    echo "[*] Enabling Termux X11 repository..."
    pkg install x11-repo -y
fi

# Core Dependencies Array (Now including XFCE4 and X11 graphics)
dependencies=(
    python 
    nodejs 
    git 
    curl 
    wget 
    xfce4 
    xfce4-goodies 
    termux-x11-ximages 
    virglrenderer-android
)

for pkg in "${dependencies[@]}"; do
    if ! command -v "$pkg" &> /dev/null && ! pkg list-installed "$pkg" &> /dev/null; then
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

# Create an upgraded quick execution launcher script that handles X11 display linkage
cat << 'EOF' > "$TARGET_DIR/start.sh"
#!/usr/bin/env bash
cd "$(dirname "$0")"
# Export standard display configurations for X11/XFCE
export DISPLAY=:1
export PULSE_SERVER=127.0.0.1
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

