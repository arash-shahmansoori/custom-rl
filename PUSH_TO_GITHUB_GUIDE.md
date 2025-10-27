# 🚀 Push Your VERL Work to GitHub

## Step-by-Step Guide

### Step 1: Configure Git (One-time setup)

Run these commands (replace with your information):

```bash
cd /root/verl

# Set your name and email
git config --global user.name "Your Name"
git config --global user.email "your-email@example.com"

# Verify it's set
git config user.name
git config user.email
```

---

### Step 2: Create a New Branch for Your Work

```bash
cd /root/verl

# Create and switch to a new branch for your custom work
git checkout -b my-verl-training

# Verify you're on the new branch
git branch
```

---

### Step 3: Add Your Custom Files

```bash
cd /root/verl

# Add your training scripts
git add quickstart_ppo_demo.sh
git add quickstart_ppo_with_checkpoints.sh
git add quickstart_ppo_training*.sh

# Add your documentation
git add INSTALLATION_SUMMARY.md
git add MODEL_WEIGHTS_GUIDE.md
git add RUNPOD_MANAGEMENT_GUIDE.md
git add QUICK_REFERENCE.txt
git add training_analysis_report.md

# Add your utility scripts
git add save_work.sh
git add test_verl_installation.py

# Add training logs (optional - can be large)
git add *.log

# Check what will be committed
git status
```

---

### Step 4: Commit Your Changes

```bash
cd /root/verl

# Create a commit with all your work
git commit -m "Add custom VERL training setup and documentation

- Added PPO training scripts for GSM8K
- Added comprehensive guides for RunPod management
- Added model checkpointing guide
- Added training analysis and results
- Added installation verification tests
- Added backup scripts for pod management"

# Verify commit was created
git log -1
```

---

### Step 5: Create a GitHub Repository

**Option A: Fork the VERL Repository (Recommended)**

1. Go to: https://github.com/volcengine/verl
2. Click **"Fork"** button (top right)
3. This creates: `https://github.com/YOUR_USERNAME/verl`
4. Copy your fork's URL

**Option B: Create a New Repository**

1. Go to: https://github.com/new
2. Repository name: `verl-training` (or your choice)
3. Description: "My VERL RL training setup and experiments"
4. Choose: Public or Private
5. **DO NOT** initialize with README (we already have code)
6. Click **"Create repository"**
7. Copy the repository URL shown

---

### Step 6: Connect to Your GitHub Repository

**If you FORKED the VERL repo:**

```bash
cd /root/verl

# Your fork is automatically set as origin
# Check current remote
git remote -v

# If it still points to original VERL, update it to your fork:
git remote set-url origin https://github.com/YOUR_USERNAME/verl.git

# Verify
git remote -v
```

**If you CREATED a NEW repo:**

```bash
cd /root/verl

# Add your new repository as a remote
git remote add myrepo https://github.com/YOUR_USERNAME/verl-training.git

# Verify
git remote -v
```

---

### Step 7: Push to GitHub

**If you forked VERL:**

```bash
cd /root/verl

# Push your branch to your fork
git push origin my-verl-training

# Or if you want to make it your main branch:
git push origin my-verl-training:main
```

**If you created a new repo:**

```bash
cd /root/verl

# Push to your new repo
git push myrepo my-verl-training:main
```

---

### Step 8: Set Up Authentication

GitHub requires authentication. You have two options:

#### Option A: Personal Access Token (Recommended)

