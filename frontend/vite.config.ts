import adapter from '@sveltejs/adapter-static';
import { sveltekit } from '@sveltejs/kit/vite';
import { defineConfig } from 'vite';

export default defineConfig({
	plugins: [
		sveltekit({
			compilerOptions: {
				runes: ({ filename }) =>
					filename.split(/[/\\]/).includes('node_modules') ? undefined : true
			},
			// SPA: every unknown path serves index.html; nginx does the same in production.
			adapter: adapter({ fallback: 'index.html' })
		})
	],
	server: {
		fs: { allow: ['../backend/labels.json'] },
		proxy: { '/api': 'http://127.0.0.1:8095' }
	}
});
