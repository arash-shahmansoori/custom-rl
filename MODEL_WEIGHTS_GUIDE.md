# 🔍 Model Weights & Checkpointing Guide

## ⚠️ IMPORTANT: Your Current Training Did NOT Save Model Weights

### Why No Weights Were Saved?

In your training script (`quickstart_ppo_demo.sh`), line 37:
```bash
trainer.save_freq=-1 \
```

**`save_freq=-1` means "DISABLE CHECKPOINTING"**

So your model trained for 116 steps but **NO WEIGHTS WERE SAVED**. 😱

This is common for quick demos/testing, but for real training you want to save checkpoints!

---

## 📍 Where Would Checkpoints Be Saved? (If Enabled)

Based on your training configuration:
- **Project Name**: `verl_examples`
- **Experiment Name**: `gsm8k`

### Default Checkpoint Location:
```
checkpoints/verl_examples/gsm8k/
├── global_step_10/
│   ├── actor/                    ← Your trained policy model
│   │   ├── huggingface/         ← HuggingFace format (config + tokenizer)
│   │   ├── fsdp_config.json     ← FSDP configuration
│   │   ├── model_world_size_1_rank_0.pt
│   │   ├── optim_world_size_1_rank_0.pt
│   │   └── extra_state_world_size_1_rank_0.pt
│   ├── critic/                   ← Your value function model
│   │   ├── huggingface/
│   │   ├── fsdp_config.json
│   │   ├── model_world_size_1_rank_0.pt
│   │   ├── optim_world_size_1_rank_0.pt
│   │   └── extra_state_world_size_1_rank_0.pt
│   └── data.pt                   ← Dataloader state
├── global_step_20/
├── global_step_30/
└── latest_checkpointed_iteration.txt
```

---

## 🚀 How to Enable Checkpointing for Future Training

### Option 1: Quick Fix - Edit Your Script

Open `quickstart_ppo_demo.sh` and change line 37:

```bash
# OLD (disables checkpointing):
trainer.save_freq=-1 \

# NEW (save every 10 steps):
trainer.save_freq=10 \
```

**Save Frequency Options:**
- `save_freq=10` → Save checkpoint every 10 training steps
- `save_freq=20` → Save every 20 steps
- `save_freq=1` → Save every step (lots of disk space!)
- `save_freq=-1` → Disable checkpointing (current setting)

### Option 2: Control Number of Checkpoints to Keep

Add this line to your training script to limit disk usage:

```bash
trainer.save_freq=10 \
trainer.max_actor_ckpt_to_keep=3 \      # Keep only last 3 actor checkpoints
trainer.max_critic_ckpt_to_keep=3 \     # Keep only last 3 critic checkpoints
```

This automatically deletes older checkpoints, keeping only the most recent ones.

---

## 📦 Modified Training Script with Checkpointing

Here's your training script with checkpointing enabled:

```bash
#!/bin/bash
# PPO Demo - With Checkpointing Enabled

set -x

# Activate conda environment
export PATH="$HOME/miniconda3/bin:$PATH"
eval "$($HOME/miniconda3/bin/conda shell.bash hook)"
conda activate verl

# Run PPO training WITH checkpoint saving
PYTHONUNBUFFERED=1 python3 -m verl.trainer.main_ppo \
    data.train_files=$HOME/data/gsm8k/train.parquet \
    data.val_files=$HOME/data/gsm8k/test.parquet \
    data.train_batch_size=64 \
    data.val_batch_size=64 \
    data.max_prompt_length=512 \
    data.max_response_length=256 \
    actor_rollout_ref.model.path=Qwen/Qwen2.5-0.5B-Instruct \
    actor_rollout_ref.actor.optim.lr=1e-6 \
    actor_rollout_ref.actor.ppo_mini_batch_size=32 \
    actor_rollout_ref.actor.ppo_micro_batch_size_per_gpu=2 \
    actor_rollout_ref.rollout.name=vllm \
    actor_rollout_ref.rollout.log_prob_micro_batch_size_per_gpu=4 \
    actor_rollout_ref.rollout.tensor_model_parallel_size=1 \
    actor_rollout_ref.rollout.gpu_memory_utilization=0.3 \
    actor_rollout_ref.ref.log_prob_micro_batch_size_per_gpu=2 \
    critic.optim.lr=1e-5 \
    critic.model.path=Qwen/Qwen2.5-0.5B-Instruct \
    critic.ppo_micro_batch_size_per_gpu=2 \
    algorithm.kl_ctrl.kl_coef=0.001 \
    trainer.logger=console \
    trainer.val_before_train=False \
    trainer.n_gpus_per_node=1 \
    trainer.nnodes=1 \
    trainer.save_freq=20 \                      # ✅ Save every 20 steps
    trainer.max_actor_ckpt_to_keep=3 \          # ✅ Keep only 3 actor checkpoints
    trainer.max_critic_ckpt_to_keep=3 \         # ✅ Keep only 3 critic checkpoints
    trainer.test_freq=-1 \
    trainer.total_epochs=1 2>&1 | tee verl_training_with_checkpoints.log
```

