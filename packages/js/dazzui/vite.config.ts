import { resolve } from 'node:path'

import { defineConfig } from 'vite'
import dts from 'vite-plugin-dts'

export default defineConfig({
  plugins: [dts({ include: ['src'] })],
  build: {
    lib: {
      entry: {
        dock: resolve(import.meta.dirname, 'src/dock.tsx'),
        index: resolve(import.meta.dirname, 'src/index.ts'),
        postcss: resolve(import.meta.dirname, 'src/postcss.ts'),
        // Separate entry so the stylesheet is emitted without the component
        // bundle carrying a CSS side effect.
        extras: resolve(import.meta.dirname, 'src/extras.tsx'),
        styles: resolve(import.meta.dirname, 'src/styles.ts'),
      },
      formats: ['es'],
      fileName: (_format, name) => `${name}.js`,
      cssFileName: 'components',
    },
    cssCodeSplit: false,
    // React and Base UI stay external so the host app owns a single copy of
    // each. Base UI holds popup and toast state in React context, and two
    // copies would be two contexts.
    rollupOptions: {
      external: ['react', 'react/jsx-runtime', /^@base-ui\//],
    },
    sourcemap: true,
  },
})
