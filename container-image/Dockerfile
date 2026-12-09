# Copyright 2026 The MathWorks, Inc.

####################################################################################################
# Build Arguments
# All customizable ARG values are declared here with defaults and documentation.
####################################################################################################

# BASE_IMAGE: The base MATLAB Docker image registry path
ARG BASE_IMAGE=mathworks/matlab-deps

# MATLAB_RELEASE: The MATLAB release version tag (e.g., R2025a, R2025b)
ARG MATLAB_RELEASE=R2026b

# MATLAB_PRODUCT_LIST: The list of MATLAB products to install.
ARG MATLAB_PRODUCT_LIST="MATLAB"

# MATLAB_ROOT: The MATLAB Install Location.
ARG MATLAB_ROOT="/opt/matlab/${MATLAB_RELEASE}"

# PIP_INDEX_URL: The Python package index used to install matlab-proxy.
ARG PIP_INDEX_URL=https://pypi.org/simple

####################################################################################################
#
# Create the MATLAB image
#
####################################################################################################

FROM ${BASE_IMAGE}:${MATLAB_RELEASE}

ARG MATLAB_RELEASE
ARG MATLAB_PRODUCT_LIST
ARG MATLAB_ROOT
ARG PIP_INDEX_URL

####################################################################################################
#
# Add "matlab" user.
#
####################################################################################################

RUN adduser --shell /bin/bash --disabled-password --gecos "" matlab

# Setup the default userpath directory to ensure that it is available on MATLAB launch.
RUN mkdir -p /home/matlab/Documents/MATLAB

# Allow containers launched with a different UID/GID to write to the MATLAB home directory.
# This is acceptable because users can already connect to the container with arbitrary users,
# so restricting this directory adds little security while making permission errors more likely.
RUN chmod -R 0777 /home/matlab

# Set user and work directory.
USER matlab
ENV HOME=/home/matlab


WORKDIR ${HOME}

####################################################################################################
#
# Install MATLAB within the image
#
####################################################################################################

USER root

# Install mpm dependencies.
RUN export DEBIAN_FRONTEND=noninteractive \
    && apt-get update \
    && apt-get install --no-install-recommends --yes \
    wget \
    ca-certificates \
    && apt-get clean \
    && apt-get autoremove \
    && rm -rf /var/lib/apt/lists/*

RUN wget -q https://www.mathworks.com/mpm/glnxa64/mpm \
    && chmod +x mpm \
    && HOME=${HOME} ./mpm install \
    --release=${MATLAB_RELEASE} \
    --destination=${MATLAB_ROOT} \
    --products ${MATLAB_PRODUCT_LIST} \
    || (echo "MPM Installation Failure. See below for more information:" && cat /tmp/mathworks_root.log && false) \
    && rm -rf mpm /tmp/mathworks_root.log \
    && ln -s ${MATLAB_ROOT}/bin/matlab /usr/local/bin/matlab

ENV MATLAB_ROOT=${MATLAB_ROOT}

# The following environment variables allow MathWorks to understand how this MathWorks
# product (MATLAB Dockerfile) is being used. This information helps us make MATLAB even better.
# Your content, and information about the content within your files, is not shared with MathWorks.
# To opt out of this service, delete the environment variables defined in the following line.
# To learn more, see the Help Make MATLAB Even Better section in the accompanying README:
# https://github.com/mathworks-ref-arch/matlab-dockerfile#help-make-matlab-even-better
ENV MW_DDUX_FORCE_ENABLE=true MW_CONTEXT_TAGS=MATLAB:SANDBOX:V1

USER matlab

####################################################################################################
#
# Install MATLAB proxy within the image
#
####################################################################################################

USER root

ENV PIP_INDEX_URL=${PIP_INDEX_URL}

RUN export DEBIAN_FRONTEND=noninteractive \
    && apt-get update \
    && apt-get install --no-install-recommends --yes \
    python3-pip \
    xvfb \
    && apt-get clean \
    && apt-get autoremove \
    && rm -rf /var/lib/apt/lists/* \
    && pip install --no-cache-dir --break-system-packages matlab-proxy

ENV MWI_APP_PORT=8888

EXPOSE ${MWI_APP_PORT}

USER matlab

####################################################################################################
#
# Remove sudo from the image
#
####################################################################################################

USER root

RUN export DEBIAN_FRONTEND=noninteractive \
    && export SUDO_FORCE_REMOVE=yes \
    && apt-get update \
    && apt-get purge --yes sudo \
    && apt-get autoremove --yes \
    && rm -rf /var/lib/apt/lists/*

USER matlab

####################################################################################################
#
# Set up the container entrypoint
#
####################################################################################################

USER root
COPY ./entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

USER matlab

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
