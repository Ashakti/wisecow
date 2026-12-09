# Use Ubuntu as the base operating system
FROM ubuntu:24.04

# Install application dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    bash \
    fortune-mod \
    fortunes-min \
    cowsay \
    netcat-openbsd \
    && rm -rf /var/lib/apt/lists/*

ENV PATH="/usr/games:${PATH}"


# Create application directory
WORKDIR /app

# Copy application script
COPY wisecow.sh .

# Make script executable and create a non-root user
RUN chmod +x wisecow.sh && \
    useradd --create-home --shell /usr/sbin/nologin wisecow && \
    chown -R wisecow:wisecow /app

# Run application as non-root user
USER wisecow

# Application port
EXPOSE 4499

# Start application
CMD ["./wisecow.sh"]