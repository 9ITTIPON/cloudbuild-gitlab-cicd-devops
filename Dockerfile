# Multi-stage Dockerfile for ETL application
# Optimized for Cloud Build and banking security requirements

# Stage 1: Build and test
FROM python:3.11-slim as builder

WORKDIR /app

# Install dependencies
COPY src/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt pytest pytest-cov

# Copy source code
COPY src/ ./src/
COPY tests/ ./tests/

# Run tests during build (fail fast if tests fail)
RUN python -m pytest tests/ -v --tb=short

# Stage 2: Production image (minimal, no test dependencies)
FROM python:3.11-slim

# Security: Run as non-root user
RUN groupadd -r etluser && useradd -r -g etluser etluser

WORKDIR /app

# Copy only necessary files from builder
COPY --from=builder /app/src/ ./src/
COPY --from=builder /usr/local/lib/python3.11/site-packages/ /usr/local/lib/python3.11/site-packages/

# Create output directory with proper permissions
RUN mkdir -p /app/output && chown -R etluser:etluser /app

# Switch to non-root user
USER etluser

# Health check (optional)
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD python -c "import sys; sys.exit(0)" || exit 1

# Set environment variables
ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1

# Default command
ENTRYPOINT ["python", "src/main.py"]
CMD ["production"]
