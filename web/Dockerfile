FROM nginx:1.28-alpine
COPY default.conf /etc/nginx/conf.d/default.conf
COPY index.html /usr/share/nginx/html/index.html
HEALTHCHECK --interval=5s --timeout=2s --start-period=5s --retries=6 CMD wget -qO- http://127.0.0.1/health || exit 1
