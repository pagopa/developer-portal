const createNextIntlPlugin = require('next-intl/plugin');

const withNextIntl = createNextIntlPlugin();

/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: false,
  output: 'standalone',
  trailingSlash: false,
  images: {
    unoptimized: true,
  },
  modularizeImports: {
    '@mui/icons-material': {
      transform: '@mui/icons-material/{{member}}',
    },
  },
  experimental: {
    cpus: 1,
    workerThreads: false,
  },
  serverExternalPackages: ['jsdom', 'isomorphic-dompurify'],
  eslint: {
    ignoreDuringBuilds: true,
  },
  async headers() {
    const noIndex = [{ key: 'X-Robots-Tag', value: 'noindex, nofollow' }];
    return [
      { source: '/:locale(it)?/privacy-policy-2701', headers: noIndex },
      { source: '/static-pages/:path*', headers: noIndex },
    ];
  },
  async rewrites() {
    return {
      beforeFiles: [
        {
          source: '/:locale(it)?/privacy-policy-2701',
          destination:
            '/static-pages/it/informativa_privacy_pagopa_developer_portal.html',
        },
      ],
    };
  },
};

// eslint-disable-next-line
module.exports = withNextIntl(nextConfig);
