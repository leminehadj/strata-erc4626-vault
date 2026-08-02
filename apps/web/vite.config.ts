/// <reference types="vitest/config" />
import {defineConfig} from "vite";import react from "@vitejs/plugin-react";export default defineConfig({plugins:[react()],server:{port:5173,proxy:{"/api":"http://127.0.0.1:4300"}},test:{environment:"jsdom"},build:{sourcemap:true,rollupOptions:{output:{manualChunks:{charts:["recharts"]}}}}});
