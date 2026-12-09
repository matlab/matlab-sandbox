# Copyright 2026 The MathWorks, Inc.

.PHONY: build push

include version.mk

# ---- Tooling ----
CONTAINER_RUNTIME ?= docker

# ---- MATLAB image: build ----
MATLAB_RELEASE ?= R2026b
MATLAB_PRODUCT_LIST ?= MATLAB
BASE_IMAGE ?= mathworks/matlab-deps
LOCAL_IMAGE ?= matlab-sandbox:local
PIP_INDEX_URL ?= https://pypi.org/simple

# ---- MATLAB image: publishing ----
# Registry repository to push to.
IMAGE_REPOSITORY ?= ghcr.io/matlab/matlab-sandbox
# Patch tag (X.Y.Z) is published once per version bump, never overwritten.
IMAGE_REF_PATCH = $(IMAGE_REPOSITORY):$(MATLAB_IMAGE_VERSION)
# Minor tag (X.Y) is republished on every patch and by scheduled rebuilds.
IMAGE_REF_MINOR ?= $(IMAGE_REPOSITORY):$(basename $(MATLAB_IMAGE_VERSION))

build:
	@$(CONTAINER_RUNTIME) build --pull --platform linux/amd64 \
		--build-arg BASE_IMAGE="$(BASE_IMAGE)" \
		--build-arg MATLAB_RELEASE="$(MATLAB_RELEASE)" \
		--build-arg MATLAB_PRODUCT_LIST="$(MATLAB_PRODUCT_LIST)" \
		--build-arg PIP_INDEX_URL="$(PIP_INDEX_URL)" \
		--tag "$(LOCAL_IMAGE)" \
		.

# Pushes an already built and tested LOCAL_IMAGE to IMAGE_REPOSITORY.
push:
	$(if $(IMAGE_REPOSITORY),,$(error IMAGE_REPOSITORY must be set to push an image))
	@$(CONTAINER_RUNTIME) tag "$(LOCAL_IMAGE)" "$(IMAGE_REF_MINOR)"
	@$(CONTAINER_RUNTIME) push "$(IMAGE_REF_MINOR)"
	@if $(CONTAINER_RUNTIME) manifest inspect "$(IMAGE_REF_PATCH)" >/dev/null 2>&1; then \
		echo "$(IMAGE_REF_PATCH) already published - skipping patch push"; \
	else \
		$(CONTAINER_RUNTIME) tag "$(LOCAL_IMAGE)" "$(IMAGE_REF_PATCH)"; \
		$(CONTAINER_RUNTIME) push "$(IMAGE_REF_PATCH)"; \
	fi
