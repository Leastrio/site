import adapter from '@sveltejs/adapter-static';

/** @type {import('@sveltejs/kit').Config} */
const config = {
  kit: {
    adapter: adapter({ pages: '../priv/static', fallback: "200.html" }),
    prerender: {
      handleHttpError: ({ path, message }) => {
        if (path === "/feed.xml") return;
        throw new Error(message);
      }
    },
    paths: {
      relative: false
    }
  }
};

export default config;
