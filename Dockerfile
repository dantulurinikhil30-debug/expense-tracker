# Stage 1: Build WAR with Maven & JDK 17
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /app

COPY pom.xml .
COPY src ./src

RUN mkdir -p /root/.m2 && echo '<settings><mirrors><mirror><id>google-maven-central</id><name>GCS Maven Central mirror</name><url>https://maven-central.storage-download.googleapis.com/maven2/</url><mirrorOf>central</mirrorOf></mirror></mirrors></settings>' > /root/.m2/settings.xml
RUN mvn package -DskipTests

# Stage 2: Run on Tomcat 10.1 (Jakarta EE 10) for Render / Hugging Face Spaces
FROM tomcat:10.1-jdk17-temurin

# Create non-root user safely when UID 1000 already exists
RUN id -u 1000 >/dev/null 2>&1 && useradd -m user || useradd -m -u 1000 user

# Remove default Tomcat webapps and deploy ROOT.war
RUN rm -rf /usr/local/tomcat/webapps/*
COPY --from=build /app/target/expense-tracker.war /usr/local/tomcat/webapps/ROOT.war

# Disable Tomcat shutdown port (-1) so health checks never trigger "Invalid shutdown command",
# and configure HTTP Connector to use ${tomcat.http.port} (defaults to 7860 or $PORT if set)
RUN sed -i 's/port="8005"/port="-1"/g' /usr/local/tomcat/conf/server.xml \
    && sed -i 's/port="8080"/port="${tomcat.http.port}"/g' /usr/local/tomcat/conf/server.xml

# Grant ownership to non-root user
RUN chown -R user:user /usr/local/tomcat

USER user
EXPOSE 7860

CMD ["sh", "-c", "export CATALINA_OPTS=\"${CATALINA_OPTS} -Dtomcat.http.port=${PORT:-7860}\"; exec catalina.sh run"]
