FROM mcr.microsoft.com/devcontainers/python:1-3.11-bullseye

ARG DEBIAN_FRONTEND=noninteractive
ARG NODE_MAJOR=20
ARG CODEQL_VERSION=2.25.1
ARG SYFT_VERSION=v1.23.1
ARG GRYPE_VERSION=v0.97.0

ENV UV_LINK_MODE=copy
ENV UV_COMPILE_BYTECODE=1
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
ENV PATH=/workspace/.venv/bin:${PATH}

# Base OS tools used by scripts and installers.
RUN rm -f /etc/apt/sources.list.d/yarn.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        git \
        jq \
        unzip \
    && rm -rf /var/lib/apt/lists/*

# Install uv binary.
COPY --from=ghcr.io/astral-sh/uv:0.8.16 /uv /uvx /usr/local/bin/

# Install Node.js (required by CodeQL for JavaScript analysis).
RUN rm -f /etc/apt/sources.list.d/yarn.list \
    && curl -fsSL "https://deb.nodesource.com/setup_${NODE_MAJOR}.x" | bash - \
    && apt-get update \
    && apt-get install -y --no-install-recommends nodejs \
    && rm -rf /var/lib/apt/lists/*

# Install Syft and Grype.
RUN curl -sSfL https://raw.githubusercontent.com/anchore/syft/main/install.sh | sh -s -- -b /usr/local/bin "${SYFT_VERSION}" \
    && curl -sSfL https://raw.githubusercontent.com/anchore/grype/main/install.sh | sh -s -- -b /usr/local/bin "${GRYPE_VERSION}"

# Install CodeQL CLI.
RUN curl -sSfL "https://github.com/github/codeql-cli-binaries/releases/download/v${CODEQL_VERSION}/codeql-linux64.zip" -o /tmp/codeql.zip \
    && unzip -q /tmp/codeql.zip -d /usr/local \
    && ln -sf /usr/local/codeql/codeql /usr/local/bin/codeql \
    && rm -f /tmp/codeql.zip

WORKDIR /workspace

# Install Python dependencies from lockfile without installing the local package.
COPY pyproject.toml uv.lock ./
RUN uv sync --frozen --no-install-project

# Warm up Grype DB and prefetch CodeQL query packs (best effort).
RUN grype db update || true
RUN codeql pack download codeql/python-queries \
    && codeql pack download codeql/javascript-queries \
    && codeql pack download codeql/java-queries \
    || true

# Copy repository contents.
COPY . .

# Quick sanity checks during build.
RUN python --version \
    && uv --version \
    && syft version \
    && grype version \
    && codeql version \
    && node --version \
    && npm --version

CMD ["bash"]
