#!/usr/bin/env python3
"""
Minimal test script to verify verl installation and core RL training components.
This script tests the key imports and basic functionality without requiring large model downloads.
"""

import sys
import traceback

def test_imports():
    """Test that all critical imports work"""
    print("=" * 60)
    print("Testing Core Imports...")
    print("=" * 60)
    
    tests_passed = 0
    tests_failed = 0
    
    # Core imports
    imports = [
        ("verl", "verl core framework"),
        ("torch", "PyTorch"),
        ("torch.distributed.fsdp", "FSDP backend"),
        ("vllm", "vLLM inference engine"),
        ("transformers", "Hugging Face Transformers"),
        ("accelerate", "Accelerate library"),
        ("peft", "PEFT for LoRA"),
        ("ray", "Ray distributed computing"),
        ("datasets", "Datasets library"),
        ("flash_attn", "Flash Attention"),
    ]
    
    for module_name, description in imports:
        try:
            __import__(module_name)
            print(f"✓ {description:30s} - OK")
            tests_passed += 1
        except Exception as e:
            print(f"✗ {description:30s} - FAILED: {e}")
            tests_failed += 1
    
    print()
    return tests_passed, tests_failed


def test_cuda():
    """Test CUDA availability"""
    print("=" * 60)
    print("Testing CUDA...")
    print("=" * 60)
    
    try:
        import torch
        if torch.cuda.is_available():
            print(f"✓ CUDA available: True")
            print(f"✓ CUDA version: {torch.version.cuda}")
            print(f"✓ GPU count: {torch.cuda.device_count()}")
            print(f"✓ GPU device: {torch.cuda.get_device_name(0)}")
            return 1, 0
        else:
            print("✗ CUDA not available")
            return 0, 1
    except Exception as e:
        print(f"✗ CUDA test failed: {e}")
        traceback.print_exc()
        return 0, 1


def test_verl_components():
    """Test verl specific components"""
    print()
    print("=" * 60)
    print("Testing verl Components...")
    print("=" * 60)
    
    tests_passed = 0
    tests_failed = 0
    
    try:
        from verl.trainer.main_ppo import main
        print("✓ PPO trainer import - OK")
        tests_passed += 1
    except Exception as e:
        print(f"✗ PPO trainer import - FAILED: {e}")
        tests_failed += 1
    
    try:
        from verl.utils.reward_score import gsm8k
        print("✓ Reward functions (gsm8k) - OK")
        tests_passed += 1
    except Exception as e:
        print(f"✗ Reward functions - FAILED: {e}")
        tests_failed += 1
    
    try:
        from verl.single_controller.ray import RayResourcePool
        print("✓ Ray resource pool - OK")
        tests_passed += 1
    except Exception as e:
        print(f"✗ Ray resource pool - FAILED: {e}")
        tests_failed += 1
    
    try:
        from verl.workers.fsdp_workers import ActorRolloutRefWorker
        print("✓ FSDP workers - OK")
        tests_passed += 1
    except Exception as e:
        print(f"✗ FSDP workers - FAILED: {e}")
        tests_failed += 1
    
    print()
    return tests_passed, tests_failed


def test_vllm_availability():
    """Test vLLM functionality"""
    print("=" * 60)
    print("Testing vLLM...")
    print("=" * 60)
    
    try:
        from vllm import LLM
        print("✓ vLLM LLM class import - OK")
        print("✓ vLLM is ready for rollout generation")
        return 1, 0
    except Exception as e:
        print(f"✗ vLLM test failed: {e}")
        return 0, 1


def main():
    """Run all tests"""
    print("\n" + "=" * 60)
    print("verl Installation Test Suite")
    print("=" * 60 + "\n")
    
    total_passed = 0
    total_failed = 0
    
    # Run all tests
    passed, failed = test_imports()
    total_passed += passed
    total_failed += failed
    
    passed, failed = test_cuda()
    total_passed += passed
    total_failed += failed
    
    passed, failed = test_verl_components()
    total_passed += passed
    total_failed += failed
    
    passed, failed = test_vllm_availability()
    total_passed += passed
    total_failed += failed
    
    # Summary
    print("=" * 60)
    print("Test Summary")
    print("=" * 60)
    print(f"✓ Tests passed: {total_passed}")
    print(f"✗ Tests failed: {total_failed}")
    print(f"Total tests: {total_passed + total_failed}")
    print()
    
    if total_failed == 0:
        print("🎉 ALL TESTS PASSED! Your verl installation is ready for RL training!")
        return 0
    else:
        print(f"⚠️  {total_failed} test(s) failed. Please check the errors above.")
        return 1


if __name__ == "__main__":
    sys.exit(main())

