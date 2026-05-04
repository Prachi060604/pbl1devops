# Use lightweight nginx image to serve static HTML
FROM nginx:alpine

# Remove default nginx page
RUN rm -rf /usr/share/nginx/html/*

# Copy our app into the nginx web root
COPY app/index.html /usr/share/nginx/html/index.html

# Expose port 80
EXPOSE 80

# nginx starts automatically — no CMD needed with this base image