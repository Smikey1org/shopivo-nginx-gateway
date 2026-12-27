# Shopivo Nginx Gateway

NGINX reverse proxy and API gateway for the **Shopivo** microservices ecosystem.

## Overview

The gateway provides a single entry point for backend APIs, routes requests to microservices, handles CORS and forwards proxy headers.

| Property | Value |
| --- | --- |
| Service | `shopivo-nginx-gateway` |
| Base image | `nginx:alpine3.24` |
| Container port | `80` |
| Docker image | `nginx-gateway:latest` |
| Network | `shopivo-network` |
| API domain | `api.shopivo.online` |

## Project Structure

```text
shopivo-nginx-gateway/
├── Dockerfile
├── nginx.conf
└── README.md
```

## Prerequisites

- Docker
- Running Shopivo Auth, Product, Cart and Order services
- Shared Docker network

## Architecture

```text
Shopivo Web (React)
        |
api.shopivo.online
        |
NGINX Gateway :80
        |
        +-- /auth, /user --> shopivo-auth:5001
        +-- /products -----> shopivo-product:5002
        +-- /cart ---------> shopivo-cart:5003
        +-- /orders -------> shopivo-order:5004
        +-- /health -------> Gateway health check
```

## API Routing

| Path prefix | Upstream | Destination |
| --- | --- | --- |
| `/auth` | `auth_service` | `shopivo-auth:5001` |
| `/user` | `auth_service` | `shopivo-auth:5001` |
| `/products` | `product_service` | `shopivo-product:5002` |
| `/cart` | `cart_service` | `shopivo-cart:5003` |
| `/orders` | `order_service` | `shopivo-order:5004` |
| `/health` | NGINX | HTTP 200 |

The supplied `proxy_pass` directives preserve the original request URI. Prefix locations can also match longer names; use exact and slash-delimited locations if stricter routing is required.

## Docker Deployment

### 1. Clone the Repository

```bash
git clone <repository-url>
cd shopivo-nginx-gateway
```

### 2. Create the Docker Network

```bash
docker network inspect shopivo-network >/dev/null 2>&1 || docker network create shopivo-network
```

### 3. Verify Backend Services

```bash
docker ps
docker network inspect shopivo-network
```

All four backend containers must be running and resolvable by their configured names on the shared network. NGINX may fail to start if upstream names cannot be resolved.

### 4. Dockerfile

The supplied Dockerfile is:

```dockerfile
FROM nginx:alpine3.24
RUN apk update && apk upgrade --no-cache
WORKDIR /etc/nginx
COPY nginx.conf .
USER nginx
EXPOSE 80
```

**Non-root compatibility:** The stock NGINX image may require writable PID and temporary directories, and binding port 80 as a non-root user depends on the runtime. If startup fails, use the following suggested Dockerfile and corresponding configuration adjustments rather than running as root:

```dockerfile
FROM nginx:alpine3.24
RUN apk upgrade --no-cache
COPY nginx.conf /etc/nginx/nginx.conf
USER nginx
EXPOSE 8080
ENTRYPOINT ["nginx", "-g", "daemon off;"]
```

In `nginx.conf`, add `pid /tmp/nginx.pid;` at the top level, change `listen 80;` to `listen 8080;`, and add the following inside `http`:

```nginx
client_body_temp_path /tmp/client_temp;
proxy_temp_path /tmp/proxy_temp;
fastcgi_temp_path /tmp/fastcgi_temp;
uwsgi_temp_path /tmp/uwsgi_temp;
scgi_temp_path /tmp/scgi_temp;
```

For this alternative, replace `80:80` with `80:8080` in the run command below. The image tag and runtime compatibility should be verified before deployment.

### 5. Build the Image

```bash
docker build -t nginx-gateway:latest .
```

### 6. Validate Configuration

```bash
docker run --rm --network shopivo-network --entrypoint nginx nginx-gateway:latest -t
```

### 7. Run the Gateway

```bash
docker run -d \
  --name shopivo-nginx-gateway \
  --network shopivo-network \
  --restart unless-stopped \
  -p 80:80 \
  nginx-gateway:latest
```

For local-only access, use `-p 127.0.0.1:8080:80` instead (or `127.0.0.1:8080:8080` for the non-root alternative).

## CORS Configuration

The supplied configuration permits `http://shopivo.online:6500` and handles OPTIONS preflight requests with HTTP 204. Allowed methods are GET, POST, PUT, PATCH, DELETE and OPTIONS; allowed headers are Authorization and Content-Type.

For local React development and HTTPS production, explicitly add the required origins to the existing map, for example:

```nginx
map $http_origin $cors_origin {
    default "";
    "http://shopivo.online:6500" $http_origin;
    "http://localhost:5173" $http_origin;
    "https://shopivo.online" $http_origin;
    "https://www.shopivo.online" $http_origin;
}
```

Only allow origins actually used by your frontend. Avoid duplicate CORS headers from upstream services. CORS is not authentication.

## Domain Configuration

The frontend uses:

```dotenv
VITE_API_BASE_URL=http://api.shopivo.online
```

Add `api.shopivo.online` to the gateway's `server_name` directive:

```nginx
server_name api.shopivo.online shopivo.online www.shopivo.online localhost;
```

Configure DNS to point the API domain to the gateway host or load balancer. Use TLS at the gateway or a trusted reverse proxy for production and update the frontend API URL to HTTPS, then rebuild the frontend.

## Proxy Headers

The supplied configuration forwards `Host`, `X-Real-IP`, `X-Forwarded-For` and `X-Forwarded-Proto`. Configure trusted proxies appropriately when deploying behind a load balancer.

## Service Availability

```bash
curl -i http://localhost/health
```

Expected response: HTTP 200 with `Nginx healthy`.

```bash
curl -i http://localhost/products
curl -i -X OPTIONS http://localhost/products \
  -H 'Origin: http://shopivo.online:6500' \
  -H 'Access-Control-Request-Method: GET'
```

The products response depends on the backend implementation and authentication requirements. The gateway health endpoint does not verify upstream health.

## Container Management

| Command | Description |
| --- | --- |
| `docker ps` | List running containers |
| `docker logs -f shopivo-nginx-gateway` | View gateway logs |
| `docker exec shopivo-nginx-gateway nginx -t` | Validate configuration |
| `docker exec shopivo-nginx-gateway nginx -T` | Display configuration |
| `docker restart shopivo-nginx-gateway` | Restart gateway |
| `docker stop shopivo-nginx-gateway` | Stop gateway |
| `docker rm shopivo-nginx-gateway` | Remove stopped container |

After changing the Dockerfile or nginx.conf, rebuild the image and recreate the container using the deployment commands.

## Troubleshooting

| Issue | Possible resolution |
| --- | --- |
| Host not found in upstream | Check container names and shared network |
| 502 Bad Gateway | Verify backend is running and listening on the expected port |
| CORS error | Check the exact frontend origin, including scheme and port |
| Permission denied | Check PID/temp paths and non-root port binding |
| Port already in use | Change the published host port |
| Mixed content | Use HTTPS for both frontend and API |

## Security Notes

- Use HTTPS in production.
- Keep NGINX and its base image updated; pin a verified image digest for reproducible releases.
- Run as a non-root user where possible.
- Avoid publishing internal backend and database ports unnecessarily.
- Enforce authentication and authorization within backend services.
- Consider request size limits, rate limiting and monitoring for production.

## License

This project is part of the **Shopivo** platform.
