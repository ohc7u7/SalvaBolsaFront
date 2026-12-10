# Compilar: docker build --build-arg API_URL=https://api.ejemplo.cl/api/v1 -t salvabolsa-front .
# Ejecutar: docker run -p 8080:80 salvabolsa-front
ARG FLUTTER_VERSION=3.50.1
FROM ghcr.io/cirruslabs/flutter:${FLUTTER_VERSION} AS build

WORKDIR /app

# Reutilizar las dependencias mientras no cambien los pubspec.
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

COPY . .
ARG API_URL=http://localhost:8000/api/v1
RUN flutter build web --release --dart-define=API_URL=${API_URL}

# Servir la web compilada con Nginx.
FROM nginx:1.27-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/build/web /usr/share/nginx/html

EXPOSE 80
HEALTHCHECK CMD wget -q --spider http://127.0.0.1/ || exit 1
