# Shopivo Nginx Gateway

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

## Responsibilities

- Provide a single API entry point.
- Route requests to Auth, Product, Cart and Order upstreams.
- Apply the configured CORS policy and forward proxy headers.
- Expose a gateway-level health check.

The health check does not verify upstream service health.

## Prerequisites

- Docker
- Running Shopivo Auth, Product, Cart and Order services
- Shared Docker network

## Related Documentation

- [Architecture](architecture.md)
- [Local Development](development.md)
- [API Reference](api-reference.md)
- [Deployment](deployment.md)
- [Troubleshooting](troubleshooting.md)
