#!/bin/bash
# Save Work Script - Run this before stopping your pod
# This ensures all your work is backed up

echo "🔄 Saving your work..."

# Create backup directory
BACKUP_DIR="/workspace/verl_project_backup_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$BACKUP_DIR"

# Copy all important files
echo "📦 Copying project files..."
cp -r /root/verl "$BACKUP_DIR/"

# Copy checkpoints if they exist
if [ -d "/root/verl/checkpoints" ]; then
    echo "💾 Copying model checkpoints..."
    cp -r /root/verl/checkpoints "$BACKUP_DIR/"
    echo "✅ Checkpoints backed up!"
else
    echo "ℹ️  No checkpoints found (checkpointing was disabled in training)"
fi

# Create a summary file
cat > "$BACKUP_DIR/RESUME_INSTRUCTIONS.md" << 'EOF'
# How to Resume Your Work

## Quick Start
```bash
# 1. Navigate to your work directory
cd /root/verl

# 2. Verify VERL installation
python -c "import verl; print('VERL is ready!')"

# 3. Check your training results
cat training_analysis_report.md

# 4. Run new training
bash quickstart_ppo_demo.sh
```

## What Was Installed
- VERL framework (verl package)
- PyTorch + CUDA
- Ray for distributed training
- All dependencies in requirements.txt

## Your Important Files
- quickstart_ppo_demo.sh - Your training script
- training_analysis_report.md - Analysis results
- verl_demo_training.log - Training logs
- test_verl_installation.py - Installation verification

## If You Need to Reinstall
Only if you terminated the pod and lost /root:

```bash
# Clone VERL
git clone https://github.com/volcengine/verl.git
cd verl

# Restore your files from this backup
cp -r /workspace/verl_project_backup_*/verl/* .

# Install VERL
pip install -e .
```

## Storage Location
This backup is in: $BACKUP_DIR
EOF

# Save Python environment info
pip freeze > "$BACKUP_DIR/requirements_frozen.txt"

# Save system info
cat > "$BACKUP_DIR/system_info.txt" << EOF
GPU: $(nvidia-smi --query-gpu=name --format=csv,noheader | head -1)
CUDA: $(nvcc --version | grep release | awk '{print $5}' | sed 's/,//')
Python: $(python --version)
PyTorch: $(python -c "import torch; print(torch.__version__)")
Date: $(date)
EOF

echo "✅ Backup complete: $BACKUP_DIR"
echo ""
echo "📊 Backup contents:"
du -sh "$BACKUP_DIR"
ls -lh "$BACKUP_DIR"

echo ""
echo "🎯 You can now safely STOP your pod!"
echo "   - Go to RunPod Dashboard"
echo "   - Click 'Stop' (NOT 'Terminate')"
echo "   - You'll only pay for storage (~$5-10/month)"
echo ""
echo "🚀 To resume tomorrow:"
echo "   1. Click 'Start' on your pod"
echo "   2. SSH in"
echo "   3. cd /root/verl"
echo "   4. Continue working!"

