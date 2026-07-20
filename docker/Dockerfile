# syntax=docker/dockerfile:1

# Build target: ai-model
FROM python:3.12-slim AS ai-model
WORKDIR /app
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

COPY ai-model/requirements.txt ./requirements.txt
RUN pip install --no-cache-dir -r requirements.txt
COPY ai-model/ ./
# The representative data gives a development image a ready-to-serve model.
RUN python train.py

RUN addgroup --system hydrowatch && adduser --system --ingroup hydrowatch hydrowatch \
    && chown -R hydrowatch:hydrowatch /app
USER hydrowatch
EXPOSE 5000
CMD ["gunicorn", "--workers", "2", "--threads", "4", "--bind", "0.0.0.0:5000", "app:app"]

# Build target: backend
FROM maven:3.9-eclipse-temurin-17 AS backend-build
WORKDIR /workspace
COPY backend/pom.xml backend/pom.xml
RUN mvn --batch-mode --file backend/pom.xml dependency:go-offline
COPY backend/src/ backend/src/
COPY backend/resources/ backend/resources/
RUN mvn --batch-mode --file backend/pom.xml -DskipTests package

FROM eclipse-temurin:17-jre-jammy AS backend
WORKDIR /app
RUN useradd --system --create-home --uid 10001 hydrowatch
COPY --from=backend-build /workspace/backend/target/*.jar /app/app.jar
USER hydrowatch
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]

# Build target: frontend
FROM node:20-alpine AS frontend-build
WORKDIR /workspace/frontend
COPY frontend/package*.json ./
RUN if [ -f package-lock.json ]; then npm ci; else npm install; fi
COPY frontend/ ./
ARG VITE_API_BASE_URL=/api
ENV VITE_API_BASE_URL=${VITE_API_BASE_URL}
RUN npm run build

FROM nginx:1.27-alpine AS frontend
COPY --from=frontend-build /workspace/frontend/dist/ /usr/share/nginx/html/
EXPOSE 80
