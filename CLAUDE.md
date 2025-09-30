# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

FAST-RIR is a neural network-based fast diffuse room impulse response (RIR) generator based on the StackGAN architecture. It generates RIRs for rectangular acoustic environments given room parameters (dimensions, listener/source positions, reverberation time T60).

The model operates in two stages (Stage I and Stage II), using a GAN architecture with generator (netG) and discriminator (netD) networks.

## Core Architecture

### Main Components

- **code_new/main.py**: Entry point for training and generation. Handles argument parsing, config loading, dataset setup, and invokes GANTrainer.
- **code_new/trainer.py**: Contains `GANTrainer` class with training loop and RIR generation (`sample()` method).
- **code_new/model.py**: Defines GAN architectures (`STAGE1_G`, `STAGE1_D`, `STAGE2_G`, `STAGE2_D`) using 1D convolutions for audio.
- **code_new/miscc/datasets.py**: `TextDataset` class loads RIR audio files (.wav) and embeddings (pickled geometry parameters).
- **code_new/miscc/config.py**: Configuration management using YAML files and `easydict`.
- **code_new/miscc/utils.py**: Utility functions for loss computation, model saving, RIR result saving.

### Data Flow

1. **Training**: Embeddings (normalized room parameters) → Generator → Fake RIRs → Discriminator → Loss computation → Backprop
2. **Generation**: Load embeddings from pickle file → Generator → Output RIRs as .wav files to `Generated_RIRs/`

### Embedding Format

Embeddings are 10-dimensional vectors containing normalized room parameters:
```
[LP_X, LP_Y, LP_Z, SP_X, SP_Y, SP_Z, RD_X, RD_Y, RD_Z, T60+CRR]
```
Where:
- LP = Listener Position
- SP = Source Position
- RD = Room Dimension
- T60 = Reverberation Time
- CRR = Correction factor (0.1 if 0.5<T60<0.6, 0.2 if T60>0.6, else 0)

Normalized as: `(embedding / 5) - 1`

## Common Commands

### Setup
```bash
# Download trained model for generation
source download_generate.sh

# Download training dataset
source download_data.sh
```

### Generate RIRs
```bash
# Create example embeddings (creates example1.pickle)
python3 example1.py

# Generate RIRs from embeddings (outputs to code_new/Generated_RIRs/)
cd code_new
python3 main.py --cfg cfg/RIR_eval.yml --gpu 0
```

### Train Model
```bash
cd code_new
# Train on single GPU
python3 main.py --cfg cfg/RIR_s1.yml --gpu 0

# Train on multiple GPUs
python3 main.py --cfg cfg/RIR_s1.yml --gpu 0,1
```

## Configuration Files

Located in `code_new/cfg/`:
- **RIR_eval.yml**: Evaluation/generation config (TRAIN.FLAG: False)
- **RIR_s1.yml**: Stage 1 training config (TRAIN.FLAG: True)

Key parameters:
- `NET_G`: Path to pre-trained generator model
- `EVAL_DIR`: Path to embeddings pickle file for generation
- `DATA_DIR`: Training data directory
- `TRAIN.BATCH_SIZE`: Batch size (multiplied by number of GPUs)
- `RIRSIZE`: RIR length in samples (default 4096)

## Model Capabilities

The trained model generates RIRs for:
- Room Dimension X: 8m to 11m
- Room Dimension Y: 6m to 8m
- Room Dimension Z: 2.5m to 3.5m
- Listener/Speaker Position: Any position within room
- Reverberation time (T60): 0.2s to 0.7s

## Working Directory

All commands should be run from `code_new/` directory for training/generation.
The `example1.py` script runs from the repository root and creates embeddings there.
