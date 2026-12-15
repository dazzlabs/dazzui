import { defineConfig } from 'vite'

export default defineConfig({
  css: {
    postcss: {
      plugins: [
        {
          postcssPlugin: 'gallery-scaling',
          // rem values already follow the root font size. Some desktop themes
          // override those with px values. Scale only their literal lengths,
          // keeping aliases, full corners, strokes and focus rings intact.
          Declaration(decl) {
            if (!decl.source?.input.file?.endsWith('/generated/style.css'))
              return
            if (!decl.prop.startsWith('--') || !/^[\d.]+px$/.test(decl.value))
              return
            if (
              /^--(?:stroke-|focus-|spacing-px$)|-edge-width$/.test(decl.prop)
            )
              return
            if (decl.value === '9999px') return
            decl.value = `calc(${decl.value} * var(--gallery-scale, 1))`
          },
        },
      ],
    },
  },
})
