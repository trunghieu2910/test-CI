# Stage 1: Dùng Gradle và JDK 11 có sẵn trong Docker để build
FROM gradle:7.6-jdk11-alpine AS builder
WORKDIR /app

# Copy build.gradle và tải trước thư viện
COPY build.gradle ./
RUN gradle dependencies --no-daemon

# Copy source code và build file .jar
COPY src ./src
RUN gradle bootJar -x test --no-daemon

# Stage 2: Runtime image JRE 11
FROM eclipse-temurin:11-jre-alpine
WORKDIR /app

# Tạo non-root user và CẤP QUYỀN GHI cho thư mục /app để tạo file database dev.db
RUN addgroup -S appgroup && adduser -S appuser -G appgroup \
    && chown -R appuser:appgroup /app

USER appuser

# Copy file jar và gán quyền cho appuser
COPY --from=builder --chown=appuser:appgroup /app/build/libs/*.jar app.jar

EXPOSE 8080

ENTRYPOINT ["java", "-XX:+UseContainerSupport", "-XX:MaxRAMPercentage=75.0", "-jar", "app.jar"]