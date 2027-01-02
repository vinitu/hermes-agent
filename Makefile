.PHONY: image build build-arm64 help

IMAGE ?= hermes-agent
TAG  ?= test

image:
	scripts/image.sh

build-arm64:
	docker buildx build --platform linux/arm64 -t $(IMAGE):$(TAG) --load .

build: build-arm64

help:
	@echo "Targets:"
	@echo "  image         Build the image of the released commit, check it and push it to GHCR"
	@echo "  build-arm64   Build a local test image for arm64, without a push"
	@echo ""
	@echo "Variables of build-arm64:"
	@echo "  IMAGE  Image name (default: hermes-agent)"
	@echo "  TAG    Image tag (default: test)"
