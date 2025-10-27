#!/bin/bash
# PPO Demo - WITH CHECKPOINTING ENABLED
# This version saves model weights during training
# Checkpoints will be saved to: checkpoints/verl_examples/gsm8k/

set -x

# Activate conda environment
export PATH="$HOME/miniconda3/bin:$PATH"
eval "$($HOME/miniconda3/bin/conda shell.bash hook)"
conda activate verl

# Run PPO training with checkpoint saving enabled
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
    trainer.save_freq=20 \
    trainer.max_actor_ckpt_to_keep=3 \
    trainer.max_critic_ckpt_to_keep=3 \
    trainer.test_freq=-1 \
    trainer.total_epochs=1 2>&1 | tee verl_training_with_checkpoints.log

echo ""
echo "=================================="
echo "Training Complete!"
echo "=================================="
echo ""
echo "Checkpoints saved to: checkpoints/verl_examples/gsm8k/"
echo ""
echo "To merge the final checkpoint to HuggingFace format:"
echo ""
echo "  python -m verl.model_merger merge \\"
echo "      --backend fsdp \\"
echo "      --local_dir checkpoints/verl_examples/gsm8k/global_step_100/actor \\"
echo "      --target_dir my_trained_model"
echo ""
echo "Then you can load it with:"
echo ""
echo "  from transformers import AutoModelForCausalLM"
echo "  model = AutoModelForCausalLM.from_pretrained('my_trained_model')"
echo ""

