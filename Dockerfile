FROM nginx:alpine

LABEL maintainer="Chinmay Mittal"
LABEL project="AWS CI/CD Pipeline Automation"

COPY site/ /usr/share/nginx/html/

COPY docker/nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
