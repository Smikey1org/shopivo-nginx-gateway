# Troubleshooting

## Common Issues

| Issue | Possible resolution |
| --- | --- |
| Host not found in upstream | Check container names and shared network |
| 502 Bad Gateway | Verify backend is running and listening on the expected port |
| CORS error | Check the exact frontend origin, including scheme and port |
| Permission denied | Check PID/temp paths and non-root port binding |
| Port already in use | Change the published host port |
| Mixed content | Use HTTPS for both frontend and API |

## Configuration and Upstream Resolution

```bash
docker network inspect shopivo-network
docker exec shopivo-nginx-gateway nginx -t
docker exec shopivo-nginx-gateway nginx -T
```

If NGINX cannot start, validate configuration using a fresh image as shown in [Deployment](deployment.md). Verify all upstream DNS names and ports. Do not publish configuration output containing sensitive data.

## Health and CORS

```bash
curl -i http://localhost/health
curl -i http://localhost/products
```

If the health check succeeds but a proxied request returns 502, investigate the backend rather than assuming it is healthy. For CORS, verify the exact Origin including scheme and port. Avoid duplicate CORS headers and use HTTPS for both frontend and API in production.

## Non-root Permissions

If NGINX cannot bind to port 80 or write PID/temp files, use the alternative Dockerfile and configuration in [Deployment](deployment.md).

## Container or Pod Not Running

```bash
docker ps -a
docker logs shopivo-nginx-gateway
docker network inspect shopivo-network
```

Check the container exit code, environment configuration, dependency availability and published ports. On macOS, use `lsof -i :80` to check for a host port conflict.

For Kubernetes, substitute your actual namespace and pod name:

```bash
kubectl get pods -n shopivo
kubectl describe pod <pod-name> -n shopivo
kubectl logs <pod-name> -n shopivo
kubectl logs <pod-name> -n shopivo --previous
```

For image pull failures, check image repository, tag, registry access and platform compatibility.

## Getting Support

Include the application version or image tag, environment, relevant sanitized logs, steps to reproduce and Kubernetes events if relevant. Do not share passwords, tokens or environment files.
