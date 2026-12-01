import path from 'node:path'
import tailwindcss from '@tailwindcss/vite'
import react from '@vitejs/plugin-react'
import { defineConfig, loadEnv } from 'vite'

// https://vite.dev/config/
export default defineConfig(({ mode }) => {
  // Mesma porta da API usada pelo NestJS: PORT do .env da raiz (padrão 3000).
  const env = loadEnv(mode, path.resolve(import.meta.dirname, '..'), '')
  const api = `http://127.0.0.1:${env.PORT || 3000}`
  return {
    server: { proxy: { "/api": api, "/health": api } },
    plugins: [react(), tailwindcss()],
    resolve: {
      alias: { '@': path.resolve(import.meta.dirname, './src') },
    },
  }
})
