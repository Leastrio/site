import adapter from '@sveltejs/adapter-static';

/** @type {import('@sveltejs/kit').Config} */
const config = {
  kit: {
    adapter: adapter({ pages: '../priv/static', fallback: "200.html" }),
    paths: {
      relative: false
    }
  }
};

export default config;
