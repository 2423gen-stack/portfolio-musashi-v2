/** @type {import('tailwindcss').Config} */
export default {
  content: ['./src/**/*.{astro,html,js,jsx,md,mdx,svelte,ts,tsx,vue}'],
  theme: {
    extend: {
      colors: {
        'paper-bg': '#e5ded0',
        'ink-black': '#212121',
        'ink-dark': '#363636',
        'ink-medium': '#454545',
        'ink-sub': '#4a4a4a',
        'ink-muted': '#5e5e5e',
      },
      fontFamily: {
        kouzan: ['"Kouzan Gyousho"', 'serif'],
        baskerville: ['"Baskervville"', 'serif'],
        'baskerville-sc': ['"Baskervville SC"', 'serif'],
      },
    },
  },
  plugins: [],
};