**Save this as:** `quickstart_ppo_with_checkpoints.sh`

---

## 🔄 Converting Checkpoints to HuggingFace Format

After training with checkpoints enabled, you'll have sharded FSDP checkpoints. To use them with HuggingFace, you need to merge them:

### Step 1: Train with Checkpointing (see above)

### Step 2: Merge the Final Checkpoint

```bash
# Merge the actor model (policy) from step 100
python -m verl.model_merger merge \
    --backend fsdp \
    --local_dir checkpoints/verl_examples/gsm8k/global_step_100/actor \
    --target_dir merged_models/my_trained_actor

# Merge the critic model (value function) if needed
python -m verl.model_merger merge \
    --backend fsdp \
    --local_dir checkpoints/verl_examples/gsm8k/global_step_100/critic \
    --target_dir merged_models/my_trained_critic
```

### Step 3: Use Your Merged Model

```python
from transformers import AutoModelForCausalLM, AutoTokenizer

# Load your trained model!
model = AutoModelForCausalLM.from_pretrained("merged_models/my_trained_actor")
tokenizer = AutoTokenizer.from_pretrained("merged_models/my_trained_actor")

# Generate with your RL-trained model
prompt = "What is 25 * 4?"
inputs = tokenizer(prompt, return_tensors="pt")
outputs = model.generate(**inputs, max_length=100)
print(tokenizer.decode(outputs[0]))
```

---

## 📊 Checkpoint Disk Space Estimation

### Your Model: Qwen2.5-0.5B

**Approximate sizes per checkpoint:**
- Actor (policy model): ~1-2 GB
- Critic (value model): ~1-2 GB
- Optimizer states: ~2-4 GB
- **Total per checkpoint**: ~5-8 GB

**Example scenarios:**

| Save Frequency | Total Steps | Checkpoints Saved | Disk Space |
|----------------|-------------|-------------------|------------|
| Every 10 steps | 100 | 10 checkpoints | ~50-80 GB |
| Every 20 steps | 100 | 5 checkpoints | ~25-40 GB |
| Every 20 steps + keep_last=3 | 100 | 3 checkpoints | ~15-24 GB |

**Recommendation:** Use `save_freq=20` and `max_ckpt_to_keep=3` for a good balance.

---

## 🎯 Quick Start: Enable Checkpointing Now

### Create New Training Script with Checkpointing

I'll create a new script for you:

```bash
cd /root/verl
cp quickstart_ppo_demo.sh quickstart_ppo_with_checkpoints.sh

# Edit line 37 to enable checkpointing
sed -i 's/trainer.save_freq=-1/trainer.save_freq=20/' quickstart_ppo_with_checkpoints.sh

# Add checkpoint retention policy after save_freq line
sed -i '/trainer.save_freq=20/a\    trainer.max_actor_ckpt_to_keep=3 \\' quickstart_ppo_with_checkpoints.sh
sed -i '/trainer.max_actor_ckpt_to_keep=3/a\    trainer.max_critic_ckpt_to_keep=3 \\' quickstart_ppo_with_checkpoints.sh

# Run the new script
bash quickstart_ppo_with_checkpoints.sh
```

---

## 🔍 How to Check if Checkpoints are Being Saved

During training, watch for these log messages:

```
Saving checkpoint to: checkpoints/verl_examples/gsm8k/global_step_20
Saved dataloader state to: checkpoints/verl_examples/gsm8k/global_step_20/data.pt
Updated checkpoint tracker: checkpoints/verl_examples/gsm8k/latest_checkpointed_iteration.txt
```

