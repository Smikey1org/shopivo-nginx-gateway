# Architecture

## High-Level Architecture

```mermaid
flowchart TD
    Web[Shopivo Web] --> Domain[api.shopivo.online]
    Domain --> Nginx["NGINX Gateway :80"]
    Nginx -->|/auth or /user| Auth["shopivo-auth :5001"]
    Nginx -->|/products| Product["shopivo-product :5002"]
    Nginx -->|/cart| Cart["shopivo-cart :5003"]
    Nginx -->|/orders| Order["shopivo-order :5004"]
    Nginx -->|/health| Health[Gateway health response]
```

## Components

| Component | Responsibility |
|---|---|
| NGINX | Reverse proxy and HTTP entry point |
| Upstreams | Resolve backend service hostnames and ports |
| CORS map | Permit configured frontend origins |
| Health location | Return gateway status |

All four upstream containers must be resolvable on `shopivo-network`. The gateway does not replace backend authentication and authorization.

## Proxy Headers

The supplied configuration forwards `Host`, `X-Real-IP`, `X-Forwarded-For` and `X-Forwarded-Proto`. Configure trusted proxies appropriately when deploying behind a load balancer.

## Project Structure

```text
shopivo-nginx-gateway/
├── Dockerfile
├── nginx.conf
└── README.md
```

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