1. Go to: https://github.com/settings/tokens
2. Click **"Generate new token"** → **"Generate new token (classic)"**
3. Name: "RunPod VERL Training"
4. Expiration: 90 days (or your choice)
5. Select scopes: ✅ **repo** (full control)
6. Click **"Generate token"**
7. **COPY THE TOKEN** (you won't see it again!)

When pushing, use token as password:
```bash
git push origin my-verl-training
# Username: your_github_username
# Password: paste_your_token_here
```

#### Option B: SSH Keys (More Secure, One-time Setup)

```bash
# Generate SSH key
ssh-keygen -t ed25519 -C "your-email@example.com"
# Press Enter for all prompts (use defaults)

# Display your public key
cat ~/.ssh/id_ed25519.pub

# Copy the output
```

1. Go to: https://github.com/settings/keys
2. Click **"New SSH key"**
3. Title: "RunPod H200"
4. Paste your public key
5. Click **"Add SSH key"**

Then use SSH URL for remote:
```bash
# Change remote URL to SSH
git remote set-url origin git@github.com:YOUR_USERNAME/verl.git

# Push (no password needed)
git push origin my-verl-training
```

---

## 🎯 Quick Command Summary

Here's the complete workflow in one go:

```bash
cd /root/verl

# 1. Configure git (replace with your info)
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"

# 2. Create a new branch
git checkout -b my-verl-training

# 3. Add your files
git add quickstart_ppo_*.sh
git add *.md
git add *.txt
git add save_work.sh
git add test_verl_installation.py
git add *.log  # Optional - logs can be large

# 4. Commit
git commit -m "Add custom VERL training setup and documentation"

# 5. Add your GitHub repo as remote (replace with your URL)
git remote set-url origin https://github.com/YOUR_USERNAME/verl.git
# OR for new repo:
# git remote add myrepo https://github.com/YOUR_USERNAME/verl-training.git

# 6. Push to GitHub
git push origin my-verl-training
# OR for new repo:
# git push myrepo my-verl-training:main

# Enter your GitHub username and personal access token when prompted
```

---

## 📝 What Files Will Be Pushed?

Your custom additions:
- ✅ `quickstart_ppo_demo.sh` - Your training script
- ✅ `quickstart_ppo_with_checkpoints.sh` - Training with checkpoints
- ✅ `quickstart_ppo_training*.sh` - Other training variations
- ✅ `MODEL_WEIGHTS_GUIDE.md` - Checkpointing guide
- ✅ `RUNPOD_MANAGEMENT_GUIDE.md` - RunPod cost management
- ✅ `QUICK_REFERENCE.txt` - Quick reference card
- ✅ `training_analysis_report.md` - Your training results
- ✅ `INSTALLATION_SUMMARY.md` - Installation notes
- ✅ `save_work.sh` - Backup script
- ✅ `test_verl_installation.py` - Verification script
- ✅ `*.log` - Training logs (optional)

Files NOT pushed (ignored by git):
- ❌ `checkpoints/` - Model weights (too large for GitHub)
- ❌ `__pycache__/` - Python cache
- ❌ `.venv/` - Virtual environments
- ❌ Large binary files

---

## 🔒 Security Best Practices

### 1. Don't Commit Secrets

Before committing, check you're not including:
- ❌ API keys
- ❌ Passwords
- ❌ SSH private keys
- ❌ Access tokens

```bash
# Search for potential secrets
grep -r "api_key\|password\|token\|secret" *.sh *.py *.md
```

### 2. Use .gitignore

Already configured in VERL repository. Verify:
```bash
cat .gitignore
```

### 3. Private vs Public Repository

**Use PRIVATE if:**
- Your training data is proprietary
- Your model architecture is confidential
- You're using API keys in configs

**Use PUBLIC if:**
- Sharing knowledge with community
- Open source contribution
- Building portfolio

---

## 📊 Managing Large Files

GitHub has limits:
- Max file size: 100 MB
- Repository size warning: 1 GB
- Repository size limit: ~5 GB

### If Your Logs Are Too Large:

```bash
# Check log file sizes
ls -lh *.log

# Option 1: Don't commit logs
git reset *.log

# Option 2: Compress logs before committing
gzip verl_demo_training.log
git add verl_demo_training.log.gz

# Option 3: Use Git LFS for large files
git lfs install
git lfs track "*.log"
git add .gitattributes
```

### For Model Checkpoints:

**DON'T push checkpoints to GitHub!** They're too large.

Instead:
- Use HuggingFace Hub for models
- Use Git LFS for large files
- Use cloud storage (S3, GCS)

```bash
# Upload to HuggingFace Hub instead
pip install huggingface_hub
huggingface-cli login

# Then push model
python -c "
from huggingface_hub import HfApi
api = HfApi()
api.upload_folder(
    folder_path='checkpoints/verl_examples/gsm8k/global_step_100',
    repo_id='YOUR_USERNAME/verl-trained-model',
    repo_type='model'
)
"
```

---

## 🔄 Keeping Your Fork Updated

If you forked VERL, keep it synced with upstream:

```bash
cd /root/verl

# Add original VERL as upstream
git remote add upstream https://github.com/volcengine/verl.git

# Fetch updates from original VERL
git fetch upstream

# Switch to main branch
git checkout main

# Merge updates from upstream
git merge upstream/main

# Push updates to your fork
git push origin main

# Switch back to your work
git checkout my-verl-training
```

---

## ✅ Verification Checklist

After pushing, verify on GitHub:

- [ ] Navigate to your repository on GitHub
- [ ] Check all your files are there
- [ ] Click through a few files to verify content
- [ ] Check README displays correctly
- [ ] Verify no sensitive information is exposed
- [ ] Test cloning the repo to verify it works:
  ```bash
  git clone https://github.com/YOUR_USERNAME/verl.git test-clone
  cd test-clone
  ls -la
  ```

---

## 🆘 Troubleshooting

### Problem: "Permission denied"
**Solution:** Use personal access token or set up SSH keys (see Step 8)

### Problem: "remote: Repository not found"
**Solution:** Check your repository URL:
```bash
git remote -v
git remote set-url origin https://github.com/YOUR_USERNAME/verl.git
```

### Problem: "rejected - non-fast-forward"
**Solution:** Force push (only for your own branches):
```bash
git push origin my-verl-training --force
```

### Problem: "file too large"
**Solution:** Remove large files:
```bash
git rm --cached large_file.log
git commit --amend
```

### Problem: "Everything up-to-date" but files not showing
**Solution:** You might not have committed:
```bash
git status  # Check if files are committed
git log  # Check if commit exists
```

---

## 📚 Next Steps After Pushing

1. **Share your work**: Send repository link to colleagues
2. **Create README**: Add a nice README with training results
3. **Add badges**: Training status, model performance, etc.
4. **GitHub Actions**: Automate testing or training
5. **GitHub Pages**: Host documentation

---

## 💡 Pro Tips

### 1. Create a Good README

```markdown
# My VERL Training Project

## Overview
PPO training for GSM8K math reasoning using Qwen2.5-0.5B

## Results
- Final Score: 54.7% accuracy
- Training Steps: 116
- Training Time: ~1 hour on H200

## Quick Start
\`\`\`bash
bash quickstart_ppo_with_checkpoints.sh
\`\`\`

## Documentation
- [RunPod Management](RUNPOD_MANAGEMENT_GUIDE.md)
- [Model Weights](MODEL_WEIGHTS_GUIDE.md)
- [Training Analysis](training_analysis_report.md)
```

### 2. Use GitHub Issues for TODOs

### 3. Tag Important Milestones
```bash
git tag -a v1.0 -m "First successful training run"
git push origin v1.0
```

---

*Last Updated: 2025-10-27*
*Guide for pushing VERL training work to GitHub*

