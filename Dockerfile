#Etap1

FROM alpine AS builder
#Defeinicja zmiennej Verion
ARG VERSION=v1.0

#Określenie katalogu roboczego
WORKDIR /app

#Skrypt generujacy nasz html
RUN echo '#!/bin/sh' > start.sh && \
    echo 'echo "<!DOCTYPE html><html><head><meta charset=\"utf-8\"><title>Aplikacja Webowa</title></head><body>" > /usr/share/nginx/html/index.html' >> start.sh && \
    echo 'echo "<h1>Informacje o srodowisku aplikacji</h1>" >> /usr/share/nginx/html/index.html' >> start.sh && \
    echo 'echo "<p><b>Adres IP:</b> $(hostname -i)</p>" >> /usr/share/nginx/html/index.html' >> start.sh && \
    echo 'echo "<p><b>Nazwa serwera (hostname):</b> $(hostname)</p>" >> /usr/share/nginx/html/index.html' >> start.sh && \
    echo 'echo "<p><b>Wersja aplikacji:</b> '"${VERSION}"'</p>" >> /usr/share/nginx/html/index.html' >> start.sh && \
    echo 'echo "</body></html>" >> /usr/share/nginx/html/index.html' >> start.sh && \
    echo 'exec nginx -g "daemon off;"' >> start.sh && \
    chmod +x start.sh

#Etap2
FROM nginx:alpine

#Instalacja curl dla HEALTHCHECK
RUN apk add --no-cache curl

#Kopiujemy skrypt z pierwszego etapu
COPY --from=builder /app/start.sh /start.sh

EXPOSE 80

#Ustawiamy HEALTHCHECK wykonujący polecenie curl co 30s
HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
  CMD curl -f http://localhost/ || exit 1


CMD ["/start.sh"]

