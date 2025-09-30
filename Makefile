# Makefile for FAST-RIR neural room impulse response generator

PYTHON := python3
CODE_DIR := code_new
GENERATED_DIR := $(CODE_DIR)/Generated_RIRs
MODEL_DIR := generate
EMBEDDINGS_FILE := example1.pickle

# Library path for libsndfile on macOS (Homebrew)
ifeq ($(shell uname), Darwin)
    DYLD_PATH := DYLD_LIBRARY_PATH=/opt/homebrew/lib:$$DYLD_LIBRARY_PATH
else
    DYLD_PATH :=
endif

.PHONY: all install download-model generate-embeddings generate-rir clean help

# Default target
all: help
#all: generate-rir

# Install Python dependencies
install:
	@echo "Installing Python dependencies..."
	pip install gdown easydict pandas torchfile librosa soundfile acoustics wavefile pyyaml
	@echo "Checking for libsndfile..."
	@if [ "$$(uname)" = "Darwin" ]; then \
		if ! brew list libsndfile &>/dev/null; then \
			echo "Installing libsndfile via Homebrew..."; \
			brew install libsndfile; \
		else \
			echo "libsndfile already installed"; \
		fi \
	fi

# Download the pre-trained model
download-model:
	@if [ ! -f "$(MODEL_DIR)/netG_epoch_242.pth" ]; then \
		echo "Downloading pre-trained model..."; \
		bash download_generate.sh; \
	else \
		echo "Pre-trained model already exists"; \
	fi

# Generate example embeddings
generate-embeddings: $(EMBEDDINGS_FILE)

$(EMBEDDINGS_FILE):
	@echo "Generating example embeddings..."
	$(PYTHON) example1.py

# Generate RIRs from embeddings
generate-rir: download-model generate-embeddings
	@echo "Generating RIRs..."
	cd $(CODE_DIR) && $(DYLD_PATH) $(PYTHON) main.py --cfg cfg/RIR_eval.yml --gpu 0
	@echo "Generated RIRs are in $(GENERATED_DIR)/"

# Clean generated files
clean:
	@echo "Cleaning generated files..."
	rm -rf $(GENERATED_DIR)
	rm -f $(EMBEDDINGS_FILE)
	@echo "Cleaned generated RIRs and embeddings"

# Deep clean: remove downloaded models and Python cache too
clean-all: clean
	@echo "Deep cleaning: removing models and cache..."
	rm -rf $(MODEL_DIR)
	rm -f generate.zip
	rm -rf $(CODE_DIR)/__pycache__
	rm -rf $(CODE_DIR)/miscc/__pycache__
	find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name "*.pyc" -delete 2>/dev/null || true
	@echo "Deep clean complete"

# Display help information
h help:
	@echo "FAST-RIR Makefile targets:"
	@echo ""
	@echo "  make install           - Install Python dependencies and libsndfile"
	@echo "  make download-model    - Download the pre-trained model from Google Drive"
	@echo "  make generate-embeddings - Generate example room parameter embeddings"
	@echo "  make generate-rir      - Generate RIRs (runs all steps)"
	@echo "  make clean             - Remove generated RIRs and embeddings"
	@echo "  make clean-all         - Remove all generated files, models, and cache"
	@echo "  make help              - Display this help message"
	@echo ""
	@echo "Example workflow:"
	@echo "  make install           # First time setup"
	@echo "  make                   # Generate RIRs"
	@echo "  make clean             # Clean up generated files"
