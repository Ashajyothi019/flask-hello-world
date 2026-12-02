# Use a small official Python 3.12 image as the base.
FROM python:3.12-slim

# Prevent Python from writing .pyc files and enable unbuffered logs.
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

# Set the working directory inside the container.
WORKDIR /app

# Copy only the dependency list first so Docker can cache this layer.
COPY requirements.txt .

# Install the Python dependencies without keeping pip's download cache.
RUN pip install --no-cache-dir --upgrade pip \
    && pip install --no-cache-dir -r requirements.txt

# Copy the application source code into the image.
COPY app.py .

# Create a non-root user and switch to it for safer container operation.
RUN useradd --create-home --shell /usr/sbin/nologin appuser
USER appuser

# Document the port used by Gunicorn.
EXPOSE 8000

# Start the Flask application with Gunicorn on port 8000.
CMD ["gunicorn", "--bind", "0.0.0.0:8000", "app:app"]
