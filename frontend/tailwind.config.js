export default {
  darkMode: 'class',
  content: ['./index.html', './src/**/*.{js,ts,jsx,tsx}'],
  theme: {
    extend: {
      fontFamily: {
        sans: ['Inter', 'system-ui', 'sans-serif'],
        mono: ['JetBrains Mono', 'Fira Code', 'ui-monospace', 'monospace'],
      },
      colors: {
        obsidian: {
          950: '#07090e',
          900: '#0d1119',
          800: '#151b28',
          700: '#1f283b',
        },
      },
    },
  },
  plugins: [],
};
