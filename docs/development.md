# Local Development

## Prerequisites

- Docker
- Running Shopivo Auth, Product, Cart and Order services
- Shared Docker network

## Project Structure

```text
shopivo-nginx-gateway/
├── Dockerfile
├── nginx.conf
└── README.md
```

## Clone and Prepare

```bash
git clone <repository-url>
cd shopivo-nginx-gateway
docker network inspect shopivo-network >/dev/null 2>&1 || docker network create shopivo-network
docker network inspect shopivo-network
```

Ensure all upstream containers are running on this network. Edit `nginx.conf` for routing, CORS or upstream changes, and inspect the Dockerfile for the listening port.

## Build and Validate

```bash
docker build -t nginx-gateway:latest .
docker run --rm --network shopivo-network --entrypoint nginx nginx-gateway:latest -t
```

See [Deployment](deployment.md) for non-root configuration and run commands.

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
