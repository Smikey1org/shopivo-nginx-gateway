# Deployment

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

## Kubernetes Deployment

If deployed to Kubernetes, use a Deployment and a Service targeting container port `80`. Use ConfigMaps for non-sensitive settings and Secrets for sensitive settings. Configure resource requests, limits and probes appropriate to the implementation.

These examples assume namespace `shopivo` and Deployment name `shopivo-nginx-gateway`; substitute the actual names from your manifests.

```bash
kubectl get pods,svc -n shopivo
kubectl logs -f deployment/shopivo-nginx-gateway -n shopivo
```

Use immutable image tags for releases. Manage image/configuration updates in your GitOps repository if Argo CD manages the deployment.

If you adopt the suggested non-root alternative, target container port 8080 instead of 80 and update probes accordingly.

## Security Notes

- Use HTTPS in production.
- Keep NGINX and its base image updated; pin a verified image digest for reproducible releases.
- Run as a non-root user where possible.
- Avoid publishing internal backend and database ports unnecessarily.
- Enforce authentication and authorization within backend services.
- Consider request size limits, rate limiting and monitoring for production.
