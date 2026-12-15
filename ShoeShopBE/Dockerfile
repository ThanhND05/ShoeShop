FROM eclipse-temurin:21.0.13.1_2-jdk-alpine-3.23 AS build
WORKDIR /workspace
COPY .mvn .mvn
COPY mvnw pom.xml ./
RUN chmod +x mvnw
RUN --mount=type=cache,target=/root/.m2 ./mvnw -B dependency:go-offline
COPY src src
RUN --mount=type=cache,target=/root/.m2 ./mvnw -B package -DskipTests

FROM build AS linked-jre
RUN jlink --add-modules java.se,jdk.unsupported,jdk.crypto.ec,jdk.charsets,jdk.naming.dns,jdk.management,jdk.net \
    --strip-debug --no-man-pages --no-header-files --compress=2 --output /runtime

FROM eclipse-temurin:21.0.13.1_2-jdk-alpine-3.23 AS baseline
WORKDIR /app
RUN addgroup -g 10001 app && adduser -D -u 10001 -G app app
COPY --from=build --chown=10001:10001 /workspace/target/shoe-shop-0.0.1-SNAPSHOT.jar app.jar
USER 10001:10001
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]

FROM alpine:3.23.2 AS runtime
RUN apk upgrade --no-cache && apk add --no-cache ca-certificates libstdc++ fontconfig ttf-dejavu \
    && addgroup -g 10001 app && adduser -D -u 10001 -G app app
ENV JAVA_HOME=/opt/java
ENV PATH="/opt/java/bin:${PATH}"
WORKDIR /app
COPY --from=linked-jre /runtime /opt/java
COPY --from=build --chown=10001:10001 /workspace/target/shoe-shop-0.0.1-SNAPSHOT.jar app.jar
USER 10001:10001
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
