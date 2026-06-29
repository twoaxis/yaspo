# YASPO Web Frontend

This is the main web interface for YASPO. It is a Single Page Application (SPA) built using React and Vite, delivering a modern, fast, and responsive experience for both students and staff.

## Development Setup

To run the web application locally for development:

1. **Install dependencies:**
   ```bash
   npm install
   ```

2. **Configure Environment:**
   Create a `.env` file in this directory pointing to your local or remote backend:
   ```env
   VITE_API=http://localhost:8080/api
   VITE_LIVEKIT_URL=ws://localhost:7880
   ```

3. **Start the development server:**
   ```bash
   npm run dev
   ```

## Production Build

When deployed via the official `docker-compose.yml` stack, the frontend is built natively inside the Docker container. 

To build it manually for production:
```bash
npm run build
```
The compiled output will be available in the `dist` directory and is ready to be served by any static file server like Nginx, Caddy, or Apache.