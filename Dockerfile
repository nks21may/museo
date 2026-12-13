# El museo es estático: la imagen es un nginx con los archivos adentro y nada más.
#
# nginx-unprivileged y no el nginx oficial: corre como usuario sin privilegios
# y escucha en 8080, así que el contenedor no necesita root ni capabilities
# para bindear un puerto bajo. El compose lo monta read-only encima de eso.
#
# La rama estable. Un tag de nginx congela el Alpine con el que se armó: el
# 1.29-alpine quedó en mayo de 2026, con curl, OpenSSL, zlib y musl de
# entonces. Por eso apk upgrade trae los arreglos de Alpine que salieron
# después; nginx no se mueve, porque la imagen lo fija en /etc/apk/world. curl
# sale: nginx no lo usa, y el healthcheck de infra es el wget de busybox. apk
# necesita root, y después se vuelve al usuario 101 de la imagen. Va antes de
# los COPY, para que ningún paquete pise lo que se copia.
# La imagen sale de nginx/: la de nginxinc/ dejó de publicarse en nginx 1.30.6
# (octubre de 2026), y 1.30.7 a 1.30.9 trajeron arreglos de seguridad.
FROM nginx/nginx-unprivileged:1.30-alpine

USER root
RUN apk upgrade --no-cache && apk del curl
USER 101

# Lista blanca y no un COPY . con .dockerignore: lo que no está nombrado acá no
# se publica. .git/, .claude/, .impeccable/, herramientas/, twigl/ (el banco de
# pruebas) y los .md de diseño quedan afuera aunque alguien se olvide de
# ignorarlos. Los PNG ni siquiera llegan al contexto: ver .dockerignore.
#
# vista.mp4 es la vista previa que el hub pide desde su propio origen
# (herramientas/vista.mjs la graba).
COPY --chown=root:root index.html museo.css museo.js shaders.js favicon.svg favicon.ico vista.mp4 /usr/share/nginx/html/
COPY --chown=root:root fuentes /usr/share/nginx/html/fuentes
COPY --chown=root:root obras /usr/share/nginx/html/obras

COPY deploy/nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 8080