And verify:
```bash
# Check if checkpoints directory was created
ls -lh checkpoints/verl_examples/gsm8k/

# See checkpoint structure
tree checkpoints/verl_examples/gsm8k/global_step_20/
```

---

## 🔄 Resuming Training from Checkpoint

If your training is interrupted, VERL can automatically resume:

```bash
# Run the same training script - it will auto-resume!
bash quickstart_ppo_with_checkpoints.sh

# It will print:
# "Found existing checkpoint at step X, resuming training..."
```

Or manually specify a checkpoint:

```bash
python3 -m verl.trainer.main_ppo \
    trainer.resume_from_path=checkpoints/verl_examples/gsm8k/global_step_50 \
    ... [other args]
```

---

## ⚠️ Important Notes

### 1. **Checkpoint ≠ Final Model**
- Checkpoints include: model weights + optimizer states + training metadata
- They're larger than just the model weights
- Use `model_merger` to extract clean HuggingFace models

### 2. **FSDP Sharded Checkpoints**
- Your model uses FSDP (Fully Sharded Data Parallel)
- Checkpoints are sharded across GPUs for efficiency
- You MUST use `model_merger` to get a usable model

### 3. **Disk Space Management**
- Always set `max_actor_ckpt_to_keep` and `max_critic_ckpt_to_keep`
- Without limits, you'll run out of disk space quickly
- Old checkpoints are automatically deleted

### 4. **Cloud Storage Backup** (Optional)
- You can configure HDFS/S3 backup with `trainer.default_hdfs_dir`
- Useful for expensive long-running training

---

## 💾 Adding Checkpointing to RunPod Backup

Update your save script to include checkpoints:

```bash
# Edit save_work.sh to include checkpoint directory
nano /root/verl/save_work.sh

# Add this line after copying verl directory:
cp -r /root/verl/checkpoints "$BACKUP_DIR/" 2>/dev/null || echo "No checkpoints found"
```

---

## 📚 Summary

| Aspect | Current Status | Recommended Action |
|--------|----------------|-------------------|
| **Weights Saved?** | ❌ No (save_freq=-1) | Enable checkpointing |
| **Checkpoint Location** | `checkpoints/verl_examples/gsm8k/` | Will be created when enabled |
| **Save Frequency** | Disabled | Set to 20 steps |
| **Retention Policy** | N/A | Keep last 3 checkpoints |
| **Disk Space** | 0 GB (no checkpoints) | ~15-24 GB with retention |
| **Model Format** | N/A | Use model_merger after training |

---

## 🎯 Action Items for Your Next Training Run

### [ ] 1. Enable Checkpointing
```bash
# Edit quickstart_ppo_demo.sh line 37:
trainer.save_freq=20 \
trainer.max_actor_ckpt_to_keep=3 \
trainer.max_critic_ckpt_to_keep=3 \
```

### [ ] 2. Run Training with Checkpoints
```bash
bash quickstart_ppo_demo.sh  # with modified script
```

### [ ] 3. Wait for Training to Complete
Watch for "Saving checkpoint to:" messages in logs

### [ ] 4. Merge Final Checkpoint
```bash
python -m verl.model_merger merge \
    --backend fsdp \
    --local_dir checkpoints/verl_examples/gsm8k/global_step_100/actor \
    --target_dir my_final_model
```

### [ ] 5. Use Your Trained Model!
```python
from transformers import AutoModelForCausalLM
model = AutoModelForCausalLM.from_pretrained("my_final_model")
```

---

## ❓ FAQ

**Q: Why wasn't checkpointing enabled by default?**  
A: Your script was designed as a quick demo/test. For real training, always enable it!

**Q: Can I still get my trained model weights from the completed training?**  
A: No, unfortunately. With `save_freq=-1`, weights were never saved to disk. You'll need to retrain with checkpointing enabled.

**Q: How much does checkpointing slow down training?**  
A: Minimal impact. Saving every 20 steps adds only a few seconds per checkpoint.

**Q: Do checkpoints work with RunPod stop/start?**  
A: Yes! Checkpoints in `/workspace` or `/root` persist when you stop the pod. Training can resume automatically.

**Q: Can I save ONLY the final checkpoint to save space?**  
A: Yes! Set `save_freq` equal to total_steps. But intermediate checkpoints are safer in case training crashes.

---

*Created: October 27, 2025*
*Your Training: 116 steps completed, NO weights saved*
*Next Steps: Enable checkpointing and retrain!*

