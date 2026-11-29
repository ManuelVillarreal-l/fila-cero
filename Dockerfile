# Imagen de despliegue de Fila Cero en un solo servicio:
# aplicación web (React) + API (Spring Boot) + base de datos (MongoDB) en el mismo contenedor.
# La base se llena con los datos de prueba al arrancar (DATOS_PRUEBA=true).

# Etapa 1: compilar la aplicación web
FROM node:20-alpine AS web
WORKDIR /web
COPY frontend/package.json frontend/package-lock.json ./
RUN npm ci
COPY frontend/ ./
# Vacía = la API está en el mismo dominio
ENV VITE_API_URL=""
RUN npm run build

# Etapa 2: compilar la API e incluir la aplicación web
FROM maven:3.9-eclipse-temurin-17 AS api
WORKDIR /app
COPY backend/pom.xml .
RUN mvn -q -B dependency:go-offline
COPY backend/src ./src
COPY --from=web /web/dist ./src/main/resources/static
RUN mvn -q -B package -DskipTests

# Etapa 3: MongoDB 7 + Java 17
FROM mongo:7
ENV JAVA_HOME=/opt/java/openjdk
ENV PATH="${JAVA_HOME}/bin:${PATH}"
ENV TZ=America/Bogota
COPY --from=eclipse-temurin:17-jre-jammy /opt/java/openjdk /opt/java/openjdk
WORKDIR /app
COPY --from=api /app/target/filacero.jar app.jar
COPY despliegue/iniciar.sh /app/iniciar.sh
RUN chmod +x /app/iniciar.sh && mkdir -p /data/db && chown -R mongodb:mongodb /data/db /app
USER mongodb
EXPOSE 8080
ENTRYPOINT ["/app/iniciar.sh"]
