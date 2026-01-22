# -------------------------------
# 1. Base image
# -------------------------------
FROM python:3.10-slim

# WHY:
# - slim = smaller image size
# - python:3.10 = stable for LangChain + HF
# - Avoids unnecessary OS packages


# -------------------------------
# 2. Environment variables
# -------------------------------
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

# WHY:
# - Prevents creation of .pyc files
# - Ensures logs appear immediately (important for prod)


# -------------------------------
# 3. Set working directory
# -------------------------------
WORKDIR /app

# WHY:
# - All subsequent commands run inside /app
# - Cleaner imports and relative paths


# -------------------------------
# 4. Install system dependencies
# -------------------------------
RUN apt-get update && apt-get install -y \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# WHY:
# - build-essential is required by torch/faiss
# - Removing apt cache keeps image small


# -------------------------------
# 5. Copy dependency list first
# -------------------------------
COPY requirements.txt .

# WHY:
# - Docker layer caching
# - If code changes but dependencies don’t,
#   Docker won’t reinstall everything


# -------------------------------
# 6. Install Python dependencies
# -------------------------------
RUN pip install --no-cache-dir -r requirements.txt

# WHY:
# - --no-cache-dir reduces image size
# - All libs installed once during build


# -------------------------------
# 7. Copy application code
# -------------------------------
COPY app ./app
COPY data ./data

# WHY:
# - app → source code
# - data → PDFs + FAISS index
# - Everything needed is inside the container


# -------------------------------
# 8. Expose application port
# -------------------------------
EXPOSE 8000

# WHY:
# - FastAPI runs on 8000
# - Docker uses this for port mapping


# -------------------------------
# 9. Start FastAPI server
# -------------------------------
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]

# WHY:
# - uvicorn = ASGI production server
# - 0.0.0.0 allows external access