
FROM ubuntu:22.04 AS build-env

# Évite les questions interactives pendant l'install
ENV DEBIAN_FRONTEND=noninteractive

# Installation avec nettoyage et certificats forcés
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    curl git wget unzip ca-certificates python3 libglu1-mesa fonts-droid-fallback && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Installation de Flutter
RUN git clone https://github.com/flutter/flutter.git /usr/local/flutter
ENV PATH="/usr/local/flutter/bin:/usr/local/flutter/bin/cache/dart-sdk/bin:${PATH}"

# Configuration et Build
RUN flutter config --enable-web
COPY . /app
WORKDIR /app
RUN flutter pub get
RUN flutter build web --release

# Étape finale avec Nginx
FROM nginx:alpine
COPY nginx.conf /etc/nginx/nginx.conf
COPY --from=build-env /app/build/web /usr/share/nginx/html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]