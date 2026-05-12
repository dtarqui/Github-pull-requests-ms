FROM maven:3.9.11-eclipse-temurin-25 AS build
LABEL org.opencontainers.image.title="Github-pull-requests-ms" \
	org.opencontainers.image.description="Microservicio de pull requests y flujo de revision/merge" \
	org.opencontainers.image.vendor="Githubx" \
	org.opencontainers.image.url="https://github.com/dtarqui/Github-pull-requests-ms" \
	org.opencontainers.image.source="https://github.com/dtarqui/Github-pull-requests-ms" \
	org.opencontainers.image.documentation="https://github.com/dtarqui/Github-pull-requests-ms/blob/main/README.md" \
	org.opencontainers.image.authors="dtarqui"
WORKDIR /workspace

COPY pom.xml mvnw .
COPY .mvn .mvn
COPY src src
COPY smithy smithy
RUN chmod +x smithy/gradlew mvnw \
	&& chmod +x smithy/gradlew \
	&& ./smithy/gradlew generateAllJavaServers --no-daemon -p smithy || true \
	&& ./mvnw -B -DskipTests package

FROM eclipse-temurin:25-jre
WORKDIR /app
EXPOSE 8080
COPY --from=build /workspace/target/*.jar app.jar
ENTRYPOINT ["java", "-jar", "/app/app.jar"]