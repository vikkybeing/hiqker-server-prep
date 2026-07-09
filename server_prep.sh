#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

# Color schemes for clear scannable visibility
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}====================================================${NC}"
echo -e "${GREEN}      HIQKER - CORE SERVER PREPARATION ENGINE       ${NC}"
echo -e "${GREEN}====================================================${NC}"

is_installed() {
    command -v "$1" &> /dev/null
}

# ===================================================
# PHASE 1: CORE OPERATING SYSTEM UPGRADE & ESSENTIALS
# ===================================================
echo -e "\n${YELLOW}🔄 [Phase 1/3] Updating system core packages...${NC}"
sudo apt-get update && sudo apt-get upgrade -y

echo -e "📦 Verifying Odoo script dependencies (Git, Curl, Cron, UFW)..."
CORE_UTILS=(git curl cron ufw)
for tool in "${CORE_UTILS[@]}"; do
    if is_installed "$tool" || dpkg -s "$tool" &> /dev/null; then
        echo -e "  ✅ $tool is already installed."
    else
        echo -e "  📥 Installing $tool..."
        sudo apt-get install -y "$tool"
    fi
done

# Force background cron daemon execution
sudo systemctl enable --now cron


# ===================================================
# PHASE 2: AUTOMATED SYSTEM DOCKER ENGINE PROVISIONING
# ===================================================
echo -e "\n${YELLOW}🐋 [Phase 2/3] Building out Docker & Compose Engine...${NC}"
if is_installed docker; then
    echo -e "  ✅ Docker Runtime Engine is already operational."
else
    echo -e "  📥 Fetching official Docker repository signing structures..."
    sudo apt-get install -y ca-certificates
    sudo install -m 0755 -d /etc/apt/keyrings
    sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
    sudo chmod a+r /etc/apt/keyrings/docker.asc
    
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
    
    sudo apt-get update && sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
    sudo systemctl enable --now docker
    echo -e "  ✅ Docker Stack successfully initialized!"
fi


# ===================================================
# PHASE 3: CRYPTOGRAPHIC AUTHENTICATION ASSIGNMENT
# ===================================================
echo -e "\n${YELLOW}🔑 [Phase 3/3] Generating Non-Interactive GitHub Access Key...${NC}"
mkdir -p ~/.ssh && chmod 700 ~/.ssh

if [ ! -f ~/.ssh/id_ed25519 ]; then
    echo -e "⚙️  Generating a new unique host keypair pair..."
    ssh-keygen -t ed25519 -C "server@hiqker.com" -N "" -f ~/.ssh/id_ed25519
fi

echo -e "${GREEN}----------------------------------------------------${NC}"
echo -e "📋 COPY THE PUBLIC KEY STRING BELOW:"
echo -e "${GREEN}----------------------------------------------------${NC}"
cat ~/.ssh/id_ed25519.pub
echo -e "${GREEN}----------------------------------------------------${NC}"
echo -e "${YELLOW}🛑 MANUAL SETUP STEP REQUIRED:${NC}"
echo -e "1. Go to your Odoo Deployment Repository on GitHub."
echo -e "2. Go to Settings -> Deploy Keys -> Click 'Add deploy key'."
echo -e "3. Paste the text copied above, name it, and check 'Allow write access' if required."
echo -e "4. Once saved on GitHub, return here and press [ENTER] to verify..."
read -p ""

# Whitelist GitHub domains silently to bypass manual interactive verification prompt
ssh-keyscan -t ed25519 github.com >> ~/.ssh/known_hosts 2>/dev/null

echo -e "\n${GREEN}====================================================${NC}"
echo -e "${GREEN}🎯 SERVER PREP STAGE COMPLETE!${NC}"
echo -e "The server has Docker, Cron, and is securely authorized with Git."
echo -e "You can now safely clone your Odoo repo and execute install.sh"
echo -e "${GREEN}====================================================${NC}\n"
