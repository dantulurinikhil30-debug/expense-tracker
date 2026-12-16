# Stage 1: Build WAR with Maven & JDK 17
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /app

COPY pom.xml .
COPY src ./src

RUN mvn clean package -DskipTests

# Stage 2: Run on Tomcat 10.1 (Jakarta EE 10) for Hugging Face Spaces
FROM tomcat:10.1-jdk17-temurin

# Create non-root user required by Hugging Face Spaces
RUN id -u 1000 >/dev/null 2>&1 && useradd -m user || useradd -m -u 1000 user

# Remove default Tomcat webapps and deploy ROOT.war
RUN rm -rf /usr/local/tomcat/webapps/*
COPY --from=build /app/target/expense-tracker.war /usr/local/tomcat/webapps/ROOT.war

# Configure Tomcat HTTP port to 7860 (Hugging Face Spaces default)
RUN sed -i 's/port="8080"/port="7860"/g' /usr/local/tomcat/conf/server.xml

# Grant ownership to non-root user
RUN chown -R user:user /usr/local/tomcat

USER user
EXPOSE 7860

CMD ["catalina.sh", "run"]
