RUN exit 1
# STAGE 1: Builder
FROM python:3.10-slim AS builder

WORKDIR /build

# Install build dependencies
RUN apt-get update && apt-get install -y --no-install-recommends gcc python3-dev && rm -rf /var/lib/apt/lists/*

# Install python packages to local user directory
COPY requirements.txt .
RUN pip install --no-cache-dir --user -r requirements.txt

# STAGE 2: Forensic Production Image
FROM python:3.10-slim AS production

# Security: run as non-root user
RUN useradd -m -s /bin/bash safepatient
USER safepatient
WORKDIR /app

# Copy installed dependencies from builder
COPY --from=builder /root/.local /home/safepatient/.local
ENV PATH="/home/safepatient/.local/bin:${PATH}"

# Copy application and model code
COPY --chown=safepatient:safepatient . /app

# Final entrypoint (simulated)
CMD ["python", "-m", "http.server", "8080"]

