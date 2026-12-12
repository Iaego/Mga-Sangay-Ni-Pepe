import react from '@vitejs/plugin-react'
import { defineConfig, loadEnv } from 'vite'

// https://vite.dev/config/
export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, process.cwd(), '') // reads API_PORT from .env
  return {
    devtools: {
      // Remove this `apply` property to enable devtools for build as well
      apply: 'serve',
    },
    // Relative asset paths, so the built site works from any folder or host
    // (a GitHub Pages project path, an InfinityFree htdocs folder, ...).
    base: './',
    plugins: [react()],
    server: {
      // The API (server/index.js) reads MySQL; the browser reaches it through Vite.
      proxy: { '/api': `http://localhost:${env.API_PORT || 3001}` },
    },
  }
})
