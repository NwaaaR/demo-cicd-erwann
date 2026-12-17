# Étage 1 : build (JDK + Maven, non livrés dans l'image finale)
FROM maven:3.9-eclipse-temurin-25 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn -B dependency:go-offline
COPY src ./src
RUN mvn -B clean package -DskipTests

# Étage 2 : runtime (JRE seul, non-root)
FROM eclipse-temurin:25-jre-noble
WORKDIR /app
COPY --from=build /app/target/demo-cicd-*.jar app.jar
USER 1000:1000
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]