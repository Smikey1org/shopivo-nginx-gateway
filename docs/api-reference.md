# API Reference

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

## Gateway Health

### GET /health

```bash
curl -i http://localhost/health
```

Expected response: HTTP 200 with `Nginx healthy`. This is a gateway-only check, not a readiness check for downstream APIs.

## CORS Preflight

```bash
curl -i -X OPTIONS http://localhost/products \
  -H 'Origin: http://shopivo.online:6500' \
  -H 'Access-Control-Request-Method: GET'
```

The supplied configuration handles OPTIONS with HTTP 204. The allowed origin, methods and headers must match the configuration. See [Local Development](development.md) for the CORS map.

## Backend API Contracts

The gateway routes prefixes, not specific application operations. Backend services define the HTTP methods, request bodies, responses and authentication requirements. Actual product, cart, order and auth operations cannot be inferred from these routing rules.

## Proxy Headers

The supplied configuration forwards `Host`, `X-Real-IP`, `X-Forwarded-For` and `X-Forwarded-Proto`. Configure trusted proxies appropriately when deploying behind a load balancer.
