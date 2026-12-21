# Stage 1: build 
FROM maven:3.9-eclipse-temurin-17 AS builder

WORKDIR /build

# Копируем только pom.xml, чтобы слой с зависимостями закэшировался
COPY pom.xml .
RUN mvn -B -q dependency:go-offline

# Копируем исходники и собираем JAR
COPY src ./src
RUN mvn -B -q clean package -DskipTests

# Stage 2: runtime 
FROM eclipse-temurin:17-jre-alpine

WORKDIR /app

# Непривилегированный пользователь
RUN addgroup -S app && adduser -S app -G app

# Копируем только JAR из build-stage
COPY --from=builder /build/target/java-docker-demo-1.0.0.jar app.jar

RUN chown app:app /app/app.jar
USER app

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "/app/app.jar"]
