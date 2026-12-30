FROM nginx:alpine3.24

# Update Alpine OS packages.
RUN apk update && apk upgrade --no-cache

WORKDIR /etc/nginx
COPY nginx.conf .

USER nginx

EXPOSE 80