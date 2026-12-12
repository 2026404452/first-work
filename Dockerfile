FROM nginx:alpine
LABEL maintainer="2026404452"
COPY index.html /usr/share/nginx/html/index.html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
