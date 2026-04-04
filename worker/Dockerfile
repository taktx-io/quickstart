# Stage 1: Build the Quarkus application with Maven + JDK 21
FROM maven:3.9-eclipse-temurin-21 AS builder

WORKDIR /build

# Copy the Maven POM first so that dependencies are cached in a separate layer.
# This layer is only rebuilt when pom.xml changes.
COPY pom.xml .
RUN mvn dependency:go-offline -q --no-transfer-progress

# Copy sources and build the application
COPY src/ src/
RUN mvn package -DskipTests -q --no-transfer-progress

# Stage 2: Lightweight JRE runtime image
FROM eclipse-temurin:21-jre AS runtime

WORKDIR /app

# Copy the Quarkus fast-jar layout produced by the Maven build
COPY --from=builder /build/target/quarkus-app/ .

EXPOSE 8081

CMD ["java", "-jar", "quarkus-run.jar"]
